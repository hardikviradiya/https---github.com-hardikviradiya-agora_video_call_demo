import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../repositories/screen_share_repository.dart';

class StopScreenShareUseCase implements UseCase<void, NoParams> {
  final ScreenShareRepository repository;

  StopScreenShareUseCase(this.repository);

  @override
  Future<Either<Failure, void>> call(NoParams params) async {
    return await repository.stopScreenShare();
  }
}