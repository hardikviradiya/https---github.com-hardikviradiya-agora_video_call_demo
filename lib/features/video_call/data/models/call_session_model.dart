import 'package:agora_rtc_engine/agora_rtc_engine.dart';
import 'package:flutter_video_call_hipster_demo/features/video_call/domain/entities/call_participant.dart';
import 'package:flutter_video_call_hipster_demo/features/video_call/domain/entities/call_session.dart';

import 'call_participant_model.dart';

class CallSessionModel extends CallSession {
  const CallSessionModel({
    required super.channelName,
    super.engine,
    super.status,
    super.participants,
    super.isLocalVideoEnabled,
    super.isLocalAudioEnabled,
    super.screenSharingInfo,
    super.error,
  });

  factory CallSessionModel.fromEntity(CallSession session) {
    return CallSessionModel(
      channelName: session.channelName,
      engine: session.engine,
      status: session.status,
      participants: session.participants.map((p) => CallParticipantModel.fromEntity(p)).toList(),
      isLocalVideoEnabled: session.isLocalVideoEnabled,
      isLocalAudioEnabled: session.isLocalAudioEnabled,
      screenSharingInfo: session.screenSharingInfo,
      error: session.error,
    );
  }

  @override
  CallSessionModel copyWith({
    String? channelName,
    RtcEngine? engine,
    CallStatus? status,
    List<CallParticipant>? participants,
    bool? isLocalVideoEnabled,
    bool? isLocalAudioEnabled,
    ScreenSharingInfo? screenSharingInfo,
    String? error,
  }) {
    return CallSessionModel(
      channelName: channelName ?? this.channelName,
      engine: engine ?? this.engine,
      status: status ?? this.status,
      participants: participants ?? this.participants.cast<CallParticipantModel>(),
      isLocalVideoEnabled: isLocalVideoEnabled ?? this.isLocalVideoEnabled,
      isLocalAudioEnabled: isLocalAudioEnabled ?? this.isLocalAudioEnabled,
      screenSharingInfo: screenSharingInfo ?? this.screenSharingInfo,
      error: error ?? this.error,
    );
  }
}
