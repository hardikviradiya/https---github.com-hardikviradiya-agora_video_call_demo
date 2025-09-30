import '../../../../core/constants/app_constants.dart';
import '../../../../core/errors/exceptions.dart';
import '../../../../core/network/api_client.dart';
import '../models/user_model.dart';

abstract class AuthRemoteDataSource {
  Future<UserModel> login(String email, String password);
}

class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  final ApiClient apiClient;
  
  AuthRemoteDataSourceImpl({required this.apiClient});
  
  @override
  Future<UserModel> login(String email, String password) async {
    try {
      final response = await apiClient.post(
        AppConstants.loginEndpoint,
        data: {
          'email': email,
          'password': password,
        },
      );
      
      if (response.statusCode == 200) {
        // Mock user data since ReqRes API doesn't return full user info on login
        final mockUser = UserModel(
          id: 1,
          email: email,
          firstName: 'Eve',
          lastName: 'Holt',
          avatar: 'https://reqres.in/img/faces/4-image.jpg',
          token: response.data['token'],
        );
        return mockUser;
      } else {
        throw ServerException('Login failed: ${response.statusMessage}');
      }
    } catch (e) {
      if (e is ServerException || e is NetworkException) {
        rethrow;
      }
      throw ServerException('Login failed: ${e.toString()}');
    }
  }
}