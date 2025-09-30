# Flutter Video Call Hipster Demo

A modern Flutter application demonstrating real-time video calling capabilities with screen sharing features using Agora SDK.

## Features

- **Real-time Video Calling**: High-quality video calls with multiple participants
- **Screen Sharing**: Share your screen during video calls
- **Audio/Video Controls**: Toggle camera, microphone, and switch between front/back cameras
- **User Management**: Login system with user list and call initiation
- **Clean Architecture**: Follows clean architecture principles with BLoC state management
- **Cross-platform**: Supports Android and iOS

## Screenshots

The app provides an intuitive interface for video calling with modern UI components and smooth animations.

## Architecture

This project follows Clean Architecture principles with the following layers:

- **Presentation Layer**: UI components, pages, and BLoC state management
- **Domain Layer**: Business logic, entities, and use cases
- **Data Layer**: Data sources, repositories, and models

### Key Components

- **BLoC Pattern**: For state management across the application
- **Repository Pattern**: For data abstraction and caching
- **Dependency Injection**: Using GetIt for service locator pattern

## Prerequisites

Before running this application, ensure you have:

- Flutter SDK (3.7.2 or higher)
- Dart SDK (compatible with Flutter version)
- Android Studio / Xcode for mobile development
- An Agora account and App ID

## SDK Setup & Configuration

### 1. Agora SDK Setup

