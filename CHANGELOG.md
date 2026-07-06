# Changelog

All notable changes to this project will be documented in this file.

## [1.0.0] - 2026-07-06
### Added
- **Production Architecture**: Introduced `DoctorRepository`, `AppointmentRepository`, and `PrescriptionRepository` for robust data fetching and caching.
- **Dependency Injection**: Services and repositories are now properly injected via `main.dart`.
- **Security**: Implemented AES-256 encryption for all sensitive offline Hive boxes using `flutter_secure_storage`.
- **Backend Rules**: Added production-ready Firestore and Storage security rules locking down access to the authenticated user's UID.
- **Empty States**: Beautiful, consistent `EmptyStateWidget`s across all main screens.
- **Testing**: Added unit tests for `AuthService` and `SyncService` utilizing `mockito` and `firebase_auth_mocks`.

### Changed
- Removed all "mock data" fallbacks that were previously used when data failed to fetch.
- Resolved all Flutter deprecation warnings (`withOpacity` -> `withValues`, `MaterialStateProperty` -> `WidgetStateProperty`).
- Refactored `SyncService` to handle offline-first queue processing with exponential backoff securely.
