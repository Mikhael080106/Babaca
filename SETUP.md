# Babaca - Digital Folklore Books Marketplace Setup Guide

## Firebase Setup

Before running the application, you need to set up Firebase:

### 1. Create a Firebase Project

1. Go to [Firebase Console](https://console.firebase.google.com/)
2. Click "Add Project" and name it "Babaca" (or your preferred name)
3. Follow the setup wizard

### 2. Enable Firebase Services

In your Firebase project console:

1. **Authentication**
   - Go to Build > Authentication
   - Click "Get Started"
   - Enable "Email/Password" sign-in method

2. **Cloud Firestore**
   - Go to Build > Firestore Database
   - Click "Create Database"
   - Start in "Test Mode" (for development)
   - Choose your preferred location

3. **Cloud Storage**
   - Go to Build > Storage
   - Click "Get Started"
   - Start in "Test Mode" (for development)

### 3. Configure Flutter App

#### For Android:

1. In Firebase Console, click the Android icon to add Android app
2. Enter package name: `com.example.babaca` (or your package name from `android/app/build.gradle`)
3. Download `google-services.json`
4. Place it in `android/app/` directory

5. Update `android/build.gradle`:
```gradle
buildscript {
    dependencies {
        classpath 'com.google.gms:google-services:4.4.0'
    }
}
```

6. Update `android/app/build.gradle`:
```gradle
apply plugin: 'com.google.gms.google-services'
```

#### For iOS (if needed):

1. In Firebase Console, click the iOS icon to add iOS app
2. Enter bundle ID from `ios/Runner.xcodeproj`
3. Download `GoogleService-Info.plist`
4. Place it in `ios/Runner/` directory

### 4. Firestore Security Rules

Set up basic security rules in Firestore:

```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    // Users collection
    match /users/{userId} {
      allow read: if request.auth != null;
      allow write: if request.auth != null && request.auth.uid == userId;
      allow update: if request.auth != null && request.auth.uid == userId;
    }
    
    // Products collection
    match /products/{productId} {
      allow read: if request.auth != null;
      allow create: if request.auth != null;
      allow update: if request.auth != null && 
        (resource.data.sellerId == request.auth.uid || 
         get(/databases/$(database)/documents/users/$(request.auth.uid)).data.role == 'admin');
      allow delete: if request.auth != null && 
        (resource.data.sellerId == request.auth.uid || 
         get(/databases/$(database)/documents/users/$(request.auth.uid)).data.role == 'admin');
    }
    
    // Transactions collection
    match /transactions/{transactionId} {
      allow read: if request.auth != null && 
        (resource.data.buyerId == request.auth.uid || 
         resource.data.sellerId == request.auth.uid ||
         get(/databases/$(database)/documents/users/$(request.auth.uid)).data.role == 'admin');
      allow create: if request.auth != null;
    }
    
    // Notifications collection
    match /notifications/{notificationId} {
      allow read, update: if request.auth != null && resource.data.userId == request.auth.uid;
      allow create: if request.auth != null;
    }
  }
}
```

### 5. Storage Security Rules

Set up basic security rules for Firebase Storage:

```javascript
rules_version = '2';
service firebase.storage {
  match /b/{bucket}/o {
    match /covers/{allPaths=**} {
      allow read: if request.auth != null;
      allow write: if request.auth != null;
    }
    
    match /books/{allPaths=**} {
      allow read: if request.auth != null;
      allow write: if request.auth != null;
    }
  }
}
```

### 6. Create Admin User

After setting up Firebase, you need to manually create an admin user in Firestore:

1. Register a user through the app
2. Go to Firebase Console > Firestore Database
3. Find the user document in the `users` collection
4. Edit the document and change the `role` field from `'buyer'` to `'admin'`

## Running the Application

1. Install dependencies:
```bash
flutter pub get
```

2. Run the app:
```bash
flutter run
```

## Project Structure

```
lib/
├── core/
│   ├── constants/       # App constants and Firebase constants
│   ├── theme/          # App theme configuration
│   ├── utils/          # Validators and utilities
│   ├── error/          # Error handling
│   └── di/             # Dependency injection setup
├── data/
│   ├── models/         # Data models with JSON serialization
│   ├── repositories/   # Repository implementations
│   └── datasources/    # Remote data sources (Firebase)
├── domain/
│   ├── entities/       # Business entities
│   └── repositories/   # Repository interfaces
├── presentation/
│   ├── auth/           # Login and register screens
│   ├── buyer/          # Buyer-specific screens
│   ├── seller/         # Seller-specific screens
│   ├── admin/          # Admin dashboard
│   ├── profile/        # Profile screen
│   └── widgets/        # Reusable widgets
└── main.dart
```

## User Roles

1. **Buyer** (Default)
   - Browse and search products
   - View product details
   - Purchase books
   - View purchased books in library
   - Can upgrade to Seller role

2. **Seller**
   - All Buyer features
   - Upload new products
   - View product submissions status
   - View sales statistics

3. **Admin**
   - Review pending product submissions
   - Approve or reject products
   - View seller statistics
   - Only accessible via login (must be manually set in Firestore)

## Features Implemented

✅ Authentication (Email/Password)
✅ Role-based access control
✅ Product browsing with search and filters
✅ Top-rated products carousel
✅ Product detail view
✅ Seller product upload
✅ Admin product review system
✅ User profile management
✅ Role upgrade (Buyer to Seller)
✅ Clean Architecture with BLoC pattern

## Next Steps

1. Implement purchase functionality and payment integration
2. Add download/reader functionality for purchased books
3. Implement rating and review system
4. Add push notifications
5. Implement transaction history
6. Add analytics for sellers
7. Enhance UI/UX with animations

## Troubleshooting

### Common Issues

1. **Firebase not initialized error**
   - Make sure `google-services.json` is in the correct location
   - Verify the package name matches in Firebase and your app

2. **Permission denied errors**
   - Check Firestore security rules
   - Make sure you're signed in

3. **File picker not working**
   - Check app permissions in AndroidManifest.xml
   - For Android 13+, add proper storage permissions

## Support

For issues or questions, refer to:
- [Flutter Documentation](https://flutter.dev/docs)
- [Firebase Documentation](https://firebase.google.com/docs)
- [FlutterFire Documentation](https://firebase.flutter.dev/)
