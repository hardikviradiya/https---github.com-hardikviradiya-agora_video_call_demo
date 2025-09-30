import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../entities/user_list_item.dart';
import '../repositories/user_list_repository.dart';

class GetCachedUsersUseCase {
  final UserListRepository repository;
  
  GetCachedUsersUseCase(this.repository);
  
  Future<Either<Failure, List<UserListItem>>> call() async {
    return await repository.getCachedUsers();
  }
}