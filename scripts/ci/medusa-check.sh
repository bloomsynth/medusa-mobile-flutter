#!/usr/bin/env bash
# Restarts the backend that scripts/ci/medusa-backend.sh set up and raises its
# priority (when called with --restart), then checks that the Store API answers the requests the app
# makes first, printing how long each takes. With --diagnose, also prints what
# the database is doing, for a smoke test that saw requests hang.
#
# Environment: PUBLISHABLE_API_KEY (required), DATABASE_URL (for --diagnose),
# MEDUSA_BACKEND_DIR and MEDUSA_LOG as for medusa-backend.sh.
set -uo pipefail

: "${PUBLISHABLE_API_KEY:?PUBLISHABLE_API_KEY is required}"
backend_dir="${MEDUSA_BACKEND_DIR:-${RUNNER_TEMP:-/tmp}/medusa-backend}"
log_file="${MEDUSA_LOG:-${RUNNER_TEMP:-/tmp}/medusa.log}"
base=http://localhost:9000

if [ "${1:-}" = --restart ]; then
  echo "Restarting Medusa"
  pkill -f "[m]edusa start" || true
  sleep 2
  (cd "$backend_dir" && nohup npx medusa start >> "$log_file" 2>&1 &)
  for _ in $(seq 1 90); do
    curl --silent --fail "$base/health" > /dev/null && break
    sleep 2
  done
fi

# The iOS simulator running a debug Flutter app keeps the macOS runner's CPUs
# busy, and requests to a backend at normal priority then went unanswered for
# over 30 seconds. Raise the priority of Medusa and PostgreSQL where possible.
if [ "${1:-}" = --restart ] && sudo -n true 2> /dev/null; then
  for pid in $(pgrep -f "[m]edusa start") $(pgrep -x postgres); do
    sudo -n renice -n -10 -p "$pid" > /dev/null || true
  done
  echo "Raised the priority of Medusa and PostgreSQL."
fi

status=0
for path in "/store/regions" "/store/product-categories" "/store/products?limit=12"; do
  if ! curl --silent --show-error --fail --max-time 30 \
    --header "x-publishable-api-key: $PUBLISHABLE_API_KEY" \
    --output /dev/null --write-out "%{http_code} in %{time_total}s  $path\n" "$base$path"; then
    echo "::error::Medusa did not answer $path within 30 seconds."
    status=1
  fi
done

if [ "${1:-}" = --diagnose ] || [ "$status" != 0 ]; then
  echo "::group::Database activity"
  psql "${DATABASE_URL:-}" --command \
    "select pid, state, wait_event_type, wait_event, now() - query_start as running_for, left(query, 120) as query from pg_stat_activity where datname = current_database()" || true
  echo "::endgroup::"
  if command -v vm_stat > /dev/null; then
    echo "::group::Runner load (macOS)"
    # The first sample always reports 0% CPU per process; print the second.
    top -l 2 -s 2 -o cpu -n 12 -stats pid,command,cpu,mem | tail -n 25 || true
    memory_pressure | tail -n 3 || true
    echo "::endgroup::"
  fi
  echo "::group::Medusa log (last lines)"
  tail -n 80 "$log_file" || true
  echo "::endgroup::"
fi
exit "$status"
