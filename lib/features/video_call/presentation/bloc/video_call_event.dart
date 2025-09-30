import 'package:equatable/equatable.dart';

abstract class VideoCallEvent extends Equatable {
  const VideoCallEvent();
  
  @override
  List<Object> get props => [];
}

class InitializeCall extends VideoCallEvent {}

class JoinCall extends VideoCallEvent {
  final String channelName;
  final int uid;
  
  const JoinCall({required this.channelName, this.uid = 0});
  
  @override
  List<Object> get props => [channelName, uid];
}

class LeaveCall extends VideoCallEvent {}

class ToggleVideo extends VideoCallEvent {}

class ToggleAudio extends VideoCallEvent {}

class SwitchCamera extends VideoCallEvent {}

class StartScreenShare extends VideoCallEvent {}

class StopScreenShare extends VideoCallEvent {}

class CallSessionUpdated extends VideoCallEvent {
  final dynamic session;
  
  const CallSessionUpdated(this.session);
  
  @override
  List<Object> get props => [session];
}