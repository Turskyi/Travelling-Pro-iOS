## Build and validate

- Open `Travelling.xcodeproj` and build/run scheme `Travelling` for iOS 17+.
- Command-line app build from the repository root:

  ```sh
  xcodebuild \
    -project Travelling.xcodeproj \
    -scheme Travelling \
    -configuration Debug \
    -sdk iphonesimulator \
    -destination 'generic/platform=iOS Simulator' \
    build
  ```

- Device/release build matching the README:

  ```sh
  xcodebuild \
    -project Travelling.xcodeproj \
    -scheme Travelling \
    -configuration Release \
    -sdk iphoneos \
    -destination 'generic/platform=iOS' \
    build
  ```

- The project has shared schemes for `Travelling` and `TravelWidget`, but no
  XCTest test target or test files, and no repository lint configuration. Do not
  invent test or lint commands; when tests are added, run a single test with the
  Xcode test action and `-only-testing:<TestTarget>/<TestCase>/<testMethod>`,
  for example:

  ```sh
  xcodebuild -project Travelling.xcodeproj -scheme Travelling \
    -destination 'generic/platform=iOS Simulator' \
    -only-testing:TravellingTests/TravelStoreTests/testArchiveRoundTrip test
  ```

## Architecture

- This project is strictly for physical devices only. Always assume and target physical iOS device deployment.
- This is a native SwiftUI iOS app with iOS 17 minimum deployment. The app
  target is `Travelling`; `TravelWidget` is a separate WidgetKit extension
  target.
- `TravellingApp` configures Firebase only when
  `Travelling/GoogleService-Info.plist` is present. Firebase, Google Sign-In,
  StoreKit, location, PhotosUI, and WidgetKit are direct app dependencies
  managed by Swift Package Manager or the Xcode project.
- `ContentView` is the app composition root. It owns the main `@StateObject`
  instances for `TravelStore`, `FirebaseTravelService`, and `SubscriptionStore`,
  and coordinates tab state plus debounced cloud backup tasks.
- `TravelStore` in `TravelData.swift` is the local source of truth. It stores
  `travel-data.json` in Application Support and country photos in
  `CountryPhotos`, maintains `CountryVisit`/city/photo state, migrates legacy
  visited-country data, merges remote visits, and updates the App Group widget
  snapshot.
- Cloud sync is implemented in `FirebaseTravelService.swift`. Authentication
  uses Firebase Auth and Google Sign-In; the app exchanges Firebase ID tokens
  for Bearer-authenticated requests to `https://travelling.turskyi.com/api/*`.
  Travel/city data and photos are synced through that backend, not directly to
  Firestore/Storage.
- `SubscriptionStore` uses StoreKit 2 for product ID `cloud_backup` and also
  reads authenticated free-access status from `/api/subscription/status`.
  Automatic sync requires either a verified active subscription or server free
  access.
- `LocationService` handles Core Location authorization and reverse geocoding.
  `CountryDetailView` uses it to add city visits and GPS coordinates.
- The widget reads progress fields from App Group
  `group.io.github.turskyi.Travelling`; app-side persistence must update
  `visitedCount`, `countryCount`, `latestCountry`, `latestFlag`, and
  `visitedFlags`, then reload timelines.

## Repository conventions

- Keep shared domain types and persistence behaviour in `TravelData.swift`;
  views should mutate travel data through `TravelStore` throwing methods rather
  than editing `visits` or `profile` directly.
- Preserve archive compatibility: archives have schema version `1`, use ISO 8601
  JSON date encoding/decoding, and preserve photo filenames and backward
  decoding defaults. Updating the archive format requires a
  migration/compatibility change, not an unguarded schema replacement.
- Country names come from `Locale`/ISO region data through `Country.catalog` and
  `Country.name(in:)`; do not maintain a separate country-name catalogue.
- Internationalization has English and Ukrainian `.lproj` resources. Add
  user-facing copy to both localization tables and route copy through
  `AppLanguage.localized(_:)` when it is not a SwiftUI `Text` key with existing
  resources.
- The app uses a dark, cyan-accented visual style. Reuse existing SwiftUI
  patterns in `ContentView`, `CountryDetailView`, and `ProfileView`; widget
  rendering in `TravelWidget/TravelProgressWidget.swift` should remain
  independently compilable from the app target.
- Main-thread-sensitive state objects and Core Location/StoreKit observers are
  marked `@MainActor`. Preserve this isolation for `TravelStore`,
  `SubscriptionStore`, `LocationService`, and related UI tasks.
- The App Group ID and entitlement must stay synchronized between the app and
  widget targets.
- `Travelling/GoogleService-Info.plist` is local Firebase configuration and must
  not be committed or rewritten casually. Google Sign-In URL schemes and app
  bundle identifiers must remain aligned in `Travelling-Info.plist`,
  entitlements, and project settings.

### File Maintenance & Guidelines Limit

- **Line Count Limit & File Maintenance:** The `AGENTS.md` file must never
  exceed 200 lines, and this rule must always be placed at the very end of the
  file (and must not be placed below line 200). If a new rule needs to be added,
  concise existing content or remove less critical rules to remain strictly
  under the 200 line limit.
