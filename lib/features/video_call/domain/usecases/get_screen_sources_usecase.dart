import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/screen_share_source.dart';
import '../repositories/screen_share_repository.dart';

class GetScreenSourcesUseCase implements UseCase<List<ScreenShareSource>, NoParams> {
  final ScreenShareRepository repository;

  GetScreenSourcesUseCase(this.repository);

  @override
  Future<Either<Failure, List<ScreenShareSource>>> call(NoParams params) async {
    return await repository.getAvailableSources();
  }
}