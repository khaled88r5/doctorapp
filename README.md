# MedConnect 🏥

MedConnect is a comprehensive, production-ready Flutter application for patients to manage their medical appointments, prescriptions, and health records offline and securely.

## Features ✨

- **Offline-First Architecture**: View your appointments and prescriptions even without an internet connection. Changes sync automatically when you're back online.
- **End-to-End Security**: Built with Firebase Authentication. All local data is fully encrypted using AES-256 (`flutter_secure_storage` & `HiveAesCipher`).
- **Real-Time Data Sync**: Powered by Cloud Firestore with robust security rules ensuring patient data privacy.
- **Intelligent Caching**: Background sync queue with exponential backoff for a seamless user experience.
- **Beautiful UI**: Modern, intuitive interface with comprehensive empty states and smooth transitions.

## Architecture 🏗️

This project follows a clean architecture pattern:
- **Presentation**: `ChangeNotifier` (Provider) for state management.
- **Domain/Repositories**: Abstracts data fetching and caching logic.
- **Data/Services**: Firebase integration, secure local storage, and background sync orchestration.

## Getting Started 🚀

### Prerequisites
- Flutter SDK (latest stable)
- A Firebase Project (with Authentication, Firestore, and Storage enabled)

### Installation
1. Clone the repository: `git clone https://github.com/yourusername/doctorapp.git`
2. Install dependencies: `flutter pub get`
3. Configure Firebase: Place your `google-services.json` (Android) and `GoogleService-Info.plist` (iOS) in the respective directories.
4. Run the app: `flutter run`

## Security 🔒

MedConnect prioritizes data security:
- We never store passwords locally.
- All offline Hive boxes containing PHI (Protected Health Information) are heavily encrypted.
- Firestore Security Rules restrict read/write access to the authenticated user's UID only.

## Contributing 🤝

Please read [CONTRIBUTING.md](CONTRIBUTING.md) for details on our code of conduct, and the process for submitting pull requests to us.

## License 📄

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.
