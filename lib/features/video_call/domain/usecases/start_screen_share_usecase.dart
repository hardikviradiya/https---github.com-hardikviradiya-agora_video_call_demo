import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/screen_share_session.dart';
import '../entities/screen_share_source.dart';
import '../repositories/screen_share_repository.dart';

class StartScreenShareParams {
  final String channelName;
  final ScreenShareSource source;
  final int? uid;
  final bool includeAudio;

  const StartScreenShareParams({
    required this.channelName,
    required this.source,
    this.uid,
    this.includeAudio = false,
  });
}

class StartScreenShareUseCase implements UseCase<ScreenShareSession, StartScreenShareParams> {
  final ScreenShareRepository repository;

  StartScreenShareUseCase(this.repository);

  @override
  Future<Either<Failure, ScreenShareSession>> call(StartScreenShareParams params) async {
    return await repository.startScreenShare(
      channelName: params.channelName,
      source: params.source,
      uid: params.uid,
      includeAudio: params.includeAudio,
    );
  }
}