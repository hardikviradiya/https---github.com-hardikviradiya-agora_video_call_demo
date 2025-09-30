import 'package:flutter/material.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_constants.dart';
import '../../domain/entities/call_session.dart';

class CallControls extends StatelessWidget {
  final CallSession session;
  final VoidCallback onToggleVideo;
  final VoidCallback onToggleAudio;
  final VoidCallback onSwitchCamera;
  final VoidCallback onEndCall;
  final VoidCallback onScreenShare;

  const CallControls({
    super.key,
    required this.session,
    required this.onToggleVideo,
    required this.onToggleAudio,
    required this.onSwitchCamera,
    required this.onEndCall,
    required this.onScreenShare,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: AppConstants.defaultPadding),
      padding: const EdgeInsets.symmetric(
        horizontal: AppConstants.defaultPadding,
        vertical: AppConstants.smallPadding,
      ),
      decoration: BoxDecoration(
        color: AppColors.controlsBackground,
        borderRadius: BorderRadius.circular(30),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          // Toggle Audio
          _buildControlButton(
            icon: session.isLocalAudioEnabled ? Icons.mic : Icons.mic_off,
            isActive: session.isLocalAudioEnabled,
            onPressed: onToggleAudio,
            activeColor: AppColors.textWhite,
            inactiveColor: AppColors.muteButton,
          ),
          
          // Toggle Video
          _buildControlButton(
            icon: session.isLocalVideoEnabled ? Icons.videocam : Icons.videocam_off,
            isActive: session.isLocalVideoEnabled,
            onPressed: onToggleVideo,
            activeColor: AppColors.textWhite,
            inactiveColor: AppColors.muteButton,
          ),
          
          // Switch Camera
          _buildControlButton(
            icon: Icons.flip_camera_ios,
            isActive: true,
            onPressed: onSwitchCamera,
            activeColor: AppColors.textWhite,
          ),
          
          // Screen Share
          _buildControlButton(
            icon: session.screenSharingInfo.isActive ? Icons.stop_screen_share : Icons.screen_share,
            isActive: session.screenSharingInfo.isActive,
            onPressed: onScreenShare,
            activeColor: session.screenSharingInfo.isActive ? AppColors.secondary : AppColors.textWhite,
            inactiveColor: AppColors.textWhite,
          ),
          
          // End Call
          _buildControlButton(
            icon: Icons.call_end,
            isActive: false,
            onPressed: onEndCall,
            activeColor: AppColors.endCallButton,
            inactiveColor: AppColors.endCallButton,
            isEndCall: true,
          ),
        ],
      ),
    );
  }

  Widget _buildControlButton({
    required IconData icon,
    required bool isActive,
    required VoidCallback onPressed,
    required Color activeColor,
    Color? inactiveColor,
    bool isEndCall = false,
  }) {
    final color = isActive ? activeColor : (inactiveColor ?? activeColor);
    final backgroundColor = isEndCall 
        ? AppColors.endCallButton 
        : (isActive ? Colors.white.withOpacity(0.2) : Colors.transparent);

    return GestureDetector(
      onTap: onPressed,
      child: Container(
        width: 50,
        height: 50,
        decoration: BoxDecoration(
          color: backgroundColor,
          shape: BoxShape.circle,
          border: isEndCall ? null : Border.all(
            color: Colors.white.withOpacity(0.3),
            width: 1,
          ),
        ),
        child: Icon(
          icon,
          color: isEndCall ? AppColors.textWhite : color,
          size: 24,
        ),
      ),
    );
  }
}