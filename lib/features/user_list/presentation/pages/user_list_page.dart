import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../../auth/presentation/bloc/auth_event.dart';
import '../bloc/user_list_bloc.dart';
import '../bloc/user_list_event.dart';
import '../bloc/user_list_state.dart';
import '../widgets/user_list_item_widget.dart';

class UserListPage extends StatefulWidget {
  const UserListPage({super.key});

  @override
  State<UserListPage> createState() => _UserListPageState();
}

class _UserListPageState extends State<UserListPage> {
  @override
  void initState() {
    super.initState();
    context.read<UserListBloc>().add(const LoadUsers());
  }

  void _handleLogout() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Logout'),
        content: const Text('Are you sure you want to logout?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              context.read<AuthBloc>().add(LogoutRequested());
              context.go('/login');
            },
            child: const Text('Logout'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Users'),
        backgroundColor: AppColors.primary,
        foregroundColor: AppColors.textWhite,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.video_call),
            onPressed: () => context.go('/video-call'),
            tooltip: 'Video Call',
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: _handleLogout,
            tooltip: 'Logout',
          ),
        ],
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: AppColors.backgroundGradient,
        ),
        child: BlocBuilder<UserListBloc, UserListState>(
          builder: (context, state) {
            if (state is UserListLoading) {
              return const Center(
                child: CircularProgressIndicator(
                  valueColor: AlwaysStoppedAnimation<Color>(AppColors.primary),
                ),
              );
            } else if (state is UserListLoaded) {
              return RefreshIndicator(
                onRefresh: () async {
                  context.read<UserListBloc>().add(RefreshUsers());
                },
                color: AppColors.primary,
                child: Column(
                  children: [
                    if (state.isFromCache)
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(AppConstants.smallPadding),
                        color: AppColors.warning.withOpacity(0.1),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.offline_bolt,
                              color: AppColors.warning,
                              size: 16,
                            ),
                            const SizedBox(width: AppConstants.smallPadding),
                            Text(
                              'Showing cached data (offline mode)',
                              style: AppTextStyles.bodySmall.copyWith(
                                color: AppColors.warning,
                              ),
                            ),
                          ],
                        ),
                      ),
                    Expanded(
                      child: state.users.isEmpty
                          ? Center(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  const Icon(
                                    Icons.people_outline,
                                    size: 64,
                                    color: AppColors.textLight,
                                  ),
                                  const SizedBox(height: AppConstants.defaultPadding),
                                  Text(
                                    'No users found',
                                    style: AppTextStyles.h4.copyWith(
                                      color: AppColors.textLight,
                                    ),
                                  ),
                                ],
                              ),
                            )
                          : ListView.builder(
                              padding: const EdgeInsets.all(AppConstants.defaultPadding),
                              itemCount: state.users.length,
                              itemBuilder: (context, index) {
                                return UserListItemWidget(
                                  user: state.users[index],
                                  onTap: () {
                                    // Navigate to video call with this user
                                    context.go('/video-call');
                                  },
                                );
                              },
                            ),
                    ),
                  ],
                ),
              );
            } else if (state is UserListError) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(AppConstants.defaultPadding),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(
                        Icons.error_outline,
                        size: 64,
                        color: AppColors.error,
                      ),
                      const SizedBox(height: AppConstants.defaultPadding),
                      Text(
                        'Error',
                        style: AppTextStyles.h4.copyWith(
                          color: AppColors.error,
                        ),
                      ),
                      const SizedBox(height: AppConstants.smallPadding),
                      Text(
                        state.message,
                        style: AppTextStyles.bodyMedium.copyWith(
                          color: AppColors.textSecondary,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: AppConstants.defaultPadding),
                      ElevatedButton(
                        onPressed: () {
                          context.read<UserListBloc>().add(const LoadUsers());
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          foregroundColor: AppColors.textWhite,
                        ),
                        child: const Text('Retry'),
                      ),
                      if (state.cachedUsers != null && state.cachedUsers!.isNotEmpty) ...[
                        const SizedBox(height: AppConstants.smallPadding),
                        TextButton(
                          onPressed: () {
                            context.read<UserListBloc>().add(LoadCachedUsers());
                          },
                          child: const Text('Load Cached Data'),
                        ),
                      ],
                    ],
                  ),
                ),
              );
            }
            
            return const SizedBox.shrink();
          },
        ),
      ),
    );
  }
}