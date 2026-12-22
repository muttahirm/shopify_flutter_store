# shopify_flutter_store

`shopify_flutter_store` is a mobile shopping app built with Flutter that connects directly to a Shopify store through the Storefront GraphQL API.

The app allows customers to:

- Browse Shopify products and product images
- View available variants, prices, currencies, and stock status
- Add products to a Shopify cart
- Change quantities or remove items
- Refresh cart data after returning from the Shopify-hosted checkout
- Continue to Shopify checkout in an in-app browser
- Keep the cart between app launches, with a cart ID stored securely on the device

The project uses Riverpod for state management, Dio for Shopify API requests, and secure local storage for the Shopify cart ID.

## Technology

- Flutter and Dart
- Riverpod
- Shopify Storefront GraphQL API
- Dio
- `flutter_secure_storage`
- `url_launcher`

## Prerequisites

### General

Install the following tools:

- [Flutter SDK](https://docs.flutter.dev/get-started/install)
- Git
- A Shopify store, development store, or partner test store
- A Shopify Storefront API access token

Verify your Flutter installation:

```sh
flutter doctor
```

### For Android

Install Android Studio and the Android SDK. Then:

- Install an Android SDK Platform and Android SDK Build-Tools
- Accept the Android licenses
- Connect a physical device with USB debugging enabled, or create an Android Emulator

```sh
flutter doctor --android-licenses
flutter devices
```

### For iOS

iOS builds require macOS with:

- Xcode
- Xcode Command Line Tools
- CocoaPods

Install or verify CocoaPods:

```sh
sudo gem install cocoapods
pod --version
```

Connect an iPhone or start an iOS Simulator, then confirm it is visible to Flutter:

```sh
flutter devices
```

For a physical iPhone, open the project in Xcode once to select a development team and configure signing.

## Configure Shopify

The app reads Shopify credentials from compile-time values. It does not require a `.env` file and credentials should not be committed into source code.

1. Open Shopify Admin for the store you want to use.
2. Open **Settings > Apps and sales channels**.
3. Create a custom app or development app.
4. Enable Storefront API access for the app and install it.
5. Copy the Storefront API access token.
6. Note the store domain in this format:

```text
your-store.myshopify.com
```

Make sure the Storefront API configuration permits access to published products and cart operations. The store domain must include `.myshopify.com`; do not include `https://` or a URL path.

The app uses Shopify Storefront API version `2026-10`.

## Install dependencies

From the project root:

```sh
flutter pub get
```

## Run on Android

Start an emulator or connect an Android device, then run:

```sh
flutter run \
  --dart-define=SHOPIFY_STORE_DOMAIN=your-store.myshopify.com \
  --dart-define=SHOPIFY_STOREFRONT_TOKEN=your-storefront-access-token
```

To select a device explicitly:

```sh
flutter devices
flutter run -d <android-device-id> \
  --dart-define=SHOPIFY_STORE_DOMAIN=your-store.myshopify.com \
  --dart-define=SHOPIFY_STOREFRONT_TOKEN=your-storefront-access-token
```

The Android package ID is currently `com.example.shopify_flutter_store`.

## Run on iOS

From the project root, make sure iOS pods are available:

```sh
cd ios
pod install
cd ..
```

Start a Simulator or connect an iPhone, then run:

```sh
flutter run \
  --dart-define=SHOPIFY_STORE_DOMAIN=your-store.myshopify.com \
  --dart-define=SHOPIFY_STOREFRONT_TOKEN=your-storefront-access-token
```

To select an iOS device explicitly:

```sh
flutter devices
flutter run -d <ios-device-id> \
  --dart-define=SHOPIFY_STORE_DOMAIN=your-store.myshopify.com \
  --dart-define=SHOPIFY_STOREFRONT_TOKEN=your-storefront-access-token
```

For a physical iPhone, open `ios/Runner.xcworkspace` in Xcode and select your Apple development team under **Runner > Signing & Capabilities** if prompted.

## VS Code and Android Studio configuration

To avoid entering credentials in the terminal every time, add the two `--dart-define` values to a Flutter launch configuration:

```json
{
  "name": "Shopify Store",
  "request": "launch",
  "type": "dart",
  "args": [
    "--dart-define=SHOPIFY_STORE_DOMAIN=your-store.myshopify.com",
    "--dart-define=SHOPIFY_STOREFRONT_TOKEN=your-storefront-access-token"
  ]
}
```

Place this entry in `.vscode/launch.json`, then launch the app with VS Code's Run and Debug view.

## Project structure

```text
lib/
├── core/
│   ├── config/          Shopify configuration
│   └── network/         Dio Shopify client
└── features/products/
    ├── data/            GraphQL API data sources and repositories
    ├── domain/          Entities, repository contracts, and use cases
    └── presentation/    Screens, Riverpod providers, and controllers
```

## Tests

Run the test suite with:

```sh
flutter test
```

## Troubleshooting

### Missing Shopify configuration

If the app says the Shopify values were not provided, supply both `--dart-define` arguments:

```text
SHOPIFY_STORE_DOMAIN
SHOPIFY_STOREFRONT_TOKEN
```

### Invalid store domain

Use only the store hostname, for example:

```text
your-store.myshopify.com
```

Do not use `https://`, `admin.shopify.com`, or a complete product or checkout URL.

### iOS build signing errors

- Open `ios/Runner.xcworkspace`, not `ios/Runner.xcodeproj`
- Select a valid development team
- Connect a trusted Apple account
- Use `flutter clean` and retry if CocoaPods or generated Xcode settings appear stale

### Android build or emulator issues

```sh
flutter clean
flutter pub get
flutter run
```

Confirm that Android Studio licenses and SDK components are installed with `flutter doctor`.
