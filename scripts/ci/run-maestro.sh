#!/usr/bin/env bash
# Runs the Maestro flows in e2e/maestro against an installed app, for the
# native smoke test. On failure it prints what CI can't otherwise show without
# downloading artifacts (the screen's elements, the end of Maestro's log, the
# app's crash log on Android, and the backend log), then tries the flows once
# more: emulators and simulators on hosted runners sometimes fail to launch the
# app or answer slowly. A failure on both attempts fails the job.
#
# Usage: run-maestro.sh <android|ios> <app id> [device id]
set -uo pipefail

platform="$1"
app_id="$2"
device="${3:-}"
device_args=()
if [ -n "$device" ]; then device_args=(--device "$device"); fi

diagnose() {
  echo "::group::Screen elements at failure"
  maestro "${device_args[@]}" hierarchy --compact || true
  echo "::endgroup::"
  echo "::group::Maestro log (last lines)"
  find "build/maestro/debug-$1" -name 'maestro.log' -exec tail -n 60 {} \; 2> /dev/null || true
  echo "::endgroup::"
  if [ "$platform" = android ]; then
    echo "::group::Android crash log"
    adb logcat -d -b crash | tail -n 80 || true
    echo "::endgroup::"
  fi
  if [ -n "${PUBLISHABLE_API_KEY:-}" ]; then
    "$(dirname "$0")/medusa-check.sh" --diagnose || true
  else
    echo "::group::Medusa log (last lines)"
    tail -n 60 "${MEDUSA_LOG:-${RUNNER_TEMP:-/tmp}/medusa.log}" || true
    echo "::endgroup::"
  fi
}

for attempt in 1 2; do
  if maestro "${device_args[@]}" test --env APP_ID="$app_id" \
    --format junit --output "build/maestro/report-$attempt.xml" \
    --test-output-dir "build/maestro/attempt-$attempt" \
    --debug-output "build/maestro/debug-$attempt" e2e/maestro; then
    if [ "$attempt" = 2 ]; then
      echo "::warning title=Smoke test passed on retry::The $platform smoke test failed once and passed on the second attempt; see the first attempt's output above."
    fi
    exit 0
  fi
  diagnose "$attempt"
done
echo "::error::The $platform smoke test failed twice."
exit 1
