import 'package:equatable/equatable.dart';
import '../../domain/entities/user_list_item.dart';

abstract class UserListState extends Equatable {
  const UserListState();
  
  @override
  List<Object> get props => [];
}

class UserListInitial extends UserListState {}

class UserListLoading extends UserListState {}

class UserListLoaded extends UserListState {
  final List<UserListItem> users;
  final bool isFromCache;
  
  const UserListLoaded(this.users, {this.isFromCache = false});
  
  @override
  List<Object> get props => [users, isFromCache];
}

class UserListError extends UserListState {
  final String message;
  final List<UserListItem>? cachedUsers;
  
  const UserListError(this.message, {this.cachedUsers});
  
  @override
  List<Object> get props => [message, cachedUsers ?? []];
}