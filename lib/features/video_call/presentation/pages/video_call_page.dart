import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_video_call_hipster_demo/core/constants/app_colors.dart';
import 'package:flutter_video_call_hipster_demo/core/constants/app_constants.dart';
import 'package:flutter_video_call_hipster_demo/core/constants/app_text_styles.dart';
import 'package:flutter_video_call_hipster_demo/core/utils/permission_handler.dart';
import 'package:flutter_video_call_hipster_demo/features/video_call/presentation/bloc/video_call_bloc.dart';
import 'package:flutter_video_call_hipster_demo/features/video_call/presentation/bloc/video_call_event.dart';
import 'package:flutter_video_call_hipster_demo/features/video_call/presentation/bloc/video_call_state.dart';
import 'package:flutter_video_call_hipster_demo/features/video_call/presentation/widgets/call_controls.dart';
import 'package:flutter_video_call_hipster_demo/features/video_call/presentation/widgets/participant_video_view.dart';
import 'package:flutter_video_call_hipster_demo/shared/widgets/custom_button.dart';
import 'package:flutter_video_call_hipster_demo/shared/widgets/custom_text_field.dart';
import 'package:flutter_video_call_hipster_demo/shared/widgets/loading_overlay.dart';
import 'package:flutter_video_call_hipster_demo/shared/widgets/permission_dialog.dart';
import 'package:go_router/go_router.dart';
import 'package:permission_handler/permission_handler.dart';

class VideoCallPage extends StatefulWidget {
  const VideoCallPage({super.key});

  @override
  State<VideoCallPage> createState() => _VideoCallPageState();
}

class _VideoCallPageState extends State<VideoCallPage> {
  final _channelController = TextEditingController(text: AppConstants.channelName);

