import 'package:agora_rtc_engine/agora_rtc_engine.dart';
import 'package:equatable/equatable.dart';

import 'call_participant.dart';

enum CallStatus { idle, connecting, connected, disconnected, failed }

enum ScreenSharingStatus {
  idle,
  starting,
  active,
  stopping,
  error,
}

class ScreenSharingInfo extends Equatable {
  final ScreenSharingStatus status;
  final String? sourceId;
  final String? sourceName;
  final bool isAudioIncluded;
  final String? error;
  final DateTime? startTime;

  const ScreenSharingInfo({
    this.status = ScreenSharingStatus.idle,
    this.sourceId,
    this.sourceName,
    this.isAudioIncluded = false,
    this.error,
    this.startTime,
  });

  ScreenSharingInfo copyWith({
    ScreenSharingStatus? status,
    String? sourceId,
    String? sourceName,
    bool? isAudioIncluded,
    String? error,
    DateTime? startTime,
  }) {
    return ScreenSharingInfo(
      status: status ?? this.status,
      sourceId: sourceId ?? this.sourceId,
      sourceName: sourceName ?? this.sourceName,
      isAudioIncluded: isAudioIncluded ?? this.isAudioIncluded,
      error: error ?? this.error,
      startTime: startTime ?? this.startTime,
    );
  }

  bool get isActive => status == ScreenSharingStatus.active;
  bool get isStarting => status == ScreenSharingStatus.starting;
  bool get isStopping => status == ScreenSharingStatus.stopping;
  bool get hasError => status == ScreenSharingStatus.error;

  @override
  List<Object?> get props => [
    status,
    sourceId,
    sourceName,
    isAudioIncluded,
    error,
    startTime,
  ];
}

class CallSession extends Equatable {
  final String channelName;
  final RtcEngine? engine;
  final CallStatus status;
  final List<CallParticipant> participants;
  final bool isLocalVideoEnabled;
  final bool isLocalAudioEnabled;
  final ScreenSharingInfo screenSharingInfo;
  final String? error;

  const CallSession({
    required this.channelName,
    this.engine,
    this.status = CallStatus.idle,
    this.participants = const [],
    this.isLocalVideoEnabled = true,
    this.isLocalAudioEnabled = true,
    this.screenSharingInfo = const ScreenSharingInfo(),
    this.error,
  });

  CallSession copyWith({
    String? channelName,
    RtcEngine? engine,
    CallStatus? status,
    List<CallParticipant>? participants,
    bool? isLocalVideoEnabled,
    bool? isLocalAudioEnabled,
    ScreenSharingInfo? screenSharingInfo,
    String? error,
  }) {
    return CallSession(
      channelName: channelName ?? this.channelName,
      engine: engine ?? this.engine,
      status: status ?? this.status,
      participants: participants ?? this.participants,
      isLocalVideoEnabled: isLocalVideoEnabled ?? this.isLocalVideoEnabled,
      isLocalAudioEnabled: isLocalAudioEnabled ?? this.isLocalAudioEnabled,
      screenSharingInfo: screenSharingInfo ?? this.screenSharingInfo,
      error: error ?? this.error,
    );
  }

  @override
  List<Object?> get props => [
    channelName,
    engine,
    status,
    participants,
    isLocalVideoEnabled,
    isLocalAudioEnabled,
    screenSharingInfo,
    error,
  ];
}
