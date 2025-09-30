import 'dart:developer';

import 'package:agora_rtc_engine/agora_rtc_engine.dart';
import 'package:flutter/material.dart';
import 'package:flutter_video_call_hipster_demo/core/constants/app_colors.dart';
import 'package:flutter_video_call_hipster_demo/features/video_call/domain/entities/call_participant.dart';

class ParticipantVideoView extends StatelessWidget {
  final CallParticipant participant;
  final RtcEngine engine;
  final bool isMainView;
  final String? channelId;

  const ParticipantVideoView({
    super.key,
    required this.participant,
    required this.engine,
    this.isMainView = false,
    this.channelId,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      height: double.infinity,
      color: AppColors.videoBackground,
      child: Stack(
        children: [
          // Video view
          if (participant.isVideoEnabled) _buildVideoView() else _buildAvatarPlaceholder(),

          // Participant info overlay
          if (isMainView)
            Positioned(
              bottom: 16,
              left: 16,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: AppColors.controlsBackground,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (!participant.isAudioEnabled)
                      const Icon(Icons.mic_off, color: AppColors.muteButton, size: 16),
                    if (!participant.isAudioEnabled) const SizedBox(width: 4),
                    Text(
                      participant.name ?? 'User ${participant.uid}',
                      style: const TextStyle(
                        color: AppColors.textWhite,
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildVideoView() {
    try {
      if (participant.isLocal) {
        log('📹 Creating LOCAL video view for uid: ${participant.uid}');
        return AgoraVideoView(
          controller: VideoViewController(rtcEngine: engine, canvas: const VideoCanvas(uid: 0)),
        );
      } else {
        log('📹 Creating REMOTE video view for uid: ${participant.uid}, channel: $channelId');
        return AgoraVideoView(
          controller: VideoViewController.remote(
            rtcEngine: engine,
            canvas: VideoCanvas(uid: participant.uid),
            connection: RtcConnection(channelId: channelId ?? ''),
          ),
        );
      }
    } catch (e) {
      log('❌ Failed to create video view: $e');
      return _buildErrorPlaceholder(e.toString());
    }
  }

  Widget _buildAvatarPlaceholder() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: isMainView ? 120 : 60,
            height: isMainView ? 120 : 60,
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.3),
              shape: BoxShape.circle,
            ),
            child: Icon(Icons.person, size: isMainView ? 60 : 30, color: AppColors.textWhite),
          ),
          if (isMainView) ...[
            const SizedBox(height: 8),
            Text(
              'Video disabled',
              style: const TextStyle(color: AppColors.textWhite, fontSize: 14),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildErrorPlaceholder(String error) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.error_outline, size: 48, color: AppColors.error),
          const SizedBox(height: 8),
          Text(
            'Video Error',
            style: const TextStyle(
              color: AppColors.textWhite,
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          if (isMainView) ...[
            const SizedBox(height: 4),
            Text(
              error,
              style: const TextStyle(color: AppColors.textWhite, fontSize: 12),
              textAlign: TextAlign.center,
            ),
          ],
        ],
      ),
    );
  }
}
