import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../entities/screen_share_session.dart';
import '../entities/screen_share_source.dart';

abstract class ScreenShareRepository {
  Future<Either<Failure, void>> initializeEngine();
  Future<Either<Failure, List<ScreenShareSource>>> getAvailableSources();
  Future<Either<Failure, ScreenShareSession>> startScreenShare({
    required String channelName,
    required ScreenShareSource source,
    int? uid,
    bool includeAudio = false,
  });
  Future<Either<Failure, void>> stopScreenShare();
  Future<Either<Failure, void>> switchSource(ScreenShareSource source);
  Stream<ScreenShareSession> get sessionStream;
  Future<Either<Failure, void>> dispose();
}