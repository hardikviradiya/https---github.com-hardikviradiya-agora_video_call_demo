import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';

import 'package:flutter_video_call_hipster_demo/core/errors/failures.dart';
import 'package:flutter_video_call_hipster_demo/features/auth/domain/entities/user.dart';
import 'package:flutter_video_call_hipster_demo/features/auth/domain/repositories/auth_repository.dart';
import 'package:flutter_video_call_hipster_demo/features/auth/domain/usecases/login_usecase.dart';

import 'login_usecase_test.mocks.dart';

@GenerateMocks([AuthRepository])
void main() {
  late LoginUseCase usecase;
  late MockAuthRepository mockAuthRepository;

  setUp(() {
    mockAuthRepository = MockAuthRepository();
    usecase = LoginUseCase(mockAuthRepository);
  });

  const testEmail = 'test@example.com';
  const testPassword = 'password123';
  const testUser = User(
    id: 1,
    email: testEmail,
    firstName: 'Test',
    lastName: 'User',
    avatar: 'https://example.com/avatar.jpg',
    token: 'test_token',
  );

  test('should get user from the repository when login is successful', () async {
    // arrange
    when(mockAuthRepository.login(any, any))
        .thenAnswer((_) async => const Right(testUser));

    // act
    final result = await usecase(LoginParams(
      email: testEmail,
      password: testPassword,
    ));

    // assert
    expect(result, const Right(testUser));
    verify(mockAuthRepository.login(testEmail, testPassword));
    verifyNoMoreInteractions(mockAuthRepository);
  });

  test('should return failure when login fails', () async {
    // arrange
    when(mockAuthRepository.login(any, any))
        .thenAnswer((_) async => const Left(AuthFailure('Login failed')));

    // act
    final result = await usecase(LoginParams(
      email: testEmail,
      password: testPassword,
    ));

    // assert
    expect(result, const Left(AuthFailure('Login failed')));
    verify(mockAuthRepository.login(testEmail, testPassword));
    verifyNoMoreInteractions(mockAuthRepository);
  });
}