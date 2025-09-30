class AppConstants {
  // API Constants
  static const String baseUrl = 'https://reqres.in/api';
  static const String usersEndpoint = '/users';
  static const String loginEndpoint = '/login';

  // Agora Constants
  static const String agoraAppId = 'ab80189f0e724d9aa30cc0768c455259';
  static const String agoraToken = '';
  static const String channelName = 'flutter_video_call_demo';

  // Screen Share Constants
  static const String screenShareChannelSuffix = '_screen';
  static const int screenShareVideoWidth = 1920;
  static const int screenShareVideoHeight = 1080;
  static const int screenShareFrameRate = 15;
  static const int screenShareBitrate = 2000;
  static const int screenShareMinBitrate = 500;
  static const int screenShareMaxBitrate = 4000;

  // Storage Keys
  static const String userTokenKey = 'user_token';
  static const String userDataKey = 'user_data';
  static const String cachedUsersKey = 'cached_users';

  // App Info
  static const String appName = 'Video Call Hipster';
  static const String appVersion = '1.0.0';

  // Mock Credentials
  static const String mockEmail = 'eve.holt@reqres.in';
  static const String mockPassword = 'cityslicka';

  // Timeouts
  static const int connectionTimeout = 30000;
  static const int receiveTimeout = 30000;

  // UI Constants
  static const double defaultPadding = 16.0;
  static const double smallPadding = 8.0;
  static const double largePadding = 24.0;

  // Animation Durations
  static const Duration shortAnimation = Duration(milliseconds: 300);
  static const Duration mediumAnimation = Duration(milliseconds: 500);
  static const Duration longAnimation = Duration(milliseconds: 800);
}
