import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_constants.dart';
import '../../core/constants/app_text_styles.dart';
import '../../core/utils/permission_handler.dart';
import 'custom_button.dart';

class PermissionDialog extends StatelessWidget {
  final String title;
  final String message;
  final List<Permission> permissions;
  final VoidCallback? onPermissionGranted;
  final VoidCallback? onPermissionDenied;

  const PermissionDialog({
    super.key,
    required this.title,
    required this.message,
    required this.permissions,
    this.onPermissionGranted,
    this.onPermissionDenied,
  });

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      title: Row(
        children: [
          const Icon(Icons.security, color: AppColors.primary, size: 24),
          const SizedBox(width: AppConstants.smallPadding),
          Expanded(child: Text(title, style: AppTextStyles.h4)),
        ],
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(message, style: AppTextStyles.bodyMedium),
          const SizedBox(height: AppConstants.defaultPadding),
          ...permissions.map(
            (permission) => Padding(
              padding: const EdgeInsets.only(bottom: AppConstants.smallPadding),
              child: Row(
                children: [
                  Icon(_getPermissionIcon(permission), color: AppColors.primary, size: 20),
                  const SizedBox(width: AppConstants.smallPadding),
                  Expanded(
                    child: Text(
                      _getPermissionDescription(permission),
                      style: AppTextStyles.bodySmall,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () {
            Navigator.of(context).pop();
            onPermissionDenied?.call();
          },
          child: Text(
            'Cancel',
            style: AppTextStyles.buttonMedium.copyWith(color: AppColors.textSecondary),
          ),
        ),
        CustomButton(
          text: 'Allow',
          onPressed: () async {
            Navigator.of(context).pop();
            await _requestPermissions();
          },
          width: 100,
          height: 40,
        ),
      ],
    );
  }

  IconData _getPermissionIcon(Permission permission) {
    switch (permission) {
      case Permission.camera:
        return Icons.camera_alt;
      case Permission.microphone:
        return Icons.mic;
      default:
        return Icons.security;
    }
  }

  String _getPermissionDescription(Permission permission) {
    switch (permission) {
      case Permission.camera:
        return 'Camera access for video calls';
      case Permission.microphone:
        return 'Microphone access for audio';
      default:
        return 'Permission required';
    }
  }

  Future<void> _requestPermissions() async {
    try {
      final granted = await PermissionHandlerService.requestVideoCallPermissions();
      if (granted) {
        onPermissionGranted?.call();
      } else {
        onPermissionDenied?.call();
      }
    } catch (e) {
      onPermissionDenied?.call();
    }
  }

  static Future<void> show(
    BuildContext context, {
    String? title,
    String? message,
    List<Permission>? permissions,
    VoidCallback? onPermissionGranted,
    VoidCallback? onPermissionDenied,
  }) async {
    return showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return PermissionDialog(
          title: title ?? 'Permissions Required',
          message:
              message ?? 'This app needs access to your camera and microphone for video calls.',
          permissions: permissions ?? [Permission.camera, Permission.microphone],
          onPermissionGranted: onPermissionGranted,
          onPermissionDenied: onPermissionDenied,
        );
      },
    );
  }
}

class PermissionDeniedDialog extends StatelessWidget {
  final String title;
  final String message;
  final VoidCallback? onOpenSettings;
  final VoidCallback? onCancel;

  const PermissionDeniedDialog({
    super.key,
    required this.title,
    required this.message,
    this.onOpenSettings,
    this.onCancel,
  });

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      title: Row(
        children: [
          const Icon(Icons.warning, color: AppColors.warning, size: 24),
          const SizedBox(width: AppConstants.smallPadding),
          Expanded(child: Text(title, style: AppTextStyles.h4)),
        ],
      ),
      content: Text(message, style: AppTextStyles.bodyMedium),
      actions: [
        TextButton(
          onPressed: () {
            Navigator.of(context).pop();
            onCancel?.call();
          },
          child: Text(
            'Cancel',
            style: AppTextStyles.buttonMedium.copyWith(color: AppColors.textSecondary),
          ),
        ),
        CustomButton(
          text: 'Open Settings',
          onPressed: () async {
            Navigator.of(context).pop();
            await PermissionHandlerService.openSettings();
            onOpenSettings?.call();
          },
          height: 40,
        ),
      ],
    );
  }

  static Future<void> show(
    BuildContext context, {
    String? title,
    String? message,
    VoidCallback? onOpenSettings,
    VoidCallback? onCancel,
  }) async {
    return showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return PermissionDeniedDialog(
          title: title ?? 'Permission Denied',
          message:
              message ??
              'Please enable camera and microphone permissions in Settings to use video calling features.',
          onOpenSettings: onOpenSettings,
          onCancel: onCancel,
        );
      },
    );
  }
}
