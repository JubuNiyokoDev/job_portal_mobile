import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:loading_icon_button/loading_icon_button.dart';
import 'package:job_portal_mobile/config/theme/app_colors.dart';
import 'package:job_portal_mobile/features/authentication/presentation/bloc/auth_cubit.dart';
import 'package:job_portal_mobile/features/authentication/presentation/bloc/auth_state.dart';
import 'package:floating_snackbar/floating_snackbar.dart';

class ChangePasswordPage extends StatefulWidget {
  const ChangePasswordPage({super.key});

  @override
  State<ChangePasswordPage> createState() => _ChangePasswordPageState();
}

class _ChangePasswordPageState extends State<ChangePasswordPage> {
  final TextEditingController oldPasswordController = TextEditingController();
  final TextEditingController newPasswordController = TextEditingController();
  final TextEditingController confirmNewPasswordController =
      TextEditingController();
  final LoadingButtonController _btnController = LoadingButtonController();
  bool isFormValid = false;
  bool _isOldPasswordVisible = false;
  bool _isNewPasswordVisible = false;
  bool _isConfirmPasswordVisible = false;

  @override
  void initState() {
    super.initState();
    oldPasswordController.addListener(_updateFormValidity);
    newPasswordController.addListener(_updateFormValidity);
    confirmNewPasswordController.addListener(_updateFormValidity);
  }

  void _updateFormValidity() {
    setState(() {
      isFormValid =
          oldPasswordController.text.isNotEmpty &&
          newPasswordController.text.isNotEmpty &&
          confirmNewPasswordController.text.isNotEmpty;
    });
  }

  @override
  void dispose() {
    oldPasswordController.removeListener(_updateFormValidity);
    newPasswordController.removeListener(_updateFormValidity);
    confirmNewPasswordController.removeListener(_updateFormValidity);
    oldPasswordController.dispose();
    newPasswordController.dispose();
    confirmNewPasswordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<AuthCubit, AuthState>(
      listener: (context, state) {
        if (state is AuthLoading) {
          _btnController.start();
        } else if (state is AuthAuthenticated) {
          _btnController.success();
          Future.delayed(const Duration(seconds: 1), () {
            if (mounted) {
              _btnController.reset();
              Navigator.pop(context);
            }
          });
        } else if (state is AuthError) {
          _btnController.error();
          Future.delayed(const Duration(seconds: 1), () {
            if (mounted) {
              _btnController.reset();
            }
          });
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
        bool isLoading = state is AuthLoading;
        final user = state is AuthAuthenticated ? state.userProfile : null;
        final username = user?.username ?? 'me';

        return Padding(
          padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 30.h),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                'Change Password',
                style: TextStyle(
                  fontSize: 28.sp,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
              SizedBox(height: 5.h),
              Text(
                'Update your password securely',
                style: TextStyle(
                  fontSize: 18.sp,
                  color: AppColors.textSecondary,
                ),
              ),
              SizedBox(height: 40.h),
              Card(
                elevation: 4,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16.r),
                ),
                color: AppColors.cardBackground,
                child: Padding(
                  padding: EdgeInsets.all(16.w),
                  child: Column(
                    children: [
                      TextField(
                        controller: oldPasswordController,
                        obscureText: !_isOldPasswordVisible,
                        decoration: InputDecoration(
                          labelText: 'Old Password',
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12.r),
                          ),
                          contentPadding: EdgeInsets.symmetric(
                            horizontal: 12.w,
                            vertical: 10.h,
                          ),
                          suffixIcon: IconButton(
                            icon: Icon(
                              _isOldPasswordVisible
                                  ? Icons.visibility
                                  : Icons.visibility_off,
                              color: AppColors.textSecondary,
                            ),
                            onPressed: () {
                              setState(() {
                                _isOldPasswordVisible = !_isOldPasswordVisible;
                              });
                            },
                          ),
                        ),
                      ),
                      SizedBox(height: 20.h),
                      TextField(
                        controller: newPasswordController,
                        obscureText: !_isNewPasswordVisible,
                        decoration: InputDecoration(
                          labelText: 'New Password',
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12.r),
                          ),
                          contentPadding: EdgeInsets.symmetric(
                            horizontal: 12.w,
                            vertical: 10.h,
                          ),
                          suffixIcon: IconButton(
                            icon: Icon(
                              _isNewPasswordVisible
                                  ? Icons.visibility
                                  : Icons.visibility_off,
                              color: AppColors.textSecondary,
                            ),
                            onPressed: () {
                              setState(() {
                                _isNewPasswordVisible = !_isNewPasswordVisible;
                              });
                            },
                          ),
                        ),
                      ),
                      SizedBox(height: 20.h),
                      TextField(
                        controller: confirmNewPasswordController,
                        obscureText: !_isConfirmPasswordVisible,
                        decoration: InputDecoration(
                          labelText: 'Confirm New Password',
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12.r),
                          ),
                          contentPadding: EdgeInsets.symmetric(
                            horizontal: 12.w,
                            vertical: 10.h,
                          ),
                          suffixIcon: IconButton(
                            icon: Icon(
                              _isConfirmPasswordVisible
                                  ? Icons.visibility
                                  : Icons.visibility_off,
                              color: AppColors.textSecondary,
                            ),
                            onPressed: () {
                              setState(() {
                                _isConfirmPasswordVisible =
                                    !_isConfirmPasswordVisible;
                              });
                            },
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              SizedBox(height: 20.h),
              LoadingButton(
                primaryColor: AppColors.secondary,
                iconColor: Colors.white,
                successColor: AppColors.secondary,
                errorColor: AppColors.error,
                successIcon: HugeIcons.strokeRoundedTextCheck,
                failedIcon: HugeIcons.strokeRoundedAccess,
                iconData: HugeIcons.strokeRoundedLockPassword,
                child: Text(
                  'Change Password',
                  style: TextStyle(color: Colors.white, fontSize: 16.sp),
                ),
                onPressed:
                    isLoading || !isFormValid
                        ? null
                        : () {
                          context.read<AuthCubit>().changePassword(
                            username,
                            oldPasswordController.text,
                            newPasswordController.text,
                            confirmNewPasswordController.text,
                          );
                        },
                controller: _btnController,
                borderRadius: 12.r,
                loaderSize: 24.w,
                duration: const Duration(seconds: 1),
              ),
              SizedBox(height: 16.h),
              TextButton(
                onPressed: () {
                  Navigator.pop(context);
                },
                child: Text(
                  'Cancel',
                  style: TextStyle(fontSize: 14.sp, color: AppColors.error),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
