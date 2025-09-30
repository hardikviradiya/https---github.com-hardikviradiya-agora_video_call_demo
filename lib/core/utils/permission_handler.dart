import 'dart:io';
import 'package:permission_handler/permission_handler.dart';
import '../errors/exceptions.dart';

class PermissionHandlerService {
  static Future<bool> requestCameraPermission() async {
    try {
      final status = await Permission.camera.request();
      return status == PermissionStatus.granted;
    } catch (e) {
      throw PermissionException('Failed to request camera permission: ${e.toString()}');
    }
  }
  
  static Future<bool> requestMicrophonePermission() async {
    try {
      final status = await Permission.microphone.request();
      return status == PermissionStatus.granted;
    } catch (e) {
      throw PermissionException('Failed to request microphone permission: ${e.toString()}');
    }
  }
  
  static Future<bool> requestVideoCallPermissions() async {
    try {
      // Check current status first
      final cameraStatus = await Permission.camera.status;
      final microphoneStatus = await Permission.microphone.status;
      
      // If already granted, return true
      if (cameraStatus == PermissionStatus.granted && 
          microphoneStatus == PermissionStatus.granted) {
        return true;
      }
      
      // Request permissions one by one for better iOS handling
      bool cameraGranted = false;
      bool microphoneGranted = false;
      
      // Request camera permission
      if (cameraStatus != PermissionStatus.granted) {
        final newCameraStatus = await Permission.camera.request();
        cameraGranted = newCameraStatus == PermissionStatus.granted;
        
        // Handle permanently denied case
        if (newCameraStatus == PermissionStatus.permanentlyDenied) {
          throw const PermissionException(
            'Camera permission is permanently denied. Please enable it in Settings.'
          );
        }
      } else {
        cameraGranted = true;
      }
      
      // Request microphone permission
      if (microphoneStatus != PermissionStatus.granted) {
        final newMicrophoneStatus = await Permission.microphone.request();
        microphoneGranted = newMicrophoneStatus == PermissionStatus.granted;
        
        // Handle permanently denied case
        if (newMicrophoneStatus == PermissionStatus.permanentlyDenied) {
          throw const PermissionException(
            'Microphone permission is permanently denied. Please enable it in Settings.'
          );
        }
      } else {
        microphoneGranted = true;
      }
      
      if (!cameraGranted || !microphoneGranted) {
        String message = 'Permissions required for video calls:\n';
        if (!cameraGranted) message += '• Camera access\n';
        if (!microphoneGranted) message += '• Microphone access\n';
        message += '\nPlease grant permissions to continue.';
        
        throw PermissionException(message);
      }
      
      return true;
    } catch (e) {
      if (e is PermissionException) {
        rethrow;
      }
      throw PermissionException('Failed to request video call permissions: ${e.toString()}');
    }
  }
  
  static Future<bool> checkCameraPermission() async {
    try {
      final status = await Permission.camera.status;
      return status == PermissionStatus.granted;
    } catch (e) {
      return false;
    }
  }
  
  static Future<bool> checkMicrophonePermission() async {
    try {
      final status = await Permission.microphone.status;
      return status == PermissionStatus.granted;
    } catch (e) {
      return false;
    }
  }
  
  static Future<bool> checkVideoCallPermissions() async {
    try {
      final cameraStatus = await Permission.camera.status;
      final microphoneStatus = await Permission.microphone.status;
      
      return cameraStatus == PermissionStatus.granted && 
             microphoneStatus == PermissionStatus.granted;
    } catch (e) {
      return false;
    }
  }
  
  static Future<PermissionStatus> getCameraPermissionStatus() async {
    return await Permission.camera.status;
  }
  
  static Future<PermissionStatus> getMicrophonePermissionStatus() async {
    return await Permission.microphone.status;
  }
  
  static Future<bool> shouldShowRequestRationale(Permission permission) async {
    if (Platform.isAndroid) {
      return await permission.shouldShowRequestRationale;
    }
    return false;
  }
  
  static Future<void> openSettings() async {
    try {
      await openAppSettings();
    } catch (e) {
      throw PermissionException('Failed to open app settings: ${e.toString()}');
    }
  }
  
  static String getPermissionStatusMessage(PermissionStatus status) {
    switch (status) {
      case PermissionStatus.granted:
        return 'Permission granted';
      case PermissionStatus.denied:
        return 'Permission denied';
      case PermissionStatus.restricted:
        return 'Permission restricted';
      case PermissionStatus.limited:
        return 'Permission limited';
      case PermissionStatus.permanentlyDenied:
        return 'Permission permanently denied. Please enable in Settings.';
      default:
        return 'Unknown permission status';
    }
  }
  
  /// Request permissions with user-friendly dialog
  static Future<bool> requestVideoCallPermissionsWithDialog() async {
    try {
      // First check if permissions are already granted
      if (await checkVideoCallPermissions()) {
        return true;
      }
      
      // Request permissions
      return await requestVideoCallPermissions();
    } catch (e) {
      // If permission is permanently denied, we should guide user to settings
      if (e.toString().contains('permanently denied')) {
        rethrow;
      }
      
      // For other errors, try to provide helpful message
      throw PermissionException(
        'Unable to access camera and microphone. Please check your device settings and try again.'
      );
    }
  }
}