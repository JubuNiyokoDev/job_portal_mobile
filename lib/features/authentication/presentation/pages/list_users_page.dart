import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:job_portal_mobile/config/theme/app_colors.dart';
import 'package:job_portal_mobile/features/authentication/presentation/bloc/auth_cubit.dart';
import 'package:job_portal_mobile/features/authentication/presentation/bloc/auth_state.dart';
import 'package:job_portal_mobile/features/authentication/presentation/widgets/user_list_item_widget.dart';
import 'package:floating_snackbar/floating_snackbar.dart';

class ListUsersPage extends StatelessWidget {
  const ListUsersPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<AuthCubit, AuthState>(
      listener: (context, state) {
        if (state is AuthError) {
          floatingSnackBar(
            message: state.message,
            context: context,
            textStyle: const TextStyle(color: Colors.white),
            backgroundColor: AppColors.error,
            duration: const Duration(seconds: 3),
          );
        }
      },
      builder: (context, state) {
        if (state is AuthAuthenticatedWithUsers) {
          final users = state.users;
          return Column(
            children: [
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 20.h),
                child: Text(
                  'Manage Users',
                  style: TextStyle(
                    fontSize: 28.sp,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
              Expanded(
                child: ListView.builder(
                  padding: EdgeInsets.symmetric(
                    horizontal: 20.w,
                    vertical: 10.h,
                  ),
                  itemCount: users.length,
                  itemBuilder: (context, index) {
                    return UserListItemWidget(user: users[index]);
                  },
                ),
              ),
            ],
          );
        } else if (state is AuthLoading) {
          return const Center(child: CircularProgressIndicator());
        } else {
          return Center(
            child: Text(
              'Unable to load users.',
              style: TextStyle(color: AppColors.textSecondary),
            ),
          );
        }
      },
    );
  }
}
