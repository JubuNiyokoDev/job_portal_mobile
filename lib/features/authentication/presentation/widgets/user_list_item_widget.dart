import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:loading_icon_button/loading_icon_button.dart';
import 'package:job_portal_mobile/config/theme/app_colors.dart';
import 'package:job_portal_mobile/features/authentication/domain/entities/user_profile.dart';
import 'package:job_portal_mobile/features/authentication/presentation/bloc/auth_cubit.dart';
import 'package:job_portal_mobile/features/authentication/presentation/bloc/auth_state.dart';

class UserListItemWidget extends StatelessWidget {
  final UserProfileEntity user;

  const UserListItemWidget({super.key, required this.user});

  @override
  Widget build(BuildContext context) {
    final LoadingButtonController _banBtnController = LoadingButtonController();

    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
      color: AppColors.cardBackground,
      margin: EdgeInsets.symmetric(vertical: 8.h),
      child: Padding(
        padding: EdgeInsets.all(12.w),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  user.username,
                  style: TextStyle(
                    fontSize: 16.sp,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
                SizedBox(height: 4.h),
                Text(
                  user.email ?? 'Not provided',
                  style: TextStyle(
                    fontSize: 14.sp,
                    color: AppColors.textSecondary,
                  ),
                ),
                SizedBox(height: 4.h),
                Text(
                  user.isBanned == true ? 'Banned' : 'Active',
                  style: TextStyle(
                    fontSize: 14.sp,
                    color:
                        user.isBanned == true
                            ? AppColors.error
                            : AppColors.secondary,
                  ),
                ),
              ],
            ),
            BlocConsumer<AuthCubit, AuthState>(
              listener: (context, state) {
                if (state is AuthLoading) {
                  _banBtnController.start();
                } else if (state is AuthAuthenticated) {
                  _banBtnController.success();
                  Future.delayed(const Duration(seconds: 1), () {
                    _banBtnController.reset();
                    context.read<AuthCubit>().listUsers(); // Refresh the list
                  });
                } else if (state is AuthError) {
                  _banBtnController.error();
                  Future.delayed(const Duration(seconds: 1), () {
                    _banBtnController.reset();
                  });
                }
              },
              builder: (context, state) {
                bool isLoading = state is AuthLoading;

                return LoadingButton(
                  primaryColor:
                      user.isBanned == true
                          ? AppColors.secondary
                          : AppColors.error,
                  iconColor: Colors.white,
                  successColor:
                      user.isBanned == true
                          ? AppColors.secondary
                          : AppColors.error,
                  errorColor: AppColors.error,
                  successIcon: HugeIcons.strokeRoundedTextCheck,
                  failedIcon: HugeIcons.strokeRoundedAccess,
                  iconData:
                      user.isBanned == true
                          ? HugeIcons.strokeRoundedTextCheck
                          : HugeIcons.strokeRoundedFileBlock,
                  child: Text(
                    user.isBanned == true ? 'Unban' : 'Ban',
                    style: TextStyle(color: Colors.white, fontSize: 14.sp),
                  ),
                  onPressed:
                      isLoading
                          ? null
                          : () {
                            context.read<AuthCubit>().toggleBan(user.username);
                          },
                  controller: _banBtnController,
                  borderRadius: 12.r,
                  loaderSize: 20.w,
                  duration: const Duration(seconds: 1),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
