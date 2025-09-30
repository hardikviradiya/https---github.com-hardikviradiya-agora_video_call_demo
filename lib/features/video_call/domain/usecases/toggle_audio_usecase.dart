import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../repositories/video_call_repository.dart';

class ToggleAudioUseCase {
  final VideoCallRepository repository;
  
  ToggleAudioUseCase(this.repository);
  
  Future<Either<Failure, void>> call() async {
    return await repository.toggleLocalAudio();
  }
}