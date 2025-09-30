import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/entities/call_session.dart';
import '../../domain/repositories/video_call_repository.dart';
import '../../domain/usecases/join_call_usecase.dart';
import '../../domain/usecases/leave_call_usecase.dart';
import '../../domain/usecases/toggle_audio_usecase.dart';
import '../../domain/usecases/toggle_video_usecase.dart';
import 'video_call_event.dart';
import 'video_call_state.dart';

class VideoCallBloc extends Bloc<VideoCallEvent, VideoCallState> {
  final VideoCallRepository repository;
  final JoinCallUseCase joinCallUseCase;
  final LeaveCallUseCase leaveCallUseCase;
  final ToggleVideoUseCase toggleVideoUseCase;
  final ToggleAudioUseCase toggleAudioUseCase;
  
  StreamSubscription<CallSession>? _callSessionSubscription;
  
  VideoCallBloc({
    required this.repository,
    required this.joinCallUseCase,
    required this.leaveCallUseCase,
    required this.toggleVideoUseCase,
    required this.toggleAudioUseCase,
  }) : super(VideoCallInitial()) {
    on<InitializeCall>(_onInitializeCall);
    on<JoinCall>(_onJoinCall);
    on<LeaveCall>(_onLeaveCall);
    on<ToggleVideo>(_onToggleVideo);
    on<ToggleAudio>(_onToggleAudio);
    on<SwitchCamera>(_onSwitchCamera);
    on<StartScreenShare>(_onStartScreenShare);
    on<StopScreenShare>(_onStopScreenShare);
    on<CallSessionUpdated>(_onCallSessionUpdated);
    
    // Listen to call session updates
    _callSessionSubscription = repository.callSessionStream.listen(
      (session) => add(CallSessionUpdated(session)),
    );
  }
  
  Future<void> _onInitializeCall(InitializeCall event, Emitter<VideoCallState> emit) async {
    emit(VideoCallInitializing());
    
    final result = await repository.initializeEngine();
    
    result.fold(
      (failure) => emit(VideoCallError(failure.message)),
      (_) => emit(VideoCallReady()),
    );
  }
  
  Future<void> _onJoinCall(JoinCall event, Emitter<VideoCallState> emit) async {
    emit(VideoCallConnecting(event.channelName));
    
    final result = await joinCallUseCase(JoinCallParams(
      channelName: event.channelName,
      uid: event.uid,
    ));
    
    result.fold(
      (failure) => emit(VideoCallError(failure.message)),
      (session) => emit(VideoCallConnected(session)),
    );
  }
  
  Future<void> _onLeaveCall(LeaveCall event, Emitter<VideoCallState> emit) async {
    final result = await leaveCallUseCase();
    
    result.fold(
      (failure) => emit(VideoCallError(failure.message)),
      (_) => emit(VideoCallDisconnected()),
    );
  }
  
  Future<void> _onToggleVideo(ToggleVideo event, Emitter<VideoCallState> emit) async {
    final result = await toggleVideoUseCase();
    
    result.fold(
      (failure) => emit(VideoCallError(failure.message)),
      (_) {}, // State will be updated via stream
    );
  }
  
  Future<void> _onToggleAudio(ToggleAudio event, Emitter<VideoCallState> emit) async {
    final result = await toggleAudioUseCase();
    
    result.fold(
      (failure) => emit(VideoCallError(failure.message)),
      (_) {}, // State will be updated via stream
    );
  }
  
  Future<void> _onSwitchCamera(SwitchCamera event, Emitter<VideoCallState> emit) async {
    final result = await repository.switchCamera();
    
    result.fold(
      (failure) => emit(VideoCallError(failure.message)),
      (_) {}, // No state change needed
    );
  }
  
  Future<void> _onStartScreenShare(StartScreenShare event, Emitter<VideoCallState> emit) async {
    final result = await repository.startScreenShare();
    
    result.fold(
      (failure) => emit(VideoCallError(failure.message)),
      (_) {}, // State will be updated via stream
    );
  }
  
  Future<void> _onStopScreenShare(StopScreenShare event, Emitter<VideoCallState> emit) async {
    final result = await repository.stopScreenShare();
    
    result.fold(
      (failure) => emit(VideoCallError(failure.message)),
      (_) {}, // State will be updated via stream
    );
  }
  
  void _onCallSessionUpdated(CallSessionUpdated event, Emitter<VideoCallState> emit) {
    final session = event.session as CallSession;
    
    switch (session.status) {
      case CallStatus.idle:
        emit(VideoCallReady());
        break;
      case CallStatus.connecting:
        emit(VideoCallConnecting(session.channelName));
        break;
      case CallStatus.connected:
        emit(VideoCallConnected(session));
        break;
      case CallStatus.disconnected:
        emit(VideoCallDisconnected());
        break;
      case CallStatus.failed:
        emit(VideoCallError(session.error ?? 'Call failed'));
        break;
    }
  }
  
  @override
  Future<void> close() async {
    await _callSessionSubscription?.cancel();
    await repository.dispose();
    return super.close();
  }
}