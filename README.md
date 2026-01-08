# Food Ordering App

A Flutter food ordering application with modern UI, dark mode, and basic cart and profile management.

## Overview

This app lets users:
- Browse food items on the home screen
- View details of each food item
- Add items to the cart and update quantities
- Mark favorite items
- Manage profile information
- View order history
- Toggle between light and dark theme

The app uses:
- Flutter & Material 3 for UI
- Riverpod for state management
- GoRouter for navigation

## Requirements

Make sure you have:
- Flutter SDK installed (stable channel)
- Dart SDK (included with Flutter)
- Android Studio or VS Code with Flutter extension
- An emulator or a physical Android/iOS device

You can verify Flutter installation with:

```bash
flutter doctor
```

## How to Run

From the project root:

```bash
flutter pub get
flutter run
```

If you see build issues after big changes, you can clean first:

```bash
flutter clean
flutter pub get
flutter run
```

## Main Features

- **Home**
  - Category chips and search
  - Food grid with add-to-cart button

- **Cart**
  - List of items with quantity controls
  - Swipe to delete
  - Proceed to checkout

- **Favorites**
  - View and manage favorite food items

- **Profile**
  - User information
  - Order history entry
  - Settings section:
    - Dark theme toggle
    - Language
    - Notifications
  - Logout and delete account

- **Auth**
  - Login and Register pages
  - Basic validation

## Theming

The app supports light and dark themes.  
You can change theme from:

`Profile → Settings → Dark theme`

Theme preference is saved locally so it persists between app launches.

## Project Structure (high level)

- `lib/`
  - `presentation/`
    - `pages/` – screens (home, cart, auth, profile, etc.)
    - `widgets/` – reusable UI widgets
    - `theme/` – colors and typography
    - `providers/` – Riverpod providers
  - `domain/` – entities and use cases
  - `core/` – errors, constants, and shared utilities

## Running Static Checks

To run analyzer:

```bash
flutter analyze
```

Fix reported warnings and errors to keep the project healthy.

## Notes

This app is currently focused on UI and local state.  
Backend integration (real authentication, real orders, etc.) can be added later on top of the existing structure.
