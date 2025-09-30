import 'package:dartz/dartz.dart';

import '../../../../core/errors/failures.dart';
import '../entities/call_session.dart';

abstract class VideoCallRepository {
  Future<Either<Failure, void>> initializeEngine();
  Future<Either<Failure, CallSession>> joinChannel(String channelName, int uid);
  Future<Either<Failure, void>> leaveChannel();
  Future<Either<Failure, void>> toggleLocalVideo();
  Future<Either<Failure, void>> toggleLocalAudio();
  Future<Either<Failure, void>> switchCamera();
  Future<Either<Failure, void>> startScreenShare();
  Future<Either<Failure, void>> stopScreenShare();
  Stream<CallSession> get callSessionStream;
  Future<Either<Failure, void>> dispose();
}