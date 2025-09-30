import 'dart:async';
import 'dart:developer';
import 'dart:math' hide log;

import 'package:agora_rtc_engine/agora_rtc_engine.dart';
import 'package:flutter_video_call_hipster_demo/core/constants/app_constants.dart';
import 'package:flutter_video_call_hipster_demo/core/errors/exceptions.dart';
import 'package:flutter_video_call_hipster_demo/core/utils/permission_handler.dart';
import 'package:flutter_video_call_hipster_demo/features/video_call/data/models/call_participant_model.dart';
import 'package:flutter_video_call_hipster_demo/features/video_call/data/models/call_session_model.dart';
import 'package:flutter_video_call_hipster_demo/features/video_call/domain/entities/call_participant.dart';
import 'package:flutter_video_call_hipster_demo/features/video_call/domain/entities/call_session.dart';

abstract class AgoraVideoCallDataSource {
  Future<void> initializeEngine();
  Future<CallSessionModel> joinChannel(String channelName, int uid);
  Future<void> leaveChannel();
  Future<void> toggleLocalVideo();
  Future<void> toggleLocalAudio();
  Future<void> switchCamera();
  Future<void> startScreenShare({ScreenCaptureConfig? config});
  Future<void> stopScreenShare();
  Stream<CallSessionModel> get callSessionStream;
  Future<void> dispose();
}

class ScreenCaptureConfig {
  final int frameRate;
  final int bitrate;
  final bool captureAudio;
  final bool optimizeForMotion;
  final int? maxWidth;
  final int? maxHeight;

  const ScreenCaptureConfig({
    this.frameRate = 15,
    this.bitrate = 1000,
    this.captureAudio = false,
    this.optimizeForMotion = false,
    this.maxWidth,
    this.maxHeight,
  });
}

class ScreenShareState {
  final bool isActive;
  final int? uid;
  final String? sourceId;
  final DateTime? startTime;
  final Map<String, dynamic> qualityMetrics;

  const ScreenShareState({
    this.isActive = false,
    this.uid,
    this.sourceId,
    this.startTime,
    this.qualityMetrics = const {},
  });

  ScreenShareState copyWith({
    bool? isActive,
    int? uid,
    String? sourceId,
    DateTime? startTime,
    Map<String, dynamic>? qualityMetrics,
  }) {
    return ScreenShareState(
      isActive: isActive ?? this.isActive,
      uid: uid ?? this.uid,
      sourceId: sourceId ?? this.sourceId,
      startTime: startTime ?? this.startTime,
      qualityMetrics: qualityMetrics ?? this.qualityMetrics,
    );
  }
}

class AgoraVideoCallDataSourceImpl implements AgoraVideoCallDataSource {
  RtcEngine? _engine;
  final StreamController<CallSessionModel> _callSessionController =
      StreamController<CallSessionModel>.broadcast();
  ScreenShareState _screenShareState = const ScreenShareState();
  final Set<int> _knownScreenShareUids = <int>{};

  CallSessionModel _currentSession = const CallSessionModel(
    channelName: '',
    engine: null,
    status: CallStatus.idle,
    participants: [],
    isLocalVideoEnabled: true,
    isLocalAudioEnabled: true,
    screenSharingInfo: ScreenSharingInfo(),
  );

  @override
  Stream<CallSessionModel> get callSessionStream =>
      _callSessionController.stream;

  @override
  Future<void> initializeEngine() async {
    _engine = createAgoraRtcEngine();
    await _engine!.initialize(
      const RtcEngineContext(
        appId: AppConstants.agoraAppId,
        channelProfile: ChannelProfileType.channelProfileCommunication,
      ),
    );
    await _engine!.enableVideo();
    await _engine!.enableAudio();
    await _engine!.enableLocalVideo(true);
    await _engine!.enableLocalAudio(true);

    _setupEventHandlers();
    _updateSession(_currentSession.copyWith(engine: _engine));
  }

  void _setupEventHandlers() {
    _engine!.registerEventHandler(
      RtcEngineEventHandler(
        onJoinChannelSuccess: (connection, _) async {
          await _engine!.startPreview();
          _updateSession(
            _currentSession.copyWith(status: CallStatus.connected),
          );
        },
        onUserJoined: (_, remoteUid, __) {
          final existingParticipant =
              _currentSession.participants
                  .where((p) => p.uid == remoteUid)
                  .firstOrNull;
          if (existingParticipant != null) return;

          final isScreenShareUser = _isScreenShareUid(remoteUid);

          final newParticipant = CallParticipantModel(
            uid: remoteUid,
            name:
                isScreenShareUser
                    ? 'Screen Share $remoteUid'
                    : 'User $remoteUid',
            isVideoEnabled: true,
            isAudioEnabled: !isScreenShareUser,
            isLocal: false,
            videoSource:
                isScreenShareUser
                    ? ParticipantVideoSource.screen
                    : ParticipantVideoSource.camera,
            isSharingScreen: isScreenShareUser,
          );

          final updated = [
            ..._currentSession.participants.cast<CallParticipantModel>(),
            newParticipant,
          ];
          _updateSession(_currentSession.copyWith(participants: updated));
        },
        onUserOffline: (_, remoteUid, __) {
          final updated =
              _currentSession.participants
                  .where((p) => p.uid != remoteUid)
                  .cast<CallParticipantModel>()
                  .toList();
          _updateSession(_currentSession.copyWith(participants: updated));
        },
        onRemoteVideoStateChanged: (_, remoteUid, state, __, ___) {
          final updated =
              _currentSession.participants
                  .map((p) {
                    if (p.uid == remoteUid) {
                      return (p as CallParticipantModel).copyWith(
                        isVideoEnabled:
                            state ==
                                RemoteVideoState.remoteVideoStateStarting ||
                            state == RemoteVideoState.remoteVideoStateDecoding,
                      );
                    }
                    return p;
                  })
                  .cast<CallParticipantModel>()
                  .toList();
          _updateSession(_currentSession.copyWith(participants: updated));
        },
        onError: (err, msg) {
          log('Agora Error: $err - $msg');
        },
      ),
    );
  }

  bool _isScreenShareUid(int uid) => uid > 100000;

  @override
  Future<CallSessionModel> joinChannel(String channelName, int uid) async {
    if (_engine == null) await initializeEngine();

    final actualUid = uid == 0 ? Random().nextInt(100000) : uid;

    final localParticipant = CallParticipantModel(
      uid: actualUid,
      name: 'You',
      isVideoEnabled: true,
      isAudioEnabled: true,
      isLocal: true,
    );

    final updatedParticipants = List<CallParticipantModel>.from(
      _currentSession.participants.cast<CallParticipantModel>(),
    );
    updatedParticipants.removeWhere((p) => p.isLocal);
    updatedParticipants.add(localParticipant);

    _updateSession(
      _currentSession.copyWith(
        channelName: channelName,
        status: CallStatus.connecting,
        participants: updatedParticipants,
      ),
    );

    await _engine!.joinChannel(
      token: AppConstants.agoraToken.isEmpty ? '' : AppConstants.agoraToken,
      channelId: channelName,
      uid: actualUid,
      options: const ChannelMediaOptions(
        channelProfile: ChannelProfileType.channelProfileCommunication,
        clientRoleType: ClientRoleType.clientRoleBroadcaster,
      ),
    );

    return _currentSession;
  }

  @override
  Future<void> leaveChannel() async {
    await _engine?.leaveChannel();
    _updateSession(
      _currentSession.copyWith(
        status: CallStatus.disconnected,
        participants: [],
      ),
    );
  }

