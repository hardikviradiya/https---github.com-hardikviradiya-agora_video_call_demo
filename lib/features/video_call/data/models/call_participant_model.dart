import '../../domain/entities/call_participant.dart';

class CallParticipantModel extends CallParticipant {
  const CallParticipantModel({
    required super.uid,
    super.name,
    super.isVideoEnabled,
    super.isAudioEnabled,
    super.isLocal,
    super.videoSource,
    super.isSharingScreen,
    super.joinTime,
    super.deviceInfo,
  });
  
  factory CallParticipantModel.fromEntity(CallParticipant participant) {
    return CallParticipantModel(
      uid: participant.uid,
      name: participant.name,
      isVideoEnabled: participant.isVideoEnabled,
      isAudioEnabled: participant.isAudioEnabled,
      isLocal: participant.isLocal,
      videoSource: participant.videoSource,
      isSharingScreen: participant.isSharingScreen,
      joinTime: participant.joinTime,
      deviceInfo: participant.deviceInfo,
    );
  }
  
  @override
  CallParticipantModel copyWith({
    int? uid,
    String? name,
    bool? isVideoEnabled,
    bool? isAudioEnabled,
    bool? isLocal,
    ParticipantVideoSource? videoSource,
    bool? isSharingScreen,
    DateTime? joinTime,
    String? deviceInfo,
  }) {
    return CallParticipantModel(
      uid: uid ?? this.uid,
      name: name ?? this.name,
      isVideoEnabled: isVideoEnabled ?? this.isVideoEnabled,
      isAudioEnabled: isAudioEnabled ?? this.isAudioEnabled,
      isLocal: isLocal ?? this.isLocal,
      videoSource: videoSource ?? this.videoSource,
      isSharingScreen: isSharingScreen ?? this.isSharingScreen,
      joinTime: joinTime ?? this.joinTime,
      deviceInfo: deviceInfo ?? this.deviceInfo,
    );
  }
}