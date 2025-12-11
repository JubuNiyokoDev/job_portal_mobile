import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:job_portal_mobile/config/theme/app_colors.dart';
import 'package:job_portal_mobile/features/authentication/domain/entities/user_profile.dart';

class ProfileInfoWidget extends StatelessWidget {
  final UserProfileEntity user;

  const ProfileInfoWidget({super.key, required this.user});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 30.h),
      child: Card(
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
              Center(
                child: CircleAvatar(
                  radius: 50.r,
                  backgroundColor: AppColors.primary,
                  child: Text(
                    user.username[0].toUpperCase(),
                    style: TextStyle(fontSize: 40.sp, color: Colors.white),
                  ),
                ),
              ),
              SizedBox(height: 20.h),
              Text(
                'Profile Information',
                style: TextStyle(
                  fontSize: 22.sp,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
              SizedBox(height: 10.h),
              _buildInfoRow('Username', user.username),
              _buildInfoRow('Email', user.email ?? 'Not provided'),
              _buildInfoRow(
                'Role',
                user.isRecruiter ? 'Recruiter' : 'Candidate',
              ),
              if (user.roles != null) _buildInfoRow('Roles', user.roles!),
              if (user.isBanned != null)
                _buildInfoRow('Status', user.isBanned! ? 'Banned' : 'Active'),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 8.h),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(fontSize: 16.sp, color: AppColors.textSecondary),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: 16.sp,
              color: AppColors.textPrimary,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}