  @override
  Future<void> toggleLocalVideo() async {
    final newState = !_currentSession.isLocalVideoEnabled;
    await _engine?.enableLocalVideo(newState);

    final updated =
        _currentSession.participants
            .map((p) {
              if (p.isLocal)
                return (p as CallParticipantModel).copyWith(
                  isVideoEnabled: newState,
                );
              return p;
            })
            .cast<CallParticipantModel>()
            .toList();

    _updateSession(
      _currentSession.copyWith(
        isLocalVideoEnabled: newState,
        participants: updated,
      ),
    );
  }

  @override
  Future<void> toggleLocalAudio() async {
    final newState = !_currentSession.isLocalAudioEnabled;
    await _engine?.enableLocalAudio(newState);

    final updated =
        _currentSession.participants.map((p) {
          if (p.isLocal) return p.copyWith(isAudioEnabled: newState);
          return p;
        }).toList();

    _updateSession(
      _currentSession.copyWith(
        isLocalAudioEnabled: newState,
        participants: updated,
      ),
    );
  }

  @override
  Future<void> switchCamera() async {
    await _engine?.switchCamera();
  }

  @override
  Future<void> startScreenShare({ScreenCaptureConfig? config}) async {
    if (_screenShareState.isActive) return;

    final localParticipant = _currentSession.participants.firstWhere(
      (p) => p.isLocal,
    );
    final captureConfig = config ?? const ScreenCaptureConfig();

    final screenShareUid = localParticipant.uid + 1000;
    _knownScreenShareUids.add(screenShareUid);

    _screenShareState = _screenShareState.copyWith(
      isActive: true,
      uid: screenShareUid,
      sourceId: 'screen_${DateTime.now().millisecondsSinceEpoch}',
      startTime: DateTime.now(),
    );

    final screenParticipant = CallParticipantModel(
      uid: screenShareUid,
      name: 'Your Screen',
      isVideoEnabled: true,
      isAudioEnabled: captureConfig.captureAudio,
      isLocal: true,
      videoSource: ParticipantVideoSource.screen,
      isSharingScreen: true,
    );

    final updated = [
      ..._currentSession.participants.cast<CallParticipantModel>(),
      screenParticipant,
    ];

    _updateSession(
      _currentSession.copyWith(
        participants: updated,
        screenSharingInfo: _currentSession.screenSharingInfo.copyWith(
          status: ScreenSharingStatus.starting,
          sourceId: _screenShareState.sourceId,
          sourceName: 'Screen Share',
          startTime: _screenShareState.startTime,
        ),
      ),
    );

    await _engine!.startScreenCapture(
      ScreenCaptureParameters2(
        captureAudio: captureConfig.captureAudio,
        captureVideo: true,
      ),
    );

    _updateSession(
      _currentSession.copyWith(
        screenSharingInfo: _currentSession.screenSharingInfo.copyWith(
          status: ScreenSharingStatus.active,
        ),
      ),
    );
  }

  @override
  Future<void> stopScreenShare() async {
    if (!_screenShareState.isActive) return;

    await _engine!.stopScreenCapture();

    final updatedParticipants =
        _currentSession.participants
            .where((p) => !p.isSharingScreen)
            .cast<CallParticipantModel>()
            .toList();

    _screenShareState = const ScreenShareState();

    _updateSession(
      _currentSession.copyWith(
        participants: updatedParticipants,
        screenSharingInfo: const ScreenSharingInfo(
          status: ScreenSharingStatus.idle,
        ),
      ),
    );
  }

  @override
  Future<void> dispose() async {
    await stopScreenShare();
    _knownScreenShareUids.clear();
    _screenShareState = const ScreenShareState();
    await _engine?.leaveChannel();
    await _engine?.release();
    _engine = null;
    if (!_callSessionController.isClosed) await _callSessionController.close();
  }

  void _updateSession(CallSessionModel newSession) {
    _currentSession = newSession;
    _callSessionController.add(newSession);
  }
}
