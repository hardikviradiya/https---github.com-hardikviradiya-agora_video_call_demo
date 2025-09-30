import 'package:hive/hive.dart';
import '../../../../core/errors/exceptions.dart';
import '../models/user_list_item_model.dart';

abstract class UserListLocalDataSource {
  Future<List<UserListItemModel>> getCachedUsers();
  Future<void> cacheUsers(List<UserListItemModel> users);
  Future<void> clearCache();
}

class UserListLocalDataSourceImpl implements UserListLocalDataSource {
  static const String _boxName = 'users_box';
  
  @override
  Future<List<UserListItemModel>> getCachedUsers() async {
    try {
      final box = await Hive.openBox<UserListItemModel>(_boxName);
      return box.values.toList();
    } catch (e) {
      throw CacheException('Failed to get cached users: ${e.toString()}');
    }
  }
  
  @override
  Future<void> cacheUsers(List<UserListItemModel> users) async {
    try {
      final box = await Hive.openBox<UserListItemModel>(_boxName);
      await box.clear();
      for (int i = 0; i < users.length; i++) {
        await box.put(i, users[i]);
      }
    } catch (e) {
      throw CacheException('Failed to cache users: ${e.toString()}');
    }
  }
  
  @override
  Future<void> clearCache() async {
    try {
      final box = await Hive.openBox<UserListItemModel>(_boxName);
      await box.clear();
    } catch (e) {
      throw CacheException('Failed to clear cache: ${e.toString()}');
    }
  }
}