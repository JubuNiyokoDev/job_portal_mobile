import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:job_portal_mobile/config/theme/app_colors.dart';
import 'package:job_portal_mobile/features/jobs/data/models/job.dart';

class JobCard extends StatelessWidget {
  final Job job;
  final VoidCallback onTap;
  final Widget? actionButton;

  const JobCard({
    super.key,
    required this.job,
    required this.onTap,
    this.actionButton,
  });

  @override
  Widget build(BuildContext context) {
    // Format the salary display based on minSalary and maxSalary
    String salaryDisplay;
    if (job.minSalary != null && job.maxSalary != null) {
      salaryDisplay =
          '\$${job.minSalary!.toStringAsFixed(0)} - \$${job.maxSalary!.toStringAsFixed(0)}';
    } else if (job.minSalary != null) {
      salaryDisplay = '\$${job.minSalary!.toStringAsFixed(0)}';
    } else if (job.maxSalary != null) {
      salaryDisplay = 'Up to \$${job.maxSalary!.toStringAsFixed(0)}';
    } else {
      salaryDisplay = 'Salary not specified';
    }

    return GestureDetector(
      onTap: onTap,
      child: Card(
        color: AppColors.cardBackground.withOpacity(0.9),
        elevation: 4,
        margin: EdgeInsets.symmetric(vertical: 8.h, horizontal: 16.w),
        child: Padding(
          padding: EdgeInsets.all(16.w),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      job.title,
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        color: AppColors.textPrimary,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 8.h),
                    Row(
                      children: [
                        Icon(
                          HugeIcons.strokeRoundedLocation01,
                          size: 16.w,
                          color: AppColors.textSecondary,
                        ),
                        SizedBox(width: 4.w),
                        Text(
                          job.location,
                          style: Theme.of(context).textTheme.bodyMedium
                              ?.copyWith(color: AppColors.textSecondary),
                        ),
                      ],
                    ),
                    SizedBox(height: 4.h),
                    Row(
                      children: [
                        Icon(
                          HugeIcons.strokeRoundedMoneyBag01,
                          size: 16.w,
                          color: AppColors.textSecondary,
                        ),
                        SizedBox(width: 4.w),
                        Text(
                          salaryDisplay,
                          style: Theme.of(context).textTheme.bodyMedium
                              ?.copyWith(color: AppColors.textSecondary),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              if (actionButton != null) actionButton!,
            ],
          ),
        ),
      ),
    );
  }
}
