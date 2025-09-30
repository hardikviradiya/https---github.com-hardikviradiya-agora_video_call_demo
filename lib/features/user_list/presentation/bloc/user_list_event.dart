import 'package:equatable/equatable.dart';

abstract class UserListEvent extends Equatable {
  const UserListEvent();
  
  @override
  List<Object> get props => [];
}

class LoadUsers extends UserListEvent {
  final int page;
  final bool isRefresh;
  
  const LoadUsers({this.page = 1, this.isRefresh = false});
  
  @override
  List<Object> get props => [page, isRefresh];
}

class LoadCachedUsers extends UserListEvent {}

class RefreshUsers extends UserListEvent {}