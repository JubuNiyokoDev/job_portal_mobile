import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:job_portal_mobile/config/routes/routes.dart';
import 'package:loading_icon_button/loading_icon_button.dart';
import 'package:job_portal_mobile/features/authentication/presentation/bloc/auth_cubit.dart';
import 'package:job_portal_mobile/features/authentication/presentation/bloc/auth_state.dart';
import 'package:job_portal_mobile/config/theme/app_colors.dart';
import 'package:floating_snackbar/floating_snackbar.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final TextEditingController usernameController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final LoadingButtonController _btnController = LoadingButtonController();
  bool isFormValid = false;
  bool _isPasswordVisible = false;

  @override
  void initState() {
    super.initState();
    usernameController.addListener(_updateFormValidity);
    passwordController.addListener(_updateFormValidity);
  }

  void _updateFormValidity() {
    setState(() {
      isFormValid =
          usernameController.text.isNotEmpty &&
          passwordController.text.isNotEmpty;
    });
  }

  @override
  void dispose() {
    usernameController.removeListener(_updateFormValidity);
    passwordController.removeListener(_updateFormValidity);
    usernameController.dispose();
    passwordController.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: SingleChildScrollView(
        child: Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: 400.w),
            child: BlocConsumer<AuthCubit, AuthState>(
              listener: (context, state) {
                if (state is AuthLoading) {
                  _btnController.start();
                } else if (state is AuthAuthenticated) {
                  _btnController.success();
                  Future.delayed(const Duration(seconds: 1), () {
                    if (mounted) {
                      _btnController.reset();
                      Navigator.pushReplacementNamed(context, AppRoutes.home);
                    }
                  });
                } else if (state is AuthError) {
                  _btnController.error();
                  Future.delayed(const Duration(seconds: 1), () {
                    _btnController.reset();
                  });
                  floatingSnackBar(
                    message: state.message,
                    context: context,
                    textStyle: const TextStyle(color: Colors.white),
                    backgroundColor: AppColors.error,
                    duration: const Duration(seconds: 3),
                  );
                } else if (state is AuthUnauthenticated) {
                  _btnController
                      .reset(); // S'assurer que le bouton revient à l'état initial
                }
              },
              builder: (context, state) {
                bool isLoading = state is AuthLoading;

                return Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: 20.w,
                    vertical: 30.h,
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        'Welcome,',
                        style: TextStyle(
                          fontSize: 28.sp,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      SizedBox(height: 5.h),
                      Text(
                        'Find your dream Job!',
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
                                controller: usernameController,
                                decoration: InputDecoration(
                                  labelText: 'Username',
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(12.r),
                                  ),
                                  contentPadding: EdgeInsets.symmetric(
                                    horizontal: 12.w,
                                    vertical: 10.h,
                                  ),
                                ),
                              ),
                              SizedBox(height: 20.h),
                              TextField(
                                controller: passwordController,
                                obscureText: !_isPasswordVisible,
                                decoration: InputDecoration(
                                  labelText: 'Password',
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(12.r),
                                  ),
                                  contentPadding: EdgeInsets.symmetric(
                                    horizontal: 12.w,
                                    vertical: 10.h,
                                  ),
                                  suffixIcon: IconButton(
                                    icon: Icon(
                                      _isPasswordVisible
                                          ? Icons.visibility
                                          : Icons.visibility_off,
                                      color: AppColors.textSecondary,
                                    ),
                                    onPressed: () {
                                      setState(() {
                                        _isPasswordVisible =
                                            !_isPasswordVisible;
                                      });
                                    },
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          TextButton(
                            onPressed: () {
                              Navigator.pushNamed(
                                context,
                                AppRoutes.forgotPassword,
                              );
                            },
                            child: Text(
                              'Forgot Password?',
                              style: TextStyle(
                                fontSize: 14.sp,
                                color: AppColors.error,
                              ),
                            ),
                          ),
                        ],
                      ),
                      LoadingButton(
                        primaryColor: AppColors.secondary,
                        iconColor: Colors.white,
                        successColor: AppColors.secondary,
                        errorColor: AppColors.error,
                        successIcon: HugeIcons.strokeRoundedTextCheck,
                        failedIcon: HugeIcons.strokeRoundedAccess,
                        iconData: HugeIcons.strokeRoundedLogin01,
                        child: Text(
                          'Login',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 16.sp,
                          ),
                        ),
                        onPressed:
                            isLoading || !isFormValid
                                ? null
                                : () {
                                  context.read<AuthCubit>().login(
                                    usernameController.text,
                                    passwordController.text,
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
                          Navigator.pushNamed(context, AppRoutes.signup);
                        },
                        child: Text(
                          'Create an account',
                          style: TextStyle(
                            fontSize: 14.sp,
                            color: AppColors.primary,
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}
