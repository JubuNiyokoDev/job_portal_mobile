import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:job_portal_mobile/config/routes/routes.dart';
import 'package:job_portal_mobile/config/theme/app_colors.dart';
import 'package:job_portal_mobile/features/authentication/presentation/bloc/auth_cubit.dart';
import 'package:job_portal_mobile/features/authentication/presentation/bloc/auth_state.dart';
import 'package:job_portal_mobile/features/jobs/data/models/application.dart';
import 'package:job_portal_mobile/features/jobs/data/models/job.dart';
import 'package:job_portal_mobile/features/jobs/presentation/bloc/jobs_cubit.dart';
import 'package:job_portal_mobile/features/jobs/presentation/bloc/jobs_state.dart';
import 'package:loading_icon_button/loading_icon_button.dart';
import 'package:floating_snackbar/floating_snackbar.dart';
import 'package:job_portal_mobile/features/jobs/presentation/widgets/application_bottom_sheet.dart';
import 'package:job_portal_mobile/features/jobs/presentation/widgets/job_application_bottom_sheet.dart';

class JobDetailPage extends StatefulWidget {
  final Job job;

  const JobDetailPage({super.key, required this.job});

  @override
  State<JobDetailPage> createState() => _JobDetailPageState();
}

class _JobDetailPageState extends State<JobDetailPage>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;
  late Job _currentJob;
  final LoadingButtonController _applyButtonController =
      LoadingButtonController();
  final LoadingButtonController _editButtonController =
      LoadingButtonController();

  @override
  void initState() {
    super.initState();
    print('JobDetailPage: Initializing for job ${widget.job.title}');
    _currentJob = widget.job;
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );
    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.2),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );
    _animationController.forward();
    context.read<JobsCubit>().fetchApplications(jobId: _currentJob.id);
  }

  Future<void> _applyForJob() async {
    print('JobDetailPage: Attempting to apply for job ${_currentJob.id}');
    if (_currentJob.hasApplied ?? false) {
      _applyButtonController.reset();
      floatingSnackBar(
        message: 'Vous avez déjà postulé à cet emploi',
        context: context,
        textStyle: const TextStyle(color: Colors.white),
        backgroundColor: AppColors.accent,
        duration: const Duration(seconds: 3),
      );
      return;
    }
    if (_currentJob.isExpired) {
      _applyButtonController.reset();
      floatingSnackBar(
        message: 'Cet emploi a expiré',
        context: context,
        textStyle: const TextStyle(color: Colors.white),
        backgroundColor: AppColors.error,
        duration: const Duration(seconds: 3),
      );
      return;
    }

    final authState = context.read<AuthCubit>().state;
    String applicantName = 'Unknown';
    String? applicantId;
    if (authState is AuthAuthenticated && authState.userProfile != null) {
      applicantName = authState.userProfile!.firstName ?? 'Unknown';
      applicantId = authState.userProfile!.id.toString();
    } else {
      print('JobDetailPage: No authenticated user found');
      _applyButtonController.reset();
      floatingSnackBar(
        message: 'Veuillez vous connecter pour postuler',
        context: context,
        textStyle: const TextStyle(color: Colors.white),
        backgroundColor: AppColors.error,
        duration: const Duration(seconds: 3),
      );
      return;
    }

    _applyButtonController.start();
    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder:
          (context) => JobApplicationBottomSheet(
            job: _currentJob,
            applicantName: applicantName,
            applicantId: applicantId!,
            onApply: (applicationData) async {
              print('JobDetailPage: Applying with data: $applicationData');
              await context.read<JobsCubit>().applyForJob(
                _currentJob.id,
                applicationData,
              );
            },
          ),
    );
  }

  void _editJob() {
    print('JobDetailPage: Navigating to edit job ${_currentJob.id}');
    _editButtonController.start();
    Navigator.pushNamed(
      context,
      AppRoutes.editJob,
      arguments: _currentJob,
    ).then((_) {
      if (mounted) {
        _editButtonController.reset();
      }
    });
  }

  Future<void> _showApplicationActionBottomSheet(
    JobApplication application,
  ) async {
    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder:
          (context) => ApplicationActionBottomSheet(
            application: application,
            onAccept: () => _acceptApplication(application.id),
            onReject: () => _rejectApplication(application.id),
          ),
    );
  }

  void _acceptApplication(String applicationId) {
    print('JobDetailPage: Accepting application $applicationId');
    context.read<JobsCubit>().updateApplicationStatus(applicationId, 1);
  }

  void _rejectApplication(String applicationId) {
    print('JobDetailPage: Rejecting application $applicationId');
    context.read<JobsCubit>().updateApplicationStatus(applicationId, 2);
  }

  @override
  void dispose() {
    print('JobDetailPage: Disposing');
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final authState = context.read<AuthCubit>().state;
    bool isRecruiter = false;
    bool isAdmin = false;
    String? currentUserId;

    if (authState is AuthAuthenticated && authState.userProfile != null) {
      isRecruiter = authState.userProfile!.isRecruiter;
      isAdmin = authState.userProfile!.isAdmin;
      currentUserId = authState.userProfile!.id.toString();
    } else {
      print('JobDetailPage: User not authenticated');
    }

    bool showApplyButton = !isRecruiter && !isAdmin;
    bool showEditButton =
        (isRecruiter || isAdmin) &&
        currentUserId != null &&
        _currentJob.publisherId == currentUserId;

    print(
      'JobDetailPage: showApplyButton=$showApplyButton, showEditButton=$showEditButton, '
      'isRecruiter=$isRecruiter, isAdmin=$isAdmin, currentUserId=$currentUserId, '
      'job.publisherId=${_currentJob.publisherId}',
    );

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
            print('JobDetailPage: Back button pressed');
            Navigator.pop(context);
          },
        ),
        actions: [
          IconButton(
            icon: Icon(
              HugeIcons.strokeRoundedBookmark01,
              color: AppColors.textPrimary,
            ),
            onPressed: () {
              print('JobDetailPage: Bookmark pressed');
              // TODO: Implement bookmark functionality
            },
          ),
        ],
      ),
      body: BlocListener<JobsCubit, JobsState>(
        listener: (context, state) {
          print('JobDetailPage: JobsCubit state: $state');
          if (state is JobsLoaded) {
            _applyButtonController.success();
            Future.delayed(const Duration(seconds: 1), () {
              if (mounted) {
                _applyButtonController.reset();
                setState(() {
                  _currentJob = Job(
                    id: _currentJob.id,
                    title: _currentJob.title,
                    description: _currentJob.description,
                    company: _currentJob.company,
                    location: _currentJob.location,
                    minSalary: _currentJob.minSalary,
                    maxSalary: _currentJob.maxSalary,
                    statusId: _currentJob.statusId,
                    createdAt: _currentJob.createdAt,
                    expiresAt: _currentJob.expiresAt,
                    publisherName: _currentJob.publisherName,
                    publisherId: _currentJob.publisherId,
                    isExpired: _currentJob.isExpired,
                    hasApplied: true,
                    totalApplications: _currentJob.totalApplications,
                  );
                });
                floatingSnackBar(
                  message: 'Candidature soumise avec succès',
                  context: context,
                  textStyle: const TextStyle(color: Colors.white),
                  backgroundColor: AppColors.secondary,
                  duration: const Duration(seconds: 3),
                );
                context.read<JobsCubit>().fetchJob(_currentJob.id);
              }
            });
          } else if (state is JobsLoaded) {
            if (mounted) {
              setState(() {
                _currentJob = state.jobs.firstWhere(
                  (j) => j.id == _currentJob.id,
                  orElse: () => _currentJob,
                );
              });
            }
          } else if (state is ApplicationLoaded) {
            floatingSnackBar(
              message: 'Statut de la candidature mis à jour',
              context: context,
              textStyle: const TextStyle(color: Colors.white),
              backgroundColor: AppColors.secondary,
              duration: const Duration(seconds: 3),
            );
            context.read<JobsCubit>().fetchApplications(jobId: _currentJob.id);
          } else if (state is JobsError) {
            _applyButtonController.error();
            Future.delayed(const Duration(seconds: 1), () {
              if (mounted) {
                _applyButtonController.reset();
                floatingSnackBar(
                  message: 'Erreur: ${state.message}',
                  context: context,
                  textStyle: const TextStyle(color: Colors.white),
                  backgroundColor: AppColors.error,
                  duration: const Duration(seconds: 5),
                );
              }
            });
          }
        },
        child: BlocBuilder<JobsCubit, JobsState>(
          builder: (context, state) {
            List<JobApplication>? applications = [];
            if (state is ApplicationsLoaded) {
              applications = state.applications;
            }

            return SingleChildScrollView(
              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 20.h),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  FadeTransition(
                    opacity: _fadeAnimation,
                    child: Row(
                      children: [
                        Container(
                          width: 50.w,
                          height: 50.h,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: Colors.redAccent.withOpacity(0.3),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.redAccent.withOpacity(0.2),
                                blurRadius: 8.r,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: Icon(
                            HugeIcons.strokeRoundedBriefcase01,
                            size: 30.r,
                            color: Colors.redAccent,
                          ),
                        ),
                        SizedBox(width: 16.w),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                _currentJob.title,
                                style: TextStyle(
                                  fontSize: 20.sp,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                              SizedBox(height: 4.h),
                              Text(
                                _currentJob.company,
                                style: TextStyle(
                                  fontSize: 16.sp,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                              SizedBox(height: 4.h),
                              Text(
                                _currentJob.location,
                                style: TextStyle(
                                  fontSize: 14.sp,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: 24.h),
                  SlideTransition(
                    position: _slideAnimation,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Published by: ${_currentJob.publisherName}',
                          style: TextStyle(
                            fontSize: 14.sp,
                            color: AppColors.textSecondary,
                          ),
                        ),
                        SizedBox(height: 8.h),
                        Text(
                          'Total Applications: ${_currentJob.totalApplications ?? 0}',
                          style: TextStyle(
                            fontSize: 14.sp,
                            color: AppColors.textSecondary,
                          ),
                        ),
                        SizedBox(height: 8.h),
                        Text(
                          'Status: ${_currentJob.isExpired ? 'Expired' : 'Active'}',
                          style: TextStyle(
                            fontSize: 14.sp,
                            color:
                                _currentJob.isExpired
                                    ? AppColors.error
                                    : AppColors.secondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: 24.h),
                  FadeTransition(
                    opacity: _fadeAnimation,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Details',
                                style: TextStyle(
                                  fontSize: 18.sp,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                              SizedBox(height: 16.h),
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceEvenly,
                                children: [
                                  _buildSkillCircle('UX Design', 0.9),
                                  _buildSkillCircle('Research', 0.8),
                                  _buildSkillCircle('UI Design', 0.7),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: 24.h),
                  FadeTransition(
                    opacity: _fadeAnimation,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Requirements',
                          style: TextStyle(
                            fontSize: 18.sp,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        SizedBox(height: 16.h),
                        SlideTransition(
                          position: _slideAnimation,
                          child: Text(
                            'What will you need:\n'
                            '• At least 4 years of experience in product design\n'
                            '• Master craftsman in the interaction design discipline within the human-centered design methodologies, usability heuristics, visual hierarchy\n'
                            '• Expert on how computers and humans interact, and master the basics such as color, space, typography, hierarchy, and paddings and grids',
                            style: TextStyle(
                              fontSize: 14.sp,
                              color: AppColors.textSecondary,
                              height: 1.5,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: 24.h),
                  FadeTransition(
                    opacity: _fadeAnimation,
                    child: Text(
                      'What You Will Do',
                      style: TextStyle(
                        fontSize: 18.sp,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ),
                  SizedBox(height: 16.h),
                  SlideTransition(
                    position: _slideAnimation,
                    child: Text(
                      _currentJob.description,
                      style: TextStyle(
                        fontSize: 14.sp,
                        color: AppColors.textSecondary,
                        height: 1.5,
                      ),
                    ),
                  ),
                  SizedBox(height: 32.h),
                  if (_currentJob.totalApplications != null &&
                      _currentJob.totalApplications! > 0 &&
                      (isRecruiter || isAdmin))
                    FadeTransition(
                      opacity: _fadeAnimation,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Candidates',
                            style: TextStyle(
                              fontSize: 18.sp,
                              fontWeight: FontWeight.w600,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          SizedBox(height: 16.h),
                          ListView.builder(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            itemCount: applications.length,
                            itemBuilder: (context, index) {
                              final application = applications![index];
                              return ListTile(
                                leading: CircleAvatar(
                                  child: Text(
                                    application.applicantName[0],
                                    style: const TextStyle(color: Colors.white),
                                  ),
                                ),
                                title: Text(application.applicantName),
                                subtitle: Text(
                                  'Applied: ${application.appliedAt.toLocal().toString().split(' ')[0]}',
                                ),
                                onTap:
                                    () => _showApplicationActionBottomSheet(
                                      application,
                                    ),
                              );
                            },
                          ),
                        ],
                      ),
                    ),
                  if (showApplyButton)
                    FadeTransition(
                      opacity: _fadeAnimation,
                      child: SizedBox(
                        width: double.infinity,
                        child: LoadingButton(
                          primaryColor: AppColors.primary,
                          iconColor: Colors.white,
                          successColor: AppColors.secondary,
                          errorColor: AppColors.error,
                          successIcon: HugeIcons.strokeRoundedCheckmarkCircle01,
                          failedIcon: HugeIcons.strokeRoundedXml01,
                          iconData: HugeIcons.strokeRoundedBriefcase01,
                          child: Text(
                            (_currentJob.hasApplied ?? false)
                                ? 'Already Applied'
                                : 'Apply Now',
                            style: TextStyle(
                              fontSize: 16.sp,
                              fontWeight: FontWeight.w600,
                              color: AppColors.secondary,
                            ),
                          ),
                          onPressed:
                              _currentJob.isExpired ||
                                      (_currentJob.hasApplied ?? false)
                                  ? null
                                  : _applyForJob,
                          controller: _applyButtonController,
                          borderRadius: 30.r,
                          loaderSize: 24.w,
                          duration: const Duration(seconds: 1),
                        ),
                      ),
                    ),
                  if (showEditButton)
                    FadeTransition(
                      opacity: _fadeAnimation,
                      child: SizedBox(
                        width: double.infinity,
                        child: LoadingButton(
                          primaryColor: AppColors.secondary,
                          iconColor: Colors.white,
                          successColor: AppColors.secondary,
                          errorColor: AppColors.error,
                          successIcon: HugeIcons.strokeRoundedCheckmarkCircle01,
                          failedIcon: HugeIcons.strokeRoundedXml01,
                          iconData: HugeIcons.strokeRoundedEdit01,
                          child: Text(
                            'Edit Job',
                            style: TextStyle(
                              fontSize: 16.sp,
                              fontWeight: FontWeight.w600,
                              color: Colors.white,
                            ),
                          ),
                          onPressed: _editJob,
                          controller: _editButtonController,
                          borderRadius: 30.r,
                          loaderSize: 24.w,
                          duration: const Duration(seconds: 1),
                        ),
                      ),
                    ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildSkillCircle(String skill, double value) {
    return Column(
      children: [
        SizedBox(
          width: 50.w,
          height: 50.h,
          child: CircularProgressIndicator(
            value: value,
            strokeWidth: 6.0,
            backgroundColor: AppColors.backgroundLight,
            valueColor: AlwaysStoppedAnimation<Color>(
              value >= 0.9 ? AppColors.secondary : AppColors.primary,
            ),
          ),
        ),
        SizedBox(height: 8.h),
        Text(
          skill,
          style: TextStyle(fontSize: 12.sp, color: AppColors.textSecondary),
        ),
        Text(
          '${(value * 100).toInt()}%',
          style: TextStyle(
            fontSize: 12.sp,
            color: value >= 0.9 ? AppColors.secondary : AppColors.textPrimary,
          ),
        ),
      ],
    );
  }
}