  @override
  void initState() {
    super.initState();
    // Ensure Flutter bindings are initialized and then request for permissions
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<VideoCallBloc>().add(InitializeCall());
    });
  }

  @override
  void dispose() {
    _channelController.dispose();
    super.dispose();
  }

  Future<void> _joinCall() async {
    if (_channelController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter a channel name'),
          backgroundColor: AppColors.warning,
        ),
      );
      return;
    }

    try {
      // Check if permissions are already granted
      final hasPermissions = await PermissionHandlerService.checkVideoCallPermissions();

      if (!hasPermissions) {
        // Show permission dialog
        await _showPermissionDialog();
        return;
      }

      // Permissions are granted, proceed with joining call
      if (mounted) {
        context.read<VideoCallBloc>().add(JoinCall(channelName: _channelController.text.trim()));
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: ${e.toString()}'), backgroundColor: AppColors.error),
        );
      }
    }
  }

  Future<void> _showPermissionDialog() async {
    await PermissionDialog.show(
      context,
      title: 'Camera & Microphone Access',
      message: 'To start a video call, we need access to your camera and microphone.',
      permissions: [Permission.camera, Permission.microphone],
      onPermissionGranted: () {
        // Permissions granted, join the call
        if (mounted) {
          context.read<VideoCallBloc>().add(JoinCall(channelName: _channelController.text.trim()));
        }
      },
      onPermissionDenied: () {
        // Show settings dialog
        _showPermissionDeniedDialog();
      },
    );
  }

  Future<void> _showPermissionDeniedDialog() async {
    await PermissionDeniedDialog.show(
      context,
      title: 'Permissions Required',
      message:
          'Camera and microphone permissions are required for video calls. Please enable them in Settings to continue.',
      onOpenSettings: () {
        // User opened settings, check permissions again when they return
        _checkPermissionsAfterSettings();
      },
      onCancel: () {
        // User cancelled, show a message
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Permissions are required for video calls'),
            backgroundColor: AppColors.warning,
          ),
        );
      },
    );
  }

  Future<void> _checkPermissionsAfterSettings() async {
    // Wait a bit for the user to potentially change settings
    await Future.delayed(const Duration(milliseconds: 500));

    if (mounted) {
      final hasPermissions = await PermissionHandlerService.checkVideoCallPermissions();
      if (hasPermissions) {
        // Permissions are now granted
        context.read<VideoCallBloc>().add(JoinCall(channelName: _channelController.text.trim()));
      } else {
        // Still no permissions
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Please grant camera and microphone permissions to use video calling'),
            backgroundColor: AppColors.warning,
          ),
        );
      }
    }
  }

  void _leaveCall() {
    context.read<VideoCallBloc>().add(LeaveCall());
  }

  void _handleScreenShare(String channelName) {
    final videoCallBloc = context.read<VideoCallBloc>();
    final currentState = videoCallBloc.state;
    
    if (currentState is VideoCallConnected) {
      final session = currentState.session;
      final isScreenSharing = session.screenSharingInfo.isActive;
      
      if (isScreenSharing) {
        // Stop screen sharing
        videoCallBloc.add(StopScreenShare());
      } else {
        // Start screen sharing
        videoCallBloc.add(StartScreenShare());
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.videoBackground,
      appBar:
          context.read<VideoCallBloc>().state is VideoCallConnected
              ? null
              : AppBar(
                title: const Text('Video Call'),
                backgroundColor: AppColors.primary,
                foregroundColor: AppColors.textWhite,
                leading: IconButton(
                  icon: const Icon(Icons.arrow_back),
                  onPressed: () => context.go('/users'),
                ),
              ),
      body: BlocListener<VideoCallBloc, VideoCallState>(
        listener: (context, state) {
          if (state is VideoCallError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(state.message), backgroundColor: AppColors.error),
            );
          }
        },
        child: BlocBuilder<VideoCallBloc, VideoCallState>(
          builder: (context, state) {
            if (state is VideoCallInitializing) {
              return const LoadingOverlay(
                isLoading: true,
                loadingText: 'Initializing video call...',
                child: SizedBox.expand(),
              );
            } else if (state is VideoCallReady) {
              return _buildJoinCallUI();
            } else if (state is VideoCallConnecting) {
              return LoadingOverlay(
                isLoading: true,
                loadingText: 'Connecting to ${state.channelName}...',
                child: _buildJoinCallUI(),
              );
            } else if (state is VideoCallConnected) {
              return state.session.engine != null
                  ? _buildCallUI(state)
                  : _buildErrorUI('Engine not initialized');
            } else if (state is VideoCallDisconnected) {
              return _buildJoinCallUI();
            } else if (state is VideoCallError) {
              return _buildErrorUI(state.message);
            }

            return _buildJoinCallUI();
          },
        ),
      ),
    );
  }

  Widget _buildJoinCallUI() {
    return Container(
      decoration: const BoxDecoration(gradient: AppColors.backgroundGradient),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppConstants.defaultPadding),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.video_call, size: 80, color: AppColors.primary),
              const SizedBox(height: AppConstants.defaultPadding),
              Text(
                'Start Video Call',
                style: AppTextStyles.h2.copyWith(color: AppColors.primary),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppConstants.largePadding),

              CustomTextField(
                controller: _channelController,
                label: 'Channel Name',
                hintText: 'Enter channel name',
                prefixIcon: Icons.meeting_room,
              ),
              const SizedBox(height: AppConstants.largePadding),

              CustomButton(text: 'Join Call', onPressed: _joinCall, icon: Icons.video_call),
              const SizedBox(height: AppConstants.defaultPadding),

              Container(
                padding: const EdgeInsets.all(AppConstants.defaultPadding),
                decoration: BoxDecoration(
                  color: AppColors.info.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: AppColors.info.withOpacity(0.3)),
                ),
                child: Column(
                  children: [
                    Text(
                      'Demo Instructions',
                      style: AppTextStyles.label.copyWith(
                        color: AppColors.info,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: AppConstants.smallPadding),
                    Text(
                      '• Use the same channel name on multiple devices to connect\n'
                      '• Make sure camera and microphone permissions are granted\n'
                      '• For testing, use an emulator and physical device',
                      style: AppTextStyles.bodySmall,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCallUI(VideoCallConnected state) {
    final session = state.session;
    final localParticipant = session.participants.where((p) => p.isLocal).firstOrNull;
    final remoteParticipants = session.participants.where((p) => !p.isLocal).toList();

    return Stack(
      children: [
        // Main video view (remote participant or local if no remote)
        if (remoteParticipants.isNotEmpty)
          ParticipantVideoView(
            participant: remoteParticipants.first,
            engine: session.engine!,
            isMainView: true,
            channelId: session.channelName,
          )
        else if (localParticipant != null)
          ParticipantVideoView(
            participant: localParticipant,
            engine: session.engine!,
            isMainView: true,
            channelId: session.channelName,
          )
        else
          Container(
            color: AppColors.videoBackground,
            child: const Center(
              child: Text(
                'Waiting for participants...',
                style: TextStyle(color: AppColors.textWhite, fontSize: 18),
              ),
            ),
          ),

        // Local video preview (small view in corner)
        if (localParticipant != null && remoteParticipants.isNotEmpty)
          Positioned(
            top: 50,
            right: 16,
            child: Container(
              width: 120,
              height: 160,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.primary, width: 2),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: ParticipantVideoView(
                  participant: localParticipant,
                  engine: session.engine!,
                  isMainView: false,
                  channelId: session.channelName,
                ),
              ),
            ),
          ),

        // Call controls
        Positioned(
          bottom: 50,
          left: 0,
          right: 0,
          child: CallControls(
            session: session,
            onToggleVideo: () => context.read<VideoCallBloc>().add(ToggleVideo()),
            onToggleAudio: () => context.read<VideoCallBloc>().add(ToggleAudio()),
            onSwitchCamera: () => context.read<VideoCallBloc>().add(SwitchCamera()),
            onEndCall: _leaveCall,
            onScreenShare: () => _handleScreenShare(session.channelName),
          ),
        ),

        // Call info
        Positioned(
          top: 50,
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
                const Icon(Icons.people, color: AppColors.textWhite, size: 16),
                const SizedBox(width: 4),
                Text(
                  '${session.participants.length}',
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
    );
  }

  Widget _buildErrorUI(String message) {
    return Container(
      decoration: const BoxDecoration(gradient: AppColors.backgroundGradient),
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(AppConstants.defaultPadding),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline, size: 64, color: AppColors.error),
              const SizedBox(height: AppConstants.defaultPadding),
              Text('Call Error', style: AppTextStyles.h3.copyWith(color: AppColors.error)),
              const SizedBox(height: AppConstants.smallPadding),
              Text(
                message,
                style: AppTextStyles.bodyMedium.copyWith(color: AppColors.textSecondary),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppConstants.largePadding),
              CustomButton(
                text: 'Try Again',
                onPressed: () {
                  // Ensure Flutter bindings are initialized and then request for permissions
                  WidgetsBinding.instance.addPostFrameCallback((_) {
                    context.read<VideoCallBloc>().add(InitializeCall());
                  });
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
