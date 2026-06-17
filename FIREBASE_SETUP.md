# Firebase Setup Guide for Minute Mart

This guide will help you set up Firebase for the Minute Mart app.

## Razorpay Integration (Simple Client-Side)

This project uses a simple client-side Razorpay integration that works directly with Razorpay's SDK without requiring any backend server.

### Setup

1. **Get Razorpay Test Credentials:**
   - Go to [Razorpay Dashboard](https://dashboard.razorpay.com/)
   - Navigate to Settings → API Keys
   - Copy your **Test Key ID**

2. **Update Flutter Configuration:**
   - Open `lib/constants/payment_constants.dart`
   - Replace `rzp_test_RKtxUEQm54rIhk` with your actual test key ID

3. **Test the Integration:**
   - Run your Flutter app
   - Add items to cart
   - Try making a payment

### How it Works

1. **User clicks "Pay Now"** → Opens Razorpay checkout
2. **User completes payment** → Razorpay returns success/failure
3. **On success** → Cart is cleared and stock is decremented
4. **On failure** → Shows error message

### Security Note

This approach is suitable for **testing and development**. For production, consider adding server-side payment verification for enhanced security.

## Step 1: Create Firebase Project

1. Go to [Firebase Console](https://console.firebase.google.com/)
2. Click "Create a project" or "Add project"
3. Enter project name: "Minute Mart" (or your preferred name)
4. Choose whether to enable Google Analytics (optional)
5. Click "Create project"

## Step 2: Enable Authentication

1. In your Firebase project, go to "Authentication" in the left sidebar
2. Click "Get started"
3. Go to "Sign-in method" tab
4. Enable "Email/Password" provider:
   - Click on "Email/Password"
   - Toggle "Enable"
   - Click "Save"

## Step 3: Create Firestore Database

1. In your Firebase project, go to "Firestore Database" in the left sidebar
2. Click "Create database"
3. Choose "Start in test mode" (for development)
4. Select a location close to your users
5. Click "Done"

## Step 4: Configure Android App

1. In your Firebase project, click the gear icon (⚙️) next to "Project Overview"
2. Select "Project settings"
3. Scroll down to "Your apps" section
4. Click the Android icon (🤖)
5. Enter Android package name: `com.example.minute_mart`
6. Enter app nickname: "Minute Mart"
7. Click "Register app"
8. Download the `google-services.json` file
9. Place the file in `android/app/` directory of your Flutter project

## Step 5: Configure iOS App (Optional)

1. In the same "Your apps" section, click the iOS icon (🍎)
2. Enter iOS bundle ID: `com.example.minuteMart`
3. Enter app nickname: "Minute Mart"
4. Click "Register app"
5. Download the `GoogleService-Info.plist` file
6. Place the file in `ios/Runner/` directory of your Flutter project

## Step 6: Update Firebase Configuration

1. Replace the placeholder values in `firebase_options.dart` with your actual Firebase configuration
2. You can find these values in your Firebase project settings

### Example Configuration:

```dart
static const FirebaseOptions android = FirebaseOptions(
  apiKey: 'AIzaSyC...', // Your actual API key
  appId: '1:123456789:android:abcdef...', // Your actual app ID
  messagingSenderId: '123456789', // Your actual sender ID
  projectId: 'minute-mart-12345', // Your actual project ID
  storageBucket: 'minute-mart-12345.appspot.com', // Your actual storage bucket
);
```

## Step 7: Update Android Configuration

### Update `android/build.gradle`:

Add this to the `buildscript` dependencies:

```gradle
classpath 'com.google.gms:google-services:4.3.15'
```

### Update `android/app/build.gradle`:

Add this at the bottom of the file:

```gradle
apply plugin: 'com.google.gms.google-services'
```

## Step 8: Set Firestore Security Rules

1. Go to Firestore Database in Firebase Console
2. Click "Rules" tab
3. Replace the default rules with:

```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    function isSignedIn() {
      return request.auth != null;
    }

    function userDocPath() {
      return /databases/$(database)/documents/users/$(request.auth.uid);
    }

    function userDocExists() {
      return isSignedIn() && exists(userDocPath());
    }

    function userData() {
      return get(userDocPath()).data;
    }

    function normalizeRole(role) {
      return role == null
          ? ''
          : (
              role == 'UserRole.admin'
                  ? 'admin'
                  : (role == 'UserRole.user' ? 'user' : role)
            );
    }

    function hasRole(role) {
      return userDocExists() && normalizeRole(userData().role) == role;
    }

    match /users/{userId} {
      allow read, write: if isSignedIn() && request.auth.uid == userId;
      allow create: if isSignedIn() && request.auth.uid == userId;
      allow read: if hasRole('admin');

      match /cart/{cartItemId} {
        allow read, write, create, delete: if isSignedIn() && request.auth.uid == userId;
      }

      match /orders/{orderId} {
        allow read, write, create: if isSignedIn() && request.auth.uid == userId;
      }
    }

    match /categories/{categoryId} {
      allow read: if isSignedIn();
      allow write: if hasRole('admin');
    }

    function stockAdjustmentAllowed() {
      return isSignedIn() &&
          request.resource.data.diff(resource.data).changedKeys()
              .hasOnly(['stockQuantity', 'isAvailable', 'updatedAt']) &&
          request.resource.data.stockQuantity is int &&
          request.resource.data.stockQuantity <= resource.data.stockQuantity &&
          request.resource.data.stockQuantity >= 0 &&
          request.resource.data.isAvailable is bool;
    }

    match /products/{productId} {
      allow read: if isSignedIn() && (!userDocExists() || hasRole('admin') || hasRole('user'));
      allow create, delete: if hasRole('admin');
      allow update: if hasRole('admin') || stockAdjustmentAllowed();
    }
  }
}
```

4. Click "Publish"

## Step 9: Test the Setup

1. Run the app: `flutter run`
2. Try to create a new account
3. Try to log in with the created account
4. Check Firebase Console to see if users are being created

## Troubleshooting

### Common Issues:

1. **"No Firebase App '[DEFAULT]' has been created"**
   - Make sure you've updated `firebase_options.dart` with correct values
   - Ensure `google-services.json` is in the correct location

2. **"Permission denied" errors**
   - Check Firestore security rules
   - Ensure authentication is properly enabled

3. **Build errors**
   - Make sure all Android configuration files are updated
   - Clean and rebuild: `flutter clean && flutter pub get`

### Verification Steps:

1. Check Firebase Console > Authentication > Users (should show created users)
2. Check Firebase Console > Firestore Database > Data (should show user documents)
3. Check app logs for any Firebase-related errors

## Next Steps

Once Firebase is properly configured:

1. The app will automatically handle user authentication
2. User data will be stored in Firestore
3. You can extend the app with additional Firebase features like:
   - Cloud Functions
   - Cloud Storage
   - Cloud Messaging
   - Analytics

## Security Notes

- For production, update Firestore security rules to be more restrictive
- Consider implementing additional authentication methods
- Set up proper Firebase project settings for production deployment

