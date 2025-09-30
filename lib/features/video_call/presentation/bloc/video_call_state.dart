import 'package:equatable/equatable.dart';
import '../../domain/entities/call_session.dart';

abstract class VideoCallState extends Equatable {
  const VideoCallState();
  
  @override
  List<Object?> get props => [];
}

class VideoCallInitial extends VideoCallState {}

class VideoCallInitializing extends VideoCallState {}

class VideoCallReady extends VideoCallState {}

class VideoCallConnecting extends VideoCallState {
  final String channelName;
  
  const VideoCallConnecting(this.channelName);
  
  @override
  List<Object> get props => [channelName];
}

class VideoCallConnected extends VideoCallState {
  final CallSession session;
  
  const VideoCallConnected(this.session);
  
  @override
  List<Object> get props => [session];
}

class VideoCallDisconnected extends VideoCallState {}

class VideoCallError extends VideoCallState {
  final String message;
  
  const VideoCallError(this.message);
  
  @override
  List<Object> get props => [message];
}