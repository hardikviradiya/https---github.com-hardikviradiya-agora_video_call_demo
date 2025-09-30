import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../entities/user_list_item.dart';
import '../repositories/user_list_repository.dart';

class GetUsersUseCase {
  final UserListRepository repository;
  
  GetUsersUseCase(this.repository);
  
  Future<Either<Failure, List<UserListItem>>> call({int page = 1}) async {
    return await repository.getUsers(page: page);
  }
}