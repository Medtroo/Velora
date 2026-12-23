# Velora — Premium Banking Experience

Velora is a native iOS banking simulator built with SwiftUI and Firebase, combining an interactive digital wallet with modern financial analytics and authentication.

## Screenshots

<p align="center">
  <img src="Screenshots/IMG_6601.PNG" width="240">
  <img src="Screenshots/IMG_6607.PNG" width="240">
  <img src="Screenshots/IMG_6608.PNG" width="240">
</p>

<p align="center">
  <img src="Screenshots/IMG_6604.PNG" width="240">
  <img src="Screenshots/IMG_6610.PNG" width="240">
  <img src="Screenshots/IMG_6614.PNG" width="240">
</p>

<p align="center">
  <img src="Screenshots/IMG_6598.PNG" width="240">
  <img src="Screenshots/IMG_6613.PNG" width="240">
  <img src="Screenshots/IMG_6616.PNG" width="240">
</p>

[View all screenshots](Screenshots/)

## Features

- Interactive 3D-inspired bank cards
- Gyroscope-driven holographic reflections
- Four unique card designs
- Card flipping, freezing and unfreezing
- Simulated money transfers and top-ups
- Dynamic account balance
- Transaction history, search and filtering
- Financial analytics and spending breakdowns
- Firebase email and password authentication
- Email verification and password recovery
- Cloud wallet persistence
- Biometric app lock
- In-app notification center
- Custom onboarding experience
- Haptic feedback
- Balance privacy controls

## Technologies

- Swift
- SwiftUI
- Swift Charts
- Firebase Authentication
- Cloud Firestore
- Core Motion
- Local Authentication
- UIKit
- Swift Testing
- XCTest

## Architecture

The project uses a feature-based architecture with reusable
UI components and separation between models, views,
view models and services.

    Velora/
    ├── App/
    ├── Core/
    │   ├── Components/
    │   ├── Motion/
    │   ├── Navigation/
    │   └── Theme/
    ├── Features/
    │   ├── Authentication/
    │   ├── Home/
    │   ├── Cards/
    │   ├── Analytics/
    │   └── Profile/
    ├── Models/
    ├── Onboarding/
    └── Services/

## Getting Started

1. Clone the repository.
2. Open Velora.xcodeproj in Xcode.
3. Create your own Firebase project.
4. Enable Email/Password authentication and Cloud Firestore.
5. Configure user-scoped Firestore security rules.
6. Add your GoogleService-Info.plist to the app target.
7. Build and run on an iOS simulator or physical device.

## Testing

The project includes tests for wallet persistence, financial
calculations and application launching.

## Disclaimer

Velora is an educational portfolio project. All cards,
balances and financial transactions are simulated.
The application does not process real money or connect
to real banking institutions.

## Developer

Nikoloz Metreveli

GitHub: https://github.com/Medtroo
