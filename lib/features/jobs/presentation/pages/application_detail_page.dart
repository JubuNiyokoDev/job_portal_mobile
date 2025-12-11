import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:job_portal_mobile/config/theme/app_colors.dart';
import 'package:job_portal_mobile/features/jobs/presentation/bloc/jobs_cubit.dart';
import 'package:job_portal_mobile/features/jobs/presentation/bloc/jobs_state.dart';
import 'package:floating_snackbar/floating_snackbar.dart';
import 'package:job_portal_mobile/features/jobs/data/models/application.dart'; // Assume this exists

class ApplicationDetailPage extends StatefulWidget {
  final String applicationId;

  const ApplicationDetailPage({super.key, required this.applicationId});

  @override
  State<ApplicationDetailPage> createState() => _ApplicationDetailPageState();
}

class _ApplicationDetailPageState extends State<ApplicationDetailPage> {
  @override
  void initState() {
    super.initState();
    print(
      'ApplicationDetailPage: Fetching application ${widget.applicationId}',
    );
    context.read<JobsCubit>().fetchApplication(widget.applicationId);
  }

  void _acceptApplication() {
    print(
      'ApplicationDetailPage: Accepting application ${widget.applicationId}',
    );
    context.read<JobsCubit>().updateApplicationStatus(
      widget.applicationId,
      1,
    ); // Assuming '1' is accepted
  }

  void _rejectApplication() {
    print(
      'ApplicationDetailPage: Rejecting application ${widget.applicationId}',
    );
    context.read<JobsCubit>().updateApplicationStatus(
      widget.applicationId,
      2,
    ); // Assuming '2' is rejected
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundLight,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Icon(
            HugeIcons.strokeRoundedArrowLeft01,
            color: AppColors.textPrimary,
          ),
          onPressed: () {
            print('ApplicationDetailPage: Back button pressed');
            Navigator.pop(context);
          },
        ),
        title: Text(
          'Application Details',
          style: TextStyle(color: AppColors.textPrimary),
        ),
      ),
      body: BlocListener<JobsCubit, JobsState>(
        listener: (context, state) {
          print('ApplicationDetailPage: JobsCubit state: $state');
          if (state is ApplicationLoaded) {
            floatingSnackBar(
              message: 'Application status updated',
              context: context,
              textStyle: const TextStyle(color: Colors.white),
              backgroundColor: AppColors.secondary,
              duration: const Duration(seconds: 3),
            );
          } else if (state is JobsError) {
            floatingSnackBar(
              message: 'Error: ${state.message}',
              context: context,
              textStyle: const TextStyle(color: Colors.white),
              backgroundColor: AppColors.error,
              duration: const Duration(seconds: 5),
            );
          }
        },
        child: BlocBuilder<JobsCubit, JobsState>(
          builder: (context, state) {
            if (state is ApplicationLoaded) {
              final application = state.application;
              return SingleChildScrollView(
                padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 20.h),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    CircleAvatar(
                      radius: 40.r,
                      child: Text(
                        application.applicantName[0],
                        style: TextStyle(fontSize: 24.sp, color: Colors.white),
                      ),
                    ),
                    SizedBox(height: 16.h),
                    Text(
                      'Name: ${application.applicantName}',
                      style: TextStyle(
                        fontSize: 18.sp,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    SizedBox(height: 8.h),
                    Text(
                      'Applicant ID: ${application.id}',
                      style: TextStyle(
                        fontSize: 14.sp,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    SizedBox(height: 8.h),
                    Text(
                      'Applied: ${application.appliedAt.toLocal().toString().split(' ')[0]}',
                      style: TextStyle(
                        fontSize: 14.sp,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    SizedBox(height: 16.h),
                    Text(
                      'Status: ${application.statusId == '1'
                          ? 'Accepted'
                          : application.statusId == '2'
                          ? 'Rejected'
                          : 'Pending'}',
                      style: TextStyle(
                        fontSize: 14.sp,
                        color:
                            application.statusId == '1'
                                ? AppColors.secondary
                                : application.statusId == '2'
                                ? AppColors.error
                                : AppColors.textSecondary,
                      ),
                    ),
                    SizedBox(height: 32.h),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        ElevatedButton(
                          onPressed:
                              application.statusId == '1' ||
                                      application.statusId == '2'
                                  ? null
                                  : _acceptApplication,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.secondary,
                            padding: EdgeInsets.symmetric(vertical: 12.h),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(30.r),
                            ),
                          ),
                          child: Text(
                            'Accept',
                            style: TextStyle(
                              fontSize: 16.sp,
                              color: Colors.white,
                            ),
                          ),
                        ),
                        ElevatedButton(
                          onPressed:
                              application.statusId == '1' ||
                                      application.statusId == '2'
                                  ? null
                                  : _rejectApplication,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.error,
                            padding: EdgeInsets.symmetric(vertical: 12.h),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(30.r),
                            ),
                          ),
                          child: Text(
                            'Reject',
                            style: TextStyle(
                              fontSize: 16.sp,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              );
            }
            return Center(
              child: CircularProgressIndicator(color: AppColors.primary),
            );
          },
        ),
      ),
    );
  }
}
