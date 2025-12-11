import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:loading_icon_button/loading_icon_button.dart';
import 'package:job_portal_mobile/config/routes/routes.dart';
import 'package:job_portal_mobile/config/theme/app_colors.dart';
import 'package:job_portal_mobile/features/authentication/domain/entities/user_profile.dart';
import 'package:job_portal_mobile/features/authentication/presentation/bloc/auth_cubit.dart';
import 'package:job_portal_mobile/features/authentication/presentation/bloc/auth_state.dart';
import 'package:floating_snackbar/floating_snackbar.dart';

class ProfileActionsWidget extends StatelessWidget {
  final UserProfileEntity user;

  const ProfileActionsWidget({super.key, required this.user});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 10.h),
      child: BlocConsumer<AuthCubit, AuthState>(
        listener: (context, state) {
          if (state is AuthError) {
            floatingSnackBar(
              message: state.message,
              context: context,
              textStyle: const TextStyle(color: Colors.white),
              backgroundColor: AppColors.error,
              duration: const Duration(seconds: 3),
            );
          } else if (state is AuthUnauthenticated) {
            Navigator.pushReplacementNamed(context, AppRoutes.login);
          }
        },
        builder: (context, state) {
          final isAdmin =
              user.roles?.contains('ROLE_ADMIN') == true ||
              user.roles?.contains('ROLE_SUPERUSER') == true;

          return Column(
            children: [
              _buildActionButton(
                context: context,
                label: 'Update Profile',
                icon: HugeIcons.strokeRoundedEdit02,
                onPressed: () {
                  Navigator.pushNamed(context, AppRoutes.editProfile);
                },
              ),
              SizedBox(height: 10.h),
              _buildActionButton(
                context: context,
                label: 'Change Password',
                icon: HugeIcons.strokeRoundedLockPassword,
                onPressed: () {
                  Navigator.pushNamed(context, AppRoutes.changePassword);
                },
              ),
              if (isAdmin) ...[
                SizedBox(height: 10.h),
                _buildActionButton(
                  context: context,
                  label: 'List Users',
                  icon: HugeIcons.strokeRoundedUserMultiple,
                  onPressed: () {
                    context.read<AuthCubit>().listUsers();
                    Navigator.pushNamed(context, AppRoutes.listUsers);
                  },
                ),
              ],
              SizedBox(height: 10.h),
              _buildDeleteButton(context),
            ],
          );
        },
      ),
    );
  }

  Widget _buildActionButton({
    required BuildContext context,
    required String label,
    required IconData icon,
    required VoidCallback onPressed,
  }) {
    return LoadingButton(
      primaryColor: AppColors.primary,
      iconColor: Colors.white,
      successColor: AppColors.primary,
      errorColor: AppColors.error,
      successIcon: HugeIcons.strokeRoundedTextCheck,
      failedIcon: HugeIcons.strokeRoundedAccess,
      iconData: icon,
      child: Text(
        label,
        style: TextStyle(color: Colors.white, fontSize: 16.sp),
      ),
      onPressed: onPressed,
      controller: LoadingButtonController(),
      borderRadius: 12.r,
      loaderSize: 24.w,
      duration: const Duration(seconds: 1),
    );
  }

  Widget _buildDeleteButton(BuildContext context) {
    final LoadingButtonController _deleteBtnController =
        LoadingButtonController();

    return BlocConsumer<AuthCubit, AuthState>(
      listener: (context, state) {
        if (state is AuthLoading) {
          _deleteBtnController.start();
        } else if (state is AuthUnauthenticated) {
          _deleteBtnController.success();
          Future.delayed(const Duration(seconds: 1), () {
            _deleteBtnController.reset();
            Navigator.pushReplacementNamed(context, AppRoutes.login);
          });
        } else if (state is AuthError) {
          _deleteBtnController.error();
          Future.delayed(const Duration(seconds: 1), () {
            _deleteBtnController.reset();
          });
        }
      },
      builder: (context, state) {
        bool isLoading = state is AuthLoading;

        return LoadingButton(
          primaryColor: AppColors.error,
          iconColor: Colors.white,
          successColor: AppColors.error,
          errorColor: AppColors.error,
          successIcon: HugeIcons.strokeRoundedTextCheck,
          failedIcon: HugeIcons.strokeRoundedAccess,
          iconData: HugeIcons.strokeRoundedDelete02,
          child: Text(
            'Delete Account',
            style: TextStyle(color: Colors.white, fontSize: 16.sp),
          ),
          onPressed:
              isLoading
                  ? null
                  : () {
                    context.read<AuthCubit>().deleteAccount(user.username);
                  },
          controller: _deleteBtnController,
          borderRadius: 12.r,
          loaderSize: 24.w,
          duration: const Duration(seconds: 1),
        );
      },
    );
  }
}
