import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../entities/call_session.dart';
import '../repositories/video_call_repository.dart';

class JoinCallUseCase {
  final VideoCallRepository repository;
  
  JoinCallUseCase(this.repository);
  
  Future<Either<Failure, CallSession>> call(JoinCallParams params) async {
    return await repository.joinChannel(params.channelName, params.uid);
  }
}

class JoinCallParams {
  final String channelName;
  final int uid;
  
  JoinCallParams({required this.channelName, required this.uid});
}