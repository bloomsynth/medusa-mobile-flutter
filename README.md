# Medusa Mobile (Flutter)

**An open-source Flutter storefront for [Medusa v2](https://medusajs.com).**
Browsing, search, cart, checkout, accounts and themes for iOS and Android,
ported from
[medusa-mobile-react-native](https://github.com/bloomsynth/medusa-mobile-react-native).

Made by [BloomSynth](https://bloomsynth.com/medusa-mobile/flutter/).

[Website](https://bloomsynth.com/medusa-mobile/flutter/) ·
[Tutorial](https://codingislove.com/medusa-mobile-flutter/) ·
[React Native version](https://github.com/bloomsynth/medusa-mobile-react-native)

[![License: MIT](https://img.shields.io/badge/license-MIT-green)](LICENSE)
[![Tested with Medusa 2.25.5](https://img.shields.io/badge/Medusa-tested%20with%202.25.5-blue)](https://github.com/medusajs/medusa/releases/tag/v2.25.5)

<img src="https://bloomsynth.com/images/medusa-mobile-flutter-cover.png" alt="Medusa Mobile Flutter" />

| Home | Product | Category | Cart |
| :---: | :---: | :---: | :---: |
| <img src="docs/screenshots/home.png" width="200" alt="Home screen with a banner carousel and top-selling products" /> | <img src="docs/screenshots/product.png" width="200" alt="Product page with its description, price and size picker" /> | <img src="docs/screenshots/category.png" width="200" alt="Shirts category with a grid of products" /> | <img src="docs/screenshots/cart.png" width="200" alt="Cart with one item, quantity controls and the order summary" /> |

Prefer React Native and TypeScript? Use
[Medusa Mobile for React Native](https://github.com/bloomsynth/medusa-mobile-react-native),
which also has a project generator (`npx create-medusa-mobile`).

## Features

- Product browsing with infinite scroll, categories and collections
- Product search
- Product pages with variant selection, stock rules and related products
- Cart with quantities and promo codes
- Guest checkout: address, delivery, payment, review
- Manual payment and Stripe (Payment Sheet)
- Sign-in, registration, profile, saved addresses and order history
- Multiple regions with region prices
- Four built-in themes, each with light and dark mode
- English and Indonesian

The backend is a separate project. The app talks to its Store API with a
publishable key; admin credentials and secret keys never belong in the app.

## Status

A smoke test builds the app and runs it against the Medusa version in the badge
above, on an Android emulator and an iOS simulator: browsing and adding to the
cart. The checkout, account, address, settings and search flows were checked as
end-to-end tests on an Android device with Medusa 2.22.1. Not yet checked: a
real test payment through the Stripe Payment Sheet, and a physical iPhone.

## Quick start

You need Flutter 3.47+ (Dart 3.13+; CI uses the version in `.fvmrc`) and a running
[Medusa v2 backend](https://docs.medusajs.com/learn/installation).

```bash
cp .env.template .env   # set MEDUSA_BACKEND_URL and PUBLISHABLE_API_KEY
flutter pub get
flutter run --dart-define-from-file=.env
```

### Environment values

Values are compiled in with `--dart-define-from-file=.env`; rebuild after
changing them. `.env` is ignored by Git.

| Variable                 | Purpose                                                |
| ------------------------ | ------------------------------------------------------ |
| `MEDUSA_BACKEND_URL`     | Medusa server base URL reachable from the device       |
| `PUBLISHABLE_API_KEY`    | Store API key linked to the products' sales channel    |
| `DEFAULT_LOCALE`         | `en-US` or `id-ID`; a language saved in Settings wins  |
| `STRIPE_PUBLISHABLE_KEY` | Stripe publishable key; empty leaves card payments off |

| Target                  | Local backend URL                                              |
| ----------------------- | -------------------------------------------------------------- |
| Android Studio emulator | `http://10.0.2.2:9000` (template default)                      |
| iOS simulator           | `http://localhost:9000`                                        |
| Physical Android device | `http://localhost:9000` after `adb reverse tcp:9000 tcp:9000`, or the host computer's LAN IP |

Plain `http` works in Android debug builds and for local addresses on iOS.
Release builds need an `https` backend.

### Stripe

Checkout pays through the Stripe Payment Sheet (`flutter_stripe`). The backend
must register Medusa's Stripe provider with its secret key and enable
`pp_stripe_stripe` for the region; only the publishable key goes in `.env`.
Use test keys and [Stripe's test cards](https://docs.stripe.com/testing).

## Architecture

Feature-first folders; each feature keeps its cubits, widgets and screens
together.

| Path                 | What lives there                                                        |
| -------------------- | ----------------------------------------------------------------------- |
| `lib/bootstrap.dart` | Start-up: error handling, Stripe key, preferences, the Medusa client    |
| `lib/app/`           | `App` (shared cubits), `go_router` routes, tab shell, splash            |
| `lib/api/`           | `MedusaClient` (Dio), one class per Store API area, freezed models      |
| `lib/region/`        | `RegionCubit`: the selected region, saved across launches               |
| `lib/cart/`          | `CartCubit`: the one place the cart is changed; cart screen and widgets |
| `lib/customer/`      | `CustomerCubit`: sign-in, registration, profile                         |
| `lib/catalog/`       | Home, search, categories, collections, product detail                   |
| `lib/checkout/`      | `CheckoutCubit`, the four steps, Stripe payment                         |
| `lib/orders/`, `lib/address/`, `lib/settings/` | Account screens                               |
| `lib/theme/`         | Theme tokens (`AppColors`), the four built-in themes, `ThemeCubit`      |
| `lib/l10n/arb/`      | Copy for `en` and `id`                                                  |
| `lib/shared/`        | `FetchCubit`, `SafeCubit`, price and validation helpers, common widgets |

How state flows:

- `MedusaClient` is created once and sends the publishable key and, after
  sign-in, the customer's JWT.
- `RegionCubit` restores the region. `CartCubit` listens to it: it restores or
  creates the region's cart and moves the cart when the region changes.
- Every cart change goes through `CartCubit`, which stores the cart the server
  answers. Don't keep a second copy of the cart elsewhere, or totals and
  checkout steps go stale.
- `CustomerCubit` moves the guest cart to the account on sign-in and starts a
  fresh cart on sign-out.
- Read-only screens use `FetchCubit<T>` (load, error, pull to refresh);
  product grids use `ProductListCubit` (paging). Create a new cubit when the
  request inputs change: the widgets key their providers by region and
  filters.

### Customizing

| Default, dark | Vintage | Funky, dark | Eco |
| :---: | :---: | :---: | :---: |
| <img src="docs/screenshots/theme-default-dark.png" width="200" alt="Home screen in the default theme, dark mode" /> | <img src="docs/screenshots/theme-vintage.png" width="200" alt="Home screen in the vintage theme" /> | <img src="docs/screenshots/theme-funky-dark.png" width="200" alt="Home screen in the funky theme, dark mode" /> | <img src="docs/screenshots/theme-eco.png" width="200" alt="Home screen in the eco theme" /> |

- **Themes:** edit or add a color set in `lib/theme/app_themes.dart`.
- **Copy and languages:** edit the ARB files in `lib/l10n/arb/` and run
  `flutter gen-l10n`; add the locale to `LocaleCubit.supportedLocales`.
- **Payment providers:** add the provider to `paymentProviderDetails` in
  `lib/checkout/models/checkout_models.dart` and its payment step to
  `CheckoutCubit.completeOrder`.
- **Home banners:** `HeroCarousel` reads sample JSON; point it at your own
  endpoint.

## Development

```bash
dart run build_runner build   # after changing a model in lib/api/models
flutter gen-l10n              # after changing an ARB file
flutter analyze
flutter test
```

Unit tests run the real client, models and cubits against a fake Store API
(`test/helpers/fake_medusa.dart`), with Stripe replaced by a fake. They cover
the API client, cart, checkout guards and payment results, prices, variant
selection and stock rules.

End-to-end tests drive the real app on a device against a real backend:

```bash
flutter test integration_test/checkout_flow_test.dart --dart-define-from-file=.env -d DEVICE_ID
flutter test integration_test/account_flow_test.dart --dart-define-from-file=.env -d DEVICE_ID
```

They place an order with manual payment and register a new customer on every
run, so point them at a development backend only. They cover browsing, the
cart, manual checkout, registration and sign-in, profile editing, saved
addresses, the language setting and search. The Stripe Payment Sheet and iOS
are not covered by any test; check those on a device.

### Continuous integration

- **Verify** (`.github/workflows/verify.yml`) runs on every pull request and
  push to main: generated code is up to date, `dart format`, `flutter analyze`
  and `flutter test`, on the Flutter version in `.fvmrc`.
- **Native smoke test** (`.github/workflows/native-smoke.yml`) builds a
  release APK and an iOS simulator app, starts a seeded Medusa backend at the
  version in `.medusa-version` (`scripts/ci/medusa-backend.sh`), and runs the
  Maestro flow in `e2e/maestro` on an Android emulator and an iOS simulator.
  It takes 15 to 45 minutes, so it runs on demand (Actions tab or
  `gh workflow run native-smoke.yml --ref <branch>`): before each release and
  on branches that change native code, such as a Flutter upgrade.
- **Native smoke test retry** (`.github/workflows/native-smoke-retry.yml`)
  re-runs smoke test jobs that failed only because GitHub had no hosted
  runner for them (macOS runner shortages), up to 3 attempts. A job that ran
  and failed is never re-run; one that never gets a runner counts as not
  verified.
- **Release** (`.github/workflows/release.yml`) publishes a GitHub release
  for a `v<version>` tag, marked as latest. The tag must match the `version`
  in `pubspec.yaml` (without the build number). Push the tag, or run the
  workflow and let it create the tag:
  `gh workflow run release.yml -f tag=v1.3.0 -f target=<commit SHA> -f notes=...`.
  The notes start with the given notes (or an annotated tag's message after
  its first line), followed by GitHub's generated notes. A tag push runs the
  workflow file at the tagged commit, so for older commits run it by hand.
- Dependabot opens weekly pull requests for pub packages and GitHub Actions.

To upgrade Flutter, change `.fvmrc`; to test against a newer Medusa, change
`.medusa-version` and the badge above.

On Windows, `android/gradle.properties` turns off Kotlin incremental
compilation: it fails when the project and the pub cache are on different
drives.

## Differences from the React Native app

- The address form used for saved addresses is the checkout's (country picker
  from the region, same required fields).
- Returning to checkout resumes at Payment unless the cart already has a
  pending payment session.
- Order dates are shown as dates, not relative times.

## License

[MIT](LICENSE)
