import 'package:get_it/get_it.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';

// Auth
import '../../features/auth/data/datasources/auth_local_datasource.dart';
import '../../features/auth/data/datasources/auth_remote_datasource.dart';
import '../../features/auth/data/repositories/auth_repository_impl.dart';
import '../../features/auth/domain/repositories/auth_repository.dart';
import '../../features/auth/domain/usecases/get_current_user_usecase.dart';
import '../../features/auth/domain/usecases/login_usecase.dart';
import '../../features/auth/domain/usecases/logout_usecase.dart';
import '../../features/auth/presentation/bloc/auth_bloc.dart';
// User List
import '../../features/user_list/data/datasources/user_list_local_datasource.dart';
import '../../features/user_list/data/datasources/user_list_remote_datasource.dart';
import '../../features/user_list/data/models/user_list_item_model.dart';
import '../../features/user_list/data/repositories/user_list_repository_impl.dart';
import '../../features/user_list/domain/repositories/user_list_repository.dart';
import '../../features/user_list/domain/usecases/get_cached_users_usecase.dart';
import '../../features/user_list/domain/usecases/get_users_usecase.dart';
import '../../features/user_list/presentation/bloc/user_list_bloc.dart';
// Video Call
import '../../features/video_call/data/datasources/agora_video_call_datasource.dart';
import '../../features/video_call/data/repositories/video_call_repository_impl.dart';
import '../../features/video_call/domain/repositories/video_call_repository.dart';
import '../../features/video_call/domain/usecases/join_call_usecase.dart';
import '../../features/video_call/domain/usecases/leave_call_usecase.dart';
import '../../features/video_call/domain/usecases/toggle_audio_usecase.dart';
import '../../features/video_call/domain/usecases/toggle_video_usecase.dart';
import '../../features/video_call/presentation/bloc/video_call_bloc.dart';
// Core
import '../network/api_client.dart';
import '../network/network_info.dart';

final sl = GetIt.instance;

Future<void> init() async {
  // Initialize Hive
  await Hive.initFlutter();
  Hive.registerAdapter(UserListItemModelAdapter());

  //! Features - Auth
  // Bloc
  sl.registerFactory(
    () => AuthBloc(loginUseCase: sl(), logoutUseCase: sl(), getCurrentUserUseCase: sl()),
  );

  // Use cases
  sl.registerLazySingleton(() => LoginUseCase(sl()));
  sl.registerLazySingleton(() => LogoutUseCase(sl()));
  sl.registerLazySingleton(() => GetCurrentUserUseCase(sl()));

  // Repository
  sl.registerLazySingleton<AuthRepository>(
    () => AuthRepositoryImpl(remoteDataSource: sl(), localDataSource: sl(), networkInfo: sl()),
  );

  // Data sources
  sl.registerLazySingleton<AuthRemoteDataSource>(() => AuthRemoteDataSourceImpl(apiClient: sl()));
  sl.registerLazySingleton<AuthLocalDataSource>(
    () => AuthLocalDataSourceImpl(sharedPreferences: sl()),
  );

  //! Features - User List
  // Bloc
  sl.registerFactory(() => UserListBloc(getUsersUseCase: sl(), getCachedUsersUseCase: sl()));

  // Use cases
  sl.registerLazySingleton(() => GetUsersUseCase(sl()));
  sl.registerLazySingleton(() => GetCachedUsersUseCase(sl()));

  // Repository
  sl.registerLazySingleton<UserListRepository>(
    () => UserListRepositoryImpl(remoteDataSource: sl(), localDataSource: sl(), networkInfo: sl()),
  );

  // Data sources
  sl.registerLazySingleton<UserListRemoteDataSource>(
    () => UserListRemoteDataSourceImpl(apiClient: sl()),
  );
  sl.registerLazySingleton<UserListLocalDataSource>(() => UserListLocalDataSourceImpl());

  //! Features - Video Call
  // Bloc
  sl.registerFactory(
    () => VideoCallBloc(
      repository: sl(),
      joinCallUseCase: sl(),
      leaveCallUseCase: sl(),
      toggleVideoUseCase: sl(),
      toggleAudioUseCase: sl(),
    ),
  );

  // Use cases
  sl.registerLazySingleton(() => JoinCallUseCase(sl()));
  sl.registerLazySingleton(() => LeaveCallUseCase(sl()));
  sl.registerLazySingleton(() => ToggleVideoUseCase(sl()));
  sl.registerLazySingleton(() => ToggleAudioUseCase(sl()));

  // Repository
  sl.registerLazySingleton<VideoCallRepository>(() => VideoCallRepositoryImpl(dataSource: sl()));

  // Data sources
  sl.registerLazySingleton<AgoraVideoCallDataSource>(() => AgoraVideoCallDataSourceImpl());

  //! Core
  sl.registerLazySingleton(() => ApiClient());
  sl.registerLazySingleton<NetworkInfo>(() => NetworkInfoImpl());

  //! External
  final sharedPreferences = await SharedPreferences.getInstance();
  sl.registerLazySingleton(() => sharedPreferences);
}
