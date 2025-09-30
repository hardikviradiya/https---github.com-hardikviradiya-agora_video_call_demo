import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/usecases/get_cached_users_usecase.dart';
import '../../domain/usecases/get_users_usecase.dart';
import 'user_list_event.dart';
import 'user_list_state.dart';

class UserListBloc extends Bloc<UserListEvent, UserListState> {
  final GetUsersUseCase getUsersUseCase;
  final GetCachedUsersUseCase getCachedUsersUseCase;
  
  UserListBloc({
    required this.getUsersUseCase,
    required this.getCachedUsersUseCase,
  }) : super(UserListInitial()) {
    on<LoadUsers>(_onLoadUsers);
    on<LoadCachedUsers>(_onLoadCachedUsers);
    on<RefreshUsers>(_onRefreshUsers);
  }
  
  Future<void> _onLoadUsers(LoadUsers event, Emitter<UserListState> emit) async {
    if (event.isRefresh) {
      emit(UserListLoading());
    } else if (state is! UserListLoaded) {
      emit(UserListLoading());
    }
    
    final result = await getUsersUseCase(page: event.page);
    
    result.fold(
      (failure) => emit(UserListError(failure.message)),
      (users) => emit(UserListLoaded(users)),
    );
  }
  
  Future<void> _onLoadCachedUsers(LoadCachedUsers event, Emitter<UserListState> emit) async {
    emit(UserListLoading());
    
    final result = await getCachedUsersUseCase();
    
    result.fold(
      (failure) => emit(UserListError(failure.message)),
      (users) => emit(UserListLoaded(users, isFromCache: true)),
    );
  }
  
  Future<void> _onRefreshUsers(RefreshUsers event, Emitter<UserListState> emit) async {
    add(const LoadUsers(isRefresh: true));
  }
}