import 'package:floating_snackbar/floating_snackbar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:job_portal_mobile/config/routes/routes.dart';
import 'package:job_portal_mobile/config/theme/app_colors.dart';
import 'package:job_portal_mobile/features/authentication/domain/entities/user_profile.dart';
import 'package:job_portal_mobile/features/authentication/presentation/bloc/auth_cubit.dart';
import 'package:job_portal_mobile/features/authentication/presentation/bloc/auth_state.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  AppColors.backgroundLight.withOpacity(0.9),
                  AppColors.cardBackground,
                ],
              ),
            ),
            child: Stack(
              children: [
                Positioned(
                  top: -100.h,
                  left: -100.w,
                  child: Container(
                    width: 300.w,
                    height: 300.h,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppColors.accent.withOpacity(0.2),
                    ),
                  ),
                ),
                Positioned(
                  bottom: -50.h,
                  right: -50.w,
                  child: Container(
                    width: 200.w,
                    height: 200.h,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppColors.secondary.withOpacity(0.2),
                    ),
                  ),
                ),
                Positioned(
                  top: 200.h,
                  left: 50.w,
                  child: Container(
                    width: 150.w,
                    height: 150.h,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.pinkAccent.withOpacity(0.2),
                    ),
                  ),
                ),
              ],
            ),
          ),
          SafeArea(
            child: BlocConsumer<AuthCubit, AuthState>(
              listener: (context, state) {
                if (state is AuthUnauthenticated) {
                  floatingSnackBar(
                    message: 'Vous avez été déconnecté.',
                    context: context,
                    textStyle: const TextStyle(color: Colors.white),
                    backgroundColor: AppColors.error,
                    duration: const Duration(seconds: 3),
                  );
                  Navigator.pushReplacementNamed(context, AppRoutes.login);
                } else if (state is AuthError) {
                  floatingSnackBar(
                    message: state.message,
                    context: context,
                    textStyle: const TextStyle(color: Colors.white),
                    backgroundColor: AppColors.error,
                    duration: const Duration(seconds: 3),
                  );
                }
              },
              builder: (context, state) => _buildContent(state, context),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildContent(AuthState state, BuildContext context) {
    final user =
        (state is AuthAuthenticated && state.userProfile != null)
            ? state.userProfile!
            : null;
    if (user == null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              'Profil non disponible.',
              style: TextStyle(color: AppColors.textSecondary, fontSize: 16.sp),
            ),
            SizedBox(height: 16.h),
            ElevatedButton(
              onPressed:
                  () =>
                      Navigator.pushReplacementNamed(context, AppRoutes.login),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12.r),
                ),
              ),
              child: Text(
                'Se connecter',
                style: TextStyle(color: Colors.white, fontSize: 16.sp),
              ),
            ),
          ],
        ),
      );
    }
    return SingleChildScrollView(
      padding: EdgeInsets.all(16.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              IconButton(
                icon: const Icon(HugeIcons.strokeRoundedArrowLeftDouble),
                onPressed: () => Navigator.pop(context),
                color: AppColors.textPrimary,
              ),
              Text(
                'PROFILE SETTING',
                style: TextStyle(
                  fontSize: 18.sp,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
              IconButton(
                icon: const Icon(HugeIcons.strokeRoundedEdit01),
                onPressed: () {
                  Navigator.pushNamed(context, AppRoutes.editProfile).then((
                    result,
                  ) {
                    if (result is UserProfileEntity) {
                      floatingSnackBar(
                        message: "Profil mis à jour avec succès !",
                        context: context,
                        textStyle: const TextStyle(color: Colors.white),
                        backgroundColor: AppColors.secondary,
                        duration: const Duration(seconds: 3),
                      );
                    }
                  });
                },
                color: AppColors.primary,
              ),
            ],
          ),
          SizedBox(height: 20.h),
          Center(
            child: CircleAvatar(
              radius: 50.r,
              backgroundImage:
                  user.profilePicture != null
                      ? NetworkImage(user.profilePicture!)
                      : const AssetImage('assets/images/job_portal.png')
                          as ImageProvider,
            ),
          ),
          SizedBox(height: 20.h),
          Center(
            child: Column(
              children: [
                Text(
                  user.firstName != null && user.lastName != null
                      ? '${user.firstName} ${user.lastName}'
                      : user.username,
                  style: TextStyle(
                    fontSize: 22.sp,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
                if (user.email != null)
                  Padding(
                    padding: EdgeInsets.only(top: 4.h),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          HugeIcons.strokeRoundedMail01,
                          size: 16.sp,
                          color: AppColors.textSecondary,
                        ),
                        SizedBox(width: 4.w),
                        Text(
                          user.email!,
                          style: TextStyle(
                            fontSize: 16.sp,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                if (user.phoneNumber != null)
                  Padding(
                    padding: EdgeInsets.only(top: 4.h),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          HugeIcons.strokeRoundedCall,
                          size: 16.sp,
                          color: AppColors.textSecondary,
                        ),
                        SizedBox(width: 4.w),
                        Text(
                          user.phoneNumber!,
                          style: TextStyle(
                            fontSize: 16.sp,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
          SizedBox(height: 30.h),
          Card(
            elevation: 4,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16.r),
            ),
            color: AppColors.cardBackground,
            child: Padding(
              padding: EdgeInsets.all(16.w),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'General',
                    style: TextStyle(
                      fontSize: 18.sp,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  ListTile(
                    leading: const Icon(
                      HugeIcons.strokeRoundedProfile02,
                      color: AppColors.primary,
                    ),
                    title: const Text(
                      'Edit Profile',
                      style: TextStyle(color: AppColors.primary),
                    ),
                    onTap:
                        () => Navigator.pushNamed(
                          context,
                          AppRoutes.editProfile,
                        ).then((result) {
                          if (result is UserProfileEntity) {
                            floatingSnackBar(
                              message: "Profil mis à jour avec succès !",
                              context: context,
                              textStyle: const TextStyle(color: Colors.white),
                              backgroundColor: AppColors.secondary,
                              duration: const Duration(seconds: 3),
                            );
                          }
                        }),
                  ),
                  ListTile(
                    leading: const Icon(
                      HugeIcons.strokeRoundedLock,
                      color: AppColors.primary,
                    ),
                    title: const Text(
                      'Change Password',
                      style: TextStyle(color: AppColors.primary),
                    ),
                    onTap:
                        () => Navigator.pushNamed(
                          context,
                          AppRoutes.changePassword,
                        ),
                  ),
                  ListTile(
                    leading: const Icon(
                      HugeIcons.strokeRoundedShield02,
                      color: AppColors.primary,
                    ),
                    title: const Text(
                      'Terms of Use',
                      style: TextStyle(color: AppColors.primary),
                    ),
                    onTap: () {},
                  ),
                  const Divider(),
                  Text(
                    'Account Info',
                    style: TextStyle(
                      fontSize: 18.sp,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  ListTile(
                    leading: const Icon(
                      HugeIcons.strokeRoundedWork,
                      color: AppColors.primary,
                    ),
                    title: const Text(
                      'Account Type',
                      style: TextStyle(color: AppColors.primary),
                    ),
                    subtitle: Text(
                      user.isRecruiter ? 'Recruiter' : 'Job Seeker',
                      style: TextStyle(color: AppColors.primary),
                    ),
                  ),
                  if (user.roles != null)
                    ListTile(
                      leading: const Icon(
                        HugeIcons.strokeRoundedMicrosoftAdmin,
                        color: AppColors.primary,
                      ),
                      title: const Text(
                        'Roles',
                        style: TextStyle(color: AppColors.primary),
                      ),
                      subtitle: Text(user.roles!),
                    ),
                  if (user.isBanned != null)
                    ListTile(
                      leading: Icon(
                        HugeIcons.strokeRoundedUserBlock01,
                        color:
                            user.isBanned!
                                ? AppColors.error
                                : AppColors.primary,
                      ),
                      title: const Text(
                        'Account Status',
                        style: TextStyle(color: AppColors.primary),
                      ),
                      subtitle: Text(
                        user.isBanned! ? 'Banned' : 'Active',
                        style: TextStyle(
                          color:
                              user.isBanned!
                                  ? AppColors.error
                                  : AppColors.primary,
                        ),
                      ),
                    ),
                  const Divider(),
                  Text(
                    'Preferences',
                    style: TextStyle(
                      fontSize: 18.sp,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  ListTile(
                    leading: const Icon(
                      HugeIcons.strokeRoundedNotification01,
                      color: AppColors.primary,
                    ),
                    title: const Text(
                      'Notification',
                      style: TextStyle(color: AppColors.primary),
                    ),
                    onTap: () {},
                  ),
                  ListTile(
                    leading: const Icon(
                      HugeIcons.strokeRoundedHelpCircle,
                      color: AppColors.primary,
                    ),
                    title: const Text(
                      'FAQ',
                      style: TextStyle(color: AppColors.primary),
                    ),
                    onTap: () {},
                  ),
                  ListTile(
                    leading: const Icon(
                      HugeIcons.strokeRoundedLogout01,
                      color: AppColors.error,
                    ),
                    title: const Text(
                      'Log Out',
                      style: TextStyle(color: AppColors.error),
                    ),
                    onTap: () {
                      floatingSnackBar(
                        message: "Déconnexion en cours...",
                        context: context,
                        textStyle: const TextStyle(color: Colors.white),
                        backgroundColor: AppColors.primary,
                        duration: const Duration(seconds: 3),
                      );
                      context.read<AuthCubit>().logout();
                    },
                  ),
                  ListTile(
                    leading: const Icon(
                      HugeIcons.strokeRoundedDelete01,
                      color: AppColors.error,
                    ),
                    title: const Text(
                      'Delete Account',
                      style: TextStyle(color: AppColors.error),
                    ),
                    onTap:
                        () => _showDeleteConfirmationDialog(
                          context,
                          user.username,
                        ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showDeleteConfirmationDialog(BuildContext context, String username) {
    showDialog(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: const Text('Delete Account'),
          content: const Text(
            'Are you sure you want to delete your account? This action cannot be undone.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () {
                floatingSnackBar(
                  message: "Suppression du compte en cours...",
                  context: context,
                  textStyle: const TextStyle(color: Colors.white),
                  backgroundColor: AppColors.primary,
                  duration: const Duration(seconds: 3),
                );
                context.read<AuthCubit>().deleteAccount(username);
                Navigator.pop(dialogContext);
              },
              child: const Text(
                'Delete',
                style: TextStyle(color: AppColors.error),
              ),
            ),
          ],
        );
      },
    );
  }
}
