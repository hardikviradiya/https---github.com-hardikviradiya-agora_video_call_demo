import 'package:equatable/equatable.dart';

enum ParticipantVideoSource {
  camera,
  screen,
  none,
}

class CallParticipant extends Equatable {
  final int uid;
  final String? name;
  final bool isVideoEnabled;
  final bool isAudioEnabled;
  final bool isLocal;
  final ParticipantVideoSource videoSource;
  final bool isSharingScreen;
  final DateTime? joinTime;
  final String? deviceInfo;
  
  const CallParticipant({
    required this.uid,
    this.name,
    this.isVideoEnabled = true,
    this.isAudioEnabled = true,
    this.isLocal = false,
    this.videoSource = ParticipantVideoSource.camera,
    this.isSharingScreen = false,
    this.joinTime,
    this.deviceInfo,
  });
  
  CallParticipant copyWith({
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
    return CallParticipant(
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

  bool get isShowingCamera => videoSource == ParticipantVideoSource.camera && isVideoEnabled;
  bool get isShowingScreen => videoSource == ParticipantVideoSource.screen && isVideoEnabled;
  bool get hasVideo => isVideoEnabled && videoSource != ParticipantVideoSource.none;
  
  String get displayName => name ?? 'User $uid';
  String get videoSourceLabel {
    switch (videoSource) {
      case ParticipantVideoSource.camera:
        return 'Camera';
      case ParticipantVideoSource.screen:
        return 'Screen';
      case ParticipantVideoSource.none:
        return 'No Video';
    }
  }
  
  @override
  List<Object?> get props => [
    uid, 
    name, 
    isVideoEnabled, 
    isAudioEnabled, 
    isLocal, 
    videoSource, 
    isSharingScreen,
    joinTime,
    deviceInfo,
  ];
}