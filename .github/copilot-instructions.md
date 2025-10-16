# Copilot Instructions for SaveMom Flutter Project

## Project Architecture
- This is a multi-feature Flutter app targeting mobile platforms (Android/iOS) with some web and desktop support.
- Main app logic is in `lib/`, organized by feature: `features/`, `controllers/`, `components/`, `api/`, `model/`, etc.
- State management uses GetX (`GetBuilder`, `Obx`, `Get.put`, etc.) for controllers and reactive UI updates.
- UI widgets are grouped by domain (e.g., `features/home/`, `features/newsfeed/`, `features/service/`).
- Assets (images/icons) are in `assets/` and referenced by relative path in widgets.

## Developer Workflows
- **Build/Run:** Use standard Flutter commands (`flutter run`, `flutter build apk`, etc.).
- **Hot Reload:** Supported for rapid UI iteration.
- **Testing:** Widget tests in `test/`. No custom test runner; use `flutter test`.
- **Debugging:** Use Flutter DevTools or IDE debugging. GetX controllers can be inspected via `Get.find()`.
- **State Persistence:** Controllers are often instantiated with `Get.put()` at widget level; persistent state should use top-level or global `Get.put()`.

## Project-Specific Patterns
- **Skeleton Loading:** Use the `skeletonizer` package for loading states (see `features/home/home.dart`).
- **Navigation:** Use `Get.to()` for navigation, often passing parameters (e.g., `Get.to(() => PregnancyMonitoring(userId: ...))`).
- **Service Screens:** Service-related actions are grouped in `features/service/service_screen.dart` using custom `ServiceListButton` widgets.
- **Conditional UI:** Many screens use controller state (e.g., `controller.healthData`) to show/hide widgets or loading indicators.
- **Localization:** Texts use `.tr` for translation (GetX).

## Integration Points
- **API:** API requests are abstracted in `api/requests/`.
- **External Packages:** Key dependencies include GetX, skeletonizer, percent_indicator, intl, and Firebase (see `pubspec.yaml`).
- **Platform Integration:** iOS/Android setup in `ios/` and `android/` folders; web in `web/`.

## Conventions & Examples
- **Widget Structure:**
  - Example: `features/home/home.dart` uses a `Column` with conditional children based on controller state.
  - Example: `features/newsfeed/content_list.dart` uses `GetBuilder<ContentState>` for reactive content loading.
- **Asset Usage:**
  - Reference images/icons from `assets/` using `Image.asset('assets/...')`.
- **Navigation:**
  - Use `Get.to(() => TargetScreen(...))` for page transitions.
- **Loading States:**
  - Use `Skeletonizer(enabled: ...)` for shimmer/skeleton loading.

## Key Files & Directories
- `lib/features/` - Feature modules (home, newsfeed, service, etc.)
- `lib/controllers/` - GetX controllers for state management
- `lib/api/` - API request logic
- `lib/model/` - Data models
- `assets/` - Images and icons
- `pubspec.yaml` - Dependency management

---


