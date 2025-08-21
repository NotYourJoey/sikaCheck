# Firebase Setup Guide for SikaCheck

This guide will help you set up Firebase for the SikaCheck fraud detection app.

## Prerequisites

1. A Google account
2. Flutter SDK installed
3. Android Studio or VS Code
4. Xcode (for iOS development)
5. Firebase CLI (optional but recommended)

## Step 1: Create a Firebase Project

1. Go to [Firebase Console](https://console.firebase.google.com/)
2. Click "Create a project" or "Add project"
3. Enter a project name (e.g., "sika-check")
4. Choose whether to enable Google Analytics (recommended)
5. Click "Create project"

## Step 2: Enable Firebase Services

In your Firebase project, enable the following services:

### Authentication
1. Go to Authentication > Sign-in method
2. Enable "Anonymous" authentication
3. Click "Save"

### Firestore Database
1. Go to Firestore Database
2. Click "Create database"
3. Choose "Start in test mode" (for development)
4. Select a location (choose closest to your target users)
5. Click "Done"

### Cloud Messaging (Optional)
1. Go to Project Settings
2. Go to Cloud Messaging tab
3. Note down the Server key for later use

## Step 3: Add Android App

1. In Firebase Console, click the Android icon (+ Add app)
2. Enter package name: `com.example.sika_check`
3. Enter app nickname: "SikaCheck"
4. Click "Register app"
5. Download the `google-services.json` file
6. Replace the placeholder file in `android/app/google-services.json`

## Step 4: Add iOS App

1. In Firebase Console, click the iOS icon (+ Add app)
2. Enter bundle ID: `com.example.sikaCheck`
3. Enter app nickname: "SikaCheck iOS"
4. Click "Register app"
5. Download the `GoogleService-Info.plist` file
6. **Add to Xcode project:**
   - Open your project in Xcode
   - Right-click on the `ios/Runner` folder
   - Select "Add Files to Runner"
   - Choose the downloaded `GoogleService-Info.plist`
   - Make sure "Copy items if needed" is checked
   - Click "Add"

## Step 5: Configure Web App (Optional)

1. In Firebase Console, click the Web icon (+ Add app)
2. Enter app nickname: "SikaCheck Web"
3. Click "Register app"
4. Copy the Firebase configuration object
5. Replace the placeholder config in `web/index.html`

## Step 6: Set Up Firestore Security Rules

In Firestore Database > Rules, replace the default rules with:

```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    // Allow read access to fraud numbers
    match /fraud_numbers/{document} {
      allow read: if true;
      allow write: if request.auth != null;
    }
    
    // Allow read/write access to fraud reports
    match /fraud_reports/{document} {
      allow read: if true;
      allow write: if request.auth != null;
    }
    
    // Allow users to manage their own data
    match /users/{userId} {
      allow read, write: if request.auth != null && request.auth.uid == userId;
    }
  }
}
```

## Step 7: Install Dependencies

### For Android:
The Android configuration is already set up in the build files.

### For iOS:
1. **Install CocoaPods** (if not already installed):
   ```bash
   sudo gem install cocoapods
   ```

2. **Install iOS dependencies**:
   ```bash
   cd ios
   pod install
   cd ..
   ```

3. **For Flutter dependencies**:
   ```bash
   flutter pub get
   ```

## Step 8: iOS-Specific Setup

### Update iOS Deployment Target:
1. Open `ios/Runner.xcworkspace` in Xcode
2. Select the "Runner" project
3. Go to "Build Settings"
4. Set "iOS Deployment Target" to 12.0 or higher

### Enable Push Notifications:
1. In Xcode, select the "Runner" project
2. Go to "Signing & Capabilities"
3. Click "+ Capability"
4. Add "Push Notifications"
5. Add "Background Modes" and check "Remote notifications"

### Configure Bundle Identifier:
1. In Xcode, select the "Runner" project
2. Go to "General" tab
3. Make sure Bundle Identifier matches: `com.example.sikaCheck`

## Step 9: Test the Setup

### Android:
1. Run the app: `flutter run`
2. Test the fraud number checker with a test number
3. Test the fraud reporting feature
4. Check the Firebase Console to see if data is being stored

### iOS:
1. Open `ios/Runner.xcworkspace` in Xcode
2. Select a simulator or device
3. Press Cmd+R to run
4. Test all features as above

## Step 10: Add Test Data

To test the app, manually add some test data in Firestore:

1. Go to Firestore Database → "Data" tab
2. Create a collection called `fraud_numbers`
3. Add a document with ID `0240000000` and these fields:
   ```json
   {
     "phone_number": "0240000000",
     "is_fraud": true,
     "reports_count": 3,
     "scam_types": ["Fake promotion", "Fake MoMo reversal"],
     "last_reported": [current timestamp]
   }
   ```

## Step 11: Production Setup

Before deploying to production:

1. **Update Security Rules**: Modify Firestore rules for production
2. **Enable Authentication**: Set up proper user authentication
3. **Configure Analytics**: Set up custom events and user properties
4. **Set up Push Notifications**: Configure FCM for fraud alerts
5. **Backup Strategy**: Set up automated backups for Firestore data
6. **iOS App Store**: Configure App Store Connect for iOS distribution
7. **Android Play Store**: Configure Google Play Console for Android distribution

## Firebase Console Features

### Analytics
- Track user engagement
- Monitor fraud check patterns
- Analyze report trends

### Authentication
- Anonymous sign-in for basic features
- Email/password for advanced features (future)

### Firestore Collections

#### fraud_numbers
```
{
  "phone_number": "0240000000",
  "is_fraud": true,
  "reports_count": 5,
  "last_reported": timestamp,
  "scam_types": ["Fake promotion", "Fake MoMo reversal"]
}
```

#### fraud_reports
```
{
  "phone_number": "0240000000",
  "scam_type": "Fake promotion",
  "description": "User reported fake promotion scam",
  "reported_by": "anonymous_user_id",
  "reported_at": timestamp,
  "status": "pending"
}
```

#### users
```
{
  "fcm_token": "firebase_messaging_token",
  "last_updated": timestamp,
  "reports_submitted": 3
}
```

## Troubleshooting

### Common Issues

1. **Build Errors**: 
   - Android: Make sure `google-services.json` is in the correct location
   - iOS: Make sure `GoogleService-Info.plist` is added to Xcode project
   - Check that package names/bundle IDs match exactly

2. **Permission Denied**: Check Firestore security rules

3. **Network Errors**: Verify internet connection and Firebase project settings

4. **Authentication Errors**: Ensure anonymous auth is enabled

5. **iOS Pod Issues**:
   ```bash
   cd ios
   pod deintegrate
   pod install
   ```

6. **iOS Build Issues**:
   - Clean build folder in Xcode (Product → Clean Build Folder)
   - Delete derived data (Xcode → Preferences → Locations → Derived Data → Delete)

### Debug Commands

```bash
# Check Firebase configuration
flutter doctor

# Clean and rebuild
flutter clean
flutter pub get

# iOS specific
cd ios
pod install
cd ..

# Check Firebase CLI (if installed)
firebase projects:list
firebase use your-project-id
```

## Security Considerations

1. **Data Privacy**: All reports are anonymous by default
2. **Rate Limiting**: Consider implementing rate limiting for reports
3. **Data Validation**: Validate phone numbers and report content
4. **Backup**: Regular backups of Firestore data
5. **Monitoring**: Set up alerts for unusual activity
6. **iOS Privacy**: Ensure proper privacy descriptions in Info.plist

## Next Steps

1. Implement user authentication
2. Add push notifications for new fraud reports
3. Create admin dashboard for managing reports
4. Add machine learning for fraud detection
5. Implement community features
6. Set up App Store and Play Store distribution

## Support

For Firebase-specific issues:
- [Firebase Documentation](https://firebase.google.com/docs)
- [Firebase Support](https://firebase.google.com/support)

For Flutter-specific issues:
- [Flutter Documentation](https://flutter.dev/docs)
- [Flutter Community](https://flutter.dev/community)

For iOS-specific issues:
- [Apple Developer Documentation](https://developer.apple.com/documentation/)
- [CocoaPods Documentation](https://cocoapods.org/)