1. **Create Agora Account**:
   - Visit [Agora.io](https://www.agora.io/) and create an account
   - Create a new project in the Agora Console
   - Get your App ID from the project settings

2. **Configure App ID**:
   - Open `lib/core/constants/app_constants.dart`
   - Replace the `agoraAppId` with your actual Agora App ID:
   ```dart
   static const String agoraAppId = 'YOUR_AGORA_APP_ID_HERE';
   ```

3. **Token Configuration** (Optional for development):
   - For production, generate and configure Agora tokens
   - Update `agoraToken` in `app_constants.dart` if using tokens

### 2. Platform-Specific Setup

#### Android Configuration

1. **Minimum SDK Version**:
   - Open `android/app/build.gradle`
   - Ensure `minSdkVersion` is at least 21:
   ```gradle
   minSdkVersion 21
   ```

2. **Permissions**:
   - The following permissions are already configured in `android/app/src/main/AndroidManifest.xml`:
   ```xml
   <uses-permission android:name="android.permission.INTERNET" />
   <uses-permission android:name="android.permission.CAMERA" />
   <uses-permission android:name="android.permission.RECORD_AUDIO" />
   <uses-permission android:name="android.permission.MODIFY_AUDIO_SETTINGS" />
   <uses-permission android:name="android.permission.ACCESS_NETWORK_STATE" />
   <uses-permission android:name="android.permission.BLUETOOTH" />
   <uses-permission android:name="android.permission.ACCESS_WIFI_STATE" />
   <uses-permission android:name="android.permission.WAKE_LOCK" />
   ```

#### iOS Configuration

1. **Minimum iOS Version**:
   - Open `ios/Podfile`
   - Ensure platform version is at least 11.0:
   ```ruby
   platform :ios, '11.0'
   ```

2. **Permissions**:
   - The following permissions are configured in `ios/Runner/Info.plist`:
   ```xml
   <key>NSCameraUsageDescription</key>
   <string>This app needs camera access for video calls</string>
   <key>NSMicrophoneUsageDescription</key>
   <string>This app needs microphone access for video calls</string>
   ```

## Build & Run Instructions

### 1. Clone and Setup

```bash
# Clone the repository
git clone <repository-url>
cd flutter_video_call_hipster_demo

# Install dependencies
flutter pub get

# Generate necessary files (if any)
flutter packages pub run build_runner build
```

### 2. Configure Agora App ID

Update your Agora App ID in `lib/core/constants/app_constants.dart`:

```dart
static const String agoraAppId = 'YOUR_ACTUAL_AGORA_APP_ID';
```

### 3. Run the Application

#### For Development:
```bash
# Run on connected device/emulator
flutter run

# Run in debug mode with hot reload
flutter run --debug

# Run on specific device
flutter devices
flutter run -d <device-id>
```

#### For Production Build:

**Android:**
```bash
# Build APK
flutter build apk --release

# Build App Bundle (recommended for Play Store)
flutter build appbundle --release
```

**iOS:**
```bash
# Build for iOS
flutter build ios --release

# Build IPA (requires Xcode)
flutter build ipa --release
```

### 4. Testing

```bash
# Run unit tests
flutter test

# Run integration tests
flutter test integration_test/

# Run tests with coverage
flutter test --coverage
```

## Usage

1. **Login**: Use the mock credentials or any email/password combination
2. **User List**: Browse available users to call
3. **Start Call**: Tap on a user to initiate a video call
4. **Call Controls**: 
   - Toggle video/audio
   - Switch camera
   - Share screen
   - End call

## Project Structure

```
lib/
├── core/                   # Core functionality
│   ├── constants/         # App constants and configuration
│   ├── di/               # Dependency injection
│   ├── errors/           # Error handling
│   ├── network/          # Network utilities
│   ├── router/           # App routing
│   ├── utils/            # Utility functions
│   └── widgets/          # Reusable widgets
├── features/             # Feature modules
│   ├── auth/            # Authentication feature
│   ├── splash/          # Splash screen
│   ├── user_list/       # User listing feature
│   └── video_call/      # Video calling feature
└── main.dart            # App entry point
```

## Dependencies

### Core Dependencies
- `flutter_bloc`: State management
- `agora_rtc_engine`: Video calling SDK
- `permission_handler`: Runtime permissions
- `go_router`: Navigation and routing

### Additional Dependencies
- `dio`: HTTP client
- `shared_preferences`: Local storage
- `hive`: Local database
- `get_it`: Dependency injection
- `equatable`: Value equality

## Assumptions & Limitations

### Assumptions
- Users have granted necessary camera and microphone permissions
- Stable internet connection for video calls
- Agora App ID is properly configured
- Mock API (reqres.in) is used for user authentication and data
- Screen sharing works on devices with API level 21+ (Android) and iOS 11+

### Current Limitations
- **Token Authentication**: Currently uses Agora without tokens (suitable for development only)
- **User Management**: Uses mock API data, not a real user management system
- **Call History**: No call history or recording features
- **Group Calls**: Optimized for 1-on-1 calls, group calling may need additional optimization
- **Network Handling**: Basic network error handling, could be enhanced for poor connectivity scenarios
- **Background Mode**: Limited background call support
- **Screen Sharing**: 
  - Android: Requires user permission for screen capture
  - iOS: Limited to in-app screen sharing
  - Desktop: Basic implementation

### Production Considerations
- Implement proper Agora token server for security
- Add real user authentication and management
- Implement call quality monitoring
- Add network quality indicators
- Enhance error handling and recovery
- Add call recording capabilities
- Implement push notifications for incoming calls
- Add end-to-end encryption for sensitive communications

## Troubleshooting

### Common Issues

1. **Build Errors**:
   - Run `flutter clean && flutter pub get`
   - Check Flutter and Dart SDK versions
   - Verify platform-specific configurations

2. **Permission Issues**:
   - Ensure all required permissions are declared
   - Test permission handling on physical devices
   - Check platform-specific permission configurations

3. **Video Call Issues**:
   - Verify Agora App ID is correct
   - Check internet connectivity
   - Ensure camera/microphone permissions are granted
   - Test on physical devices (emulators may have limitations)

4. **Screen Sharing Issues**:
   - Android: Ensure screen capture permission is granted
   - iOS: Test on physical devices
   - Check device compatibility

### Debug Tips
- Use `flutter logs` to view real-time logs
- Enable verbose logging in debug mode
- Test on multiple devices and platforms
- Use Agora Console for call quality monitoring

## Contributing

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Add tests if applicable
5. Submit a pull request

## License

This project is for demonstration purposes. Please check individual package licenses for production use.

## Support

For issues related to:
- **Flutter**: Check [Flutter documentation](https://flutter.dev/docs)
- **Agora SDK**: Check [Agora documentation](https://docs.agora.io/en/)
- **App-specific issues**: Create an issue in this repository