import '../../../../core/constants/app_constants.dart';
import '../../../../core/errors/exceptions.dart';
import '../../../../core/network/api_client.dart';
import '../models/user_list_item_model.dart';

abstract class UserListRemoteDataSource {
  Future<List<UserListItemModel>> getUsers({int page = 1});
}

class UserListRemoteDataSourceImpl implements UserListRemoteDataSource {
  final ApiClient apiClient;
  
  UserListRemoteDataSourceImpl({required this.apiClient});
  
  @override
  Future<List<UserListItemModel>> getUsers({int page = 1}) async {
    try {
      final response = await apiClient.get(
        AppConstants.usersEndpoint,
        queryParameters: {'page': page},
      );
      
      if (response.statusCode == 200) {
        final data = response.data['data'] as List;
        return data.map((json) => UserListItemModel.fromJson(json)).toList();
      } else {
        throw ServerException('Failed to fetch users: ${response.statusMessage}');
      }
    } catch (e) {
      if (e is ServerException || e is NetworkException) {
        rethrow;
      }
      throw ServerException('Failed to fetch users: ${e.toString()}');
    }
  }
}