import 'package:dartz/dartz.dart';
import '../../../../core/errors/exceptions.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/network/network_info.dart';
import '../../domain/entities/user_list_item.dart';
import '../../domain/repositories/user_list_repository.dart';
import '../datasources/user_list_local_datasource.dart';
import '../datasources/user_list_remote_datasource.dart';

class UserListRepositoryImpl implements UserListRepository {
  final UserListRemoteDataSource remoteDataSource;
  final UserListLocalDataSource localDataSource;
  final NetworkInfo networkInfo;
  
  UserListRepositoryImpl({
    required this.remoteDataSource,
    required this.localDataSource,
    required this.networkInfo,
  });
  
  @override
  Future<Either<Failure, List<UserListItem>>> getUsers({int page = 1}) async {
    try {
      if (await networkInfo.isConnected) {
        final users = await remoteDataSource.getUsers(page: page);
        await localDataSource.cacheUsers(users);
        return Right(users);
      } else {
        final cachedUsers = await localDataSource.getCachedUsers();
        if (cachedUsers.isNotEmpty) {
          return Right(cachedUsers);
        } else {
          return const Left(NetworkFailure('No internet connection and no cached data'));
        }
      }
    } on ServerException catch (e) {
      // Try to return cached data on server error
      try {
        final cachedUsers = await localDataSource.getCachedUsers();
        if (cachedUsers.isNotEmpty) {
          return Right(cachedUsers);
        }
      } catch (_) {}
      return Left(ServerFailure(e.message));
    } on NetworkException catch (e) {
      // Try to return cached data on network error
      try {
        final cachedUsers = await localDataSource.getCachedUsers();
        if (cachedUsers.isNotEmpty) {
          return Right(cachedUsers);
        }
      } catch (_) {}
      return Left(NetworkFailure(e.message));
    } on CacheException catch (e) {
      return Left(CacheFailure(e.message));
    } catch (e) {
      return Left(ServerFailure('Failed to get users: ${e.toString()}'));
    }
  }
  
  @override
  Future<Either<Failure, List<UserListItem>>> getCachedUsers() async {
    try {
      final users = await localDataSource.getCachedUsers();
      return Right(users);
    } on CacheException catch (e) {
      return Left(CacheFailure(e.message));
    } catch (e) {
      return Left(CacheFailure('Failed to get cached users: ${e.toString()}'));
    }
  }
}