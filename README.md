# Minute Mart - Instant Grocery Delivery App

A Flutter mobile application for instant grocery and daily essentials delivery, inspired by Blinkit. Built with Firebase backend and modern Flutter architecture.

## Features

- **Splash Screen**: Animated app logo with 2-second delay
- **Onboarding**: 3 informative slides explaining app features
- **Authentication**: Complete sign up, login, and logout flow
- **Firebase Integration**: Authentication and Firestore database
- **Modern UI**: Clean, responsive design with Material 3
- **State Management**: Riverpod for efficient state management
- **Form Validation**: Comprehensive input validation
- **Error Handling**: User-friendly error messages

## Tech Stack

- **Frontend**: Flutter 3.8+
- **Backend**: Firebase (Authentication, Firestore)
- **State Management**: Riverpod
- **UI**: Material 3 Design
- **Fonts**: Google Fonts (Poppins)
- **Architecture**: Clean Architecture with separate layers

## Project Structure

```
lib/
├── constants/
│   └── app_constants.dart          # App colors, text styles, strings
├── models/
│   └── user_model.dart             # User data model
├── providers/
│   └── auth_provider.dart          # Authentication state management
├── screens/
│   ├── splash_screen.dart          # App splash screen
│   ├── onboarding_screen.dart      # Onboarding flow
│   ├── login_screen.dart           # Login screen
│   ├── signup_screen.dart          # Sign up screen
│   └── home_screen.dart            # Main home screen
├── services/
│   └── firebase_service.dart       # Firebase operations
├── utils/
│   └── validators.dart             # Form validation utilities
├── widgets/
│   ├── custom_button.dart          # Reusable button component
│   ├── custom_text_field.dart      # Reusable text field component
│   └── onboarding_page.dart        # Onboarding page widget
└── main.dart                       # App entry point
```

## Setup Instructions

### Prerequisites

- Flutter SDK 3.8.1 or higher
- Dart SDK 3.8.1 or higher
- Android Studio / VS Code
- Firebase account

### 1. Clone and Setup

```bash
# Navigate to the project directory
cd my_app

# Install dependencies
flutter pub get
```

### 2. Firebase Setup

1. **Create Firebase Project**:
   - Go to [Firebase Console](https://console.firebase.google.com/)
   - Create a new project
   - Enable Authentication (Email/Password)
   - Create Firestore database

2. **Configure Android**:
   - Download `google-services.json`
   - Place it in `android/app/`
   - Update `android/build.gradle` and `android/app/build.gradle`

3. **Configure iOS** (if needed):
   - Download `GoogleService-Info.plist`
   - Place it in `ios/Runner/`
   - Add to Xcode project

### 3. Run the App

```bash
# Run on connected device/emulator
flutter run

# Build APK
flutter build apk

# Build iOS (macOS only)
flutter build ios
```

## Firebase Configuration

### Authentication Rules

Enable Email/Password authentication in Firebase Console:
- Go to Authentication > Sign-in method
- Enable Email/Password provider

### Firestore Rules

Set up Firestore security rules:

```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    // Users collection
    match /users/{userId} {
      // Allow users to read and write their own document
      allow read, write: if request.auth != null && request.auth.uid == userId;
      // Allow users to create their own document during sign-up (even if it doesn't exist yet)
      allow create: if request.auth != null && request.auth.uid == userId;
      // Allow admin users to read all user documents
      allow read: if request.auth != null && 
                     exists(/databases/$(database)/documents/users/$(request.auth.uid)) &&
                     get(/databases/$(database)/documents/users/$(request.auth.uid)).data.role == 'admin';
      
      // Cart subcollection - users can only access their own cart
      match /cart/{cartItemId} {
        allow read, write, create, delete: if request.auth != null && request.auth.uid == userId;
      }
      
      // Orders subcollection - users can only access their own orders
      match /orders/{orderId} {
        allow read, write, create: if request.auth != null && request.auth.uid == userId;
      }
    }
    
    // Categories collection
    match /categories/{categoryId} {
      // Allow read for all authenticated users
      allow read: if request.auth != null;
      // Allow write only for admin users
      allow write: if request.auth != null && 
                      exists(/databases/$(database)/documents/users/$(request.auth.uid)) &&
                      get(/databases/$(database)/documents/users/$(request.auth.uid)).data.role == 'admin';
    }
    
    // Products collection
    match /products/{productId} {
      // Allow read for all authenticated users
      allow read: if request.auth != null;
      // Allow write only for admin users
      allow write: if request.auth != null && 
                      exists(/databases/$(database)/documents/users/$(request.auth.uid)) &&
                      get(/databases/$(database)/documents/users/$(request.auth.uid)).data.role == 'admin';
    }
  }
}
```

## App Flow

1. **Splash Screen**: Shows app logo for 2 seconds
2. **Authentication Check**: Routes to onboarding or home based on auth state
3. **Onboarding**: 3 slides explaining app features (skip available)
4. **Login/Signup**: User authentication flow
5. **Home Screen**: Main app interface with placeholder content

## Customization

### Colors and Themes

Edit `lib/constants/app_constants.dart` to customize:
- App colors
- Text styles
- Spacing and sizes
- App strings

### Adding New Features

1. **New Screens**: Add to `lib/screens/`
2. **New Widgets**: Add to `lib/widgets/`
3. **New Services**: Add to `lib/services/`
4. **New Models**: Add to `lib/models/`

## Dependencies

Key dependencies used:
- `firebase_core`: Firebase initialization
- `firebase_auth`: Authentication
- `cloud_firestore`: Database
- `flutter_riverpod`: State management
- `google_fonts`: Typography
- `shared_preferences`: Local storage

## Future Enhancements

- Product catalog and search
- Shopping cart functionality
- Order tracking
- Payment integration
- Push notifications
- User profile management
- Address management
- Order history

## Contributing

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Add tests if applicable
5. Submit a pull request

## License

This project is licensed under the MIT License.

## Support

For support and questions, please open an issue in the repository.
