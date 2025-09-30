import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../entities/user_list_item.dart';

abstract class UserListRepository {
  Future<Either<Failure, List<UserListItem>>> getUsers({int page = 1});
  Future<Either<Failure, List<UserListItem>>> getCachedUsers();
}