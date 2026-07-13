# PrivadoID Wallet App

![Flutter](https://img.shields.io/badge/Flutter-%2302569B.svg?style=for-the-badge&logo=Flutter&logoColor=white)
![Dart](https://img.shields.io/badge/dart-%230175C2.svg?style=for-the-badge&logo=dart&logoColor=white)
![Polygon](https://img.shields.io/badge/Polygon-8247E5?style=for-the-badge&logo=polygon&logoColor=white)

A mobile Identity Wallet application powered by the **PrivadoID (PolygonID) Flutter SDK**. This application allows users to create decentralized identities, receive verifiable credentials, and present zero-knowledge proofs via QR code scanning, ensuring privacy and control over personal data.

## 🚀 Features

- **Decentralized Identity Creation**: Seamlessly generate and manage your decentralized identifier (DID).
- **Verifiable Credentials Management**: Securely receive, store, and manage verifiable credentials from issuers.
- **Zero-Knowledge Proofs (ZKP)**: Generate and present proofs without revealing underlying sensitive data.
- **QR Code Integration**: Scan QR codes for credential offers and proof requests using `mobile_scanner`. Generate QR codes using `qr_flutter` to present data.
- **Secure Local Storage**: Private keys and sensitive identity data are securely stored on the device using `flutter_secure_storage`.
- **State Management**: Predictable and efficient state management using `provider`.
- **Declarative Navigation**: Built with `go_router` for a modern, robust navigation experience.

## 📁 Project Architecture

This application follows a scalable, feature-based architecture:

```text
lib/
├── app/          # App-level configurations, theming, and routing setups
├── core/         # Core services, SDK initialization, providers (e.g., WalletProvider)
├── features/     # Feature modules (e.g., Identity creation, Credential wallet, QR scanner)
├── shared/       # Shared UI components, utilities, constants
└── main.dart     # Application entry point
```

## 📦 Key Dependencies

- `polygonid_flutter_sdk`: Core PrivadoID SDK handling identity, credentials, and proofs.
- `provider`: Dependency injection and state management.
- `go_router`: Navigation and routing.
- `mobile_scanner`: For scanning issuer and verifier QR codes.
- `flutter_secure_storage`: For encrypted on-device storage.

## 🛠️ Setup & Installation

### Prerequisites

1. **Flutter SDK**: Ensure you have Flutter installed (`>=3.0.0 <4.0.0`).
2. **Local SDK Dependency**: This project currently references the PrivadoID SDK via a local path. You must have the `polygonid-flutter-sdk` cloned or placed locally at the path defined in `pubspec.yaml` (default is `D:/flutter-sdk-local/polygonid-flutter-sdk`).
   *Alternatively, update the `pubspec.yaml` to point to the correct GitHub repository URL or your local path.*

### Getting Started

1. **Clone the repository** (if you haven't already):
   ```bash
   git clone <repository_url>
   cd privado_id_wallet_app
   ```

2. **Adjust the SDK Path** (if necessary):
   Open `pubspec.yaml` and verify the `polygonid_flutter_sdk` path:
   ```yaml
   polygonid_flutter_sdk:
     path: /your/local/path/to/polygonid-flutter-sdk
   ```

3. **Install Dependencies**:
   ```bash
   flutter pub get
   ```

4. **Run the App**:
   ```bash
   flutter run
   ```

## 🛡️ Security Considerations

- **Keys & Seeds**: Cryptographic keys are generated locally and securely stored using platform-specific encrypted storage (`EncryptedSharedPreferences` on Android, `Keychain` on iOS).
- **ZKP**: Authentication and verification processes use Zero-Knowledge Proofs, meaning the verifier only receives a cryptographic proof that you meet the criteria, never the actual data.
