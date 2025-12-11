import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:job_portal_mobile/config/routes/routes.dart';
import 'package:job_portal_mobile/config/theme/app_colors.dart';
import 'package:job_portal_mobile/features/authentication/presentation/bloc/auth_cubit.dart';
import 'package:job_portal_mobile/features/authentication/presentation/bloc/auth_state.dart';
import 'package:job_portal_mobile/features/jobs/data/models/job.dart';
import 'package:job_portal_mobile/features/jobs/presentation/bloc/jobs_cubit.dart';
import 'package:job_portal_mobile/features/jobs/presentation/bloc/jobs_state.dart';
import 'package:floating_snackbar/floating_snackbar.dart';
import 'dart:async';

class JobsPage extends StatefulWidget {
  const JobsPage({super.key});

  @override
  State<JobsPage> createState() => _JobsPageState();
}

class _JobsPageState extends State<JobsPage>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;
  bool _isFetchingJobs = false;
  final TextEditingController _searchController = TextEditingController();
  Timer? _debounce;

  @override
  void initState() {
    super.initState();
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

    final authState = context.read<AuthCubit>().state;
    if (authState is AuthAuthenticated && !_isFetchingJobs) {
      _isFetchingJobs = true;
      final userProfile = authState.userProfile;
      final isRecruiterOrAdmin =
          userProfile?.isRecruiter == true || userProfile?.isAdmin == true;
      if (isRecruiterOrAdmin) {
        context.read<JobsCubit>().fetchMyPublishedJobs();
      } else {
        context.read<JobsCubit>().fetchAvailableJobs(
          query: '',
          location: '',
          minSalary: null,
          maxSalary: null,
          dateFilter: null,
          page: 0,
          size: 10,
        );
      }
    }

    _searchController.addListener(_onSearch);
  }

  void _onSearch() {
    if (_debounce?.isActive ?? false) _debounce!.cancel();
    _debounce = Timer(const Duration(milliseconds: 500), () {
      if (!_isFetchingJobs) {
        _isFetchingJobs = true;
        final query =
            _searchController.text.isEmpty ? '' : _searchController.text;
        final authState = context.read<AuthCubit>().state;
        if (authState is AuthAuthenticated) {
          final isRecruiterOrAdmin =
              authState.userProfile?.isRecruiter == true ||
              authState.userProfile?.isAdmin == true;
          if (isRecruiterOrAdmin) {
            // TODO: Implement search for published jobs if backend supports it
            context.read<JobsCubit>().fetchMyPublishedJobs();
          } else {
            context.read<JobsCubit>().fetchAvailableJobs(
              query: query,
              location: '',
              minSalary: null,
              maxSalary: null,
              dateFilter: null,
              page: 0,
              size: 10,
            );
          }
        }
      }
    });
  }

  @override
  void dispose() {
    _animationController.dispose();
    _searchController.dispose();
    _debounce?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AuthCubit, AuthState>(
      builder: (context, authState) {
        print('JobsPage auth state: $authState');
        if (authState is! AuthAuthenticated) {
          return const Center(child: CircularProgressIndicator());
        }
        final userProfile = authState.userProfile;
        final isRecruiterOrAdmin =
            userProfile?.isRecruiter == true || userProfile?.isAdmin == true;

        return BlocBuilder<JobsCubit, JobsState>(
          builder: (context, state) {
            print('JobsPage jobs state: $state');
            List<Job> jobs = [];
            if (state is JobsLoaded) {
              jobs = state.jobs;
              _isFetchingJobs = false;
              print('Jobs loaded: ${jobs.length} jobs');
            }

            if (state is JobsError) {
              _isFetchingJobs = false;
              print('Jobs error: ${state.message}');
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text('Error: ${state.message}'),
                    SizedBox(height: 16.h),
                    ElevatedButton(
                      onPressed: () {
                        if (!_isFetchingJobs) {
                          _isFetchingJobs = true;
                          if (isRecruiterOrAdmin) {
                            context.read<JobsCubit>().fetchMyPublishedJobs();
                          } else {
                            context.read<JobsCubit>().fetchAvailableJobs(
                              query: '',
                              location: '',
                              minSalary: null,
                              maxSalary: null,
                              dateFilter: null,
                              page: 0,
                              size: 10,
                            );
                          }
                        }
                      },
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              );
            }

            return SingleChildScrollView(
              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 20.h),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      FadeTransition(
                        opacity: _fadeAnimation,
                        child: Text(
                          isRecruiterOrAdmin
                              ? 'My Published Jobs'
                              : 'Search Jobs',
                          style: TextStyle(
                            fontSize: 24.sp,
                            fontWeight: FontWeight.bold,
                            color: AppColors.primary,
                          ),
                        ),
                      ),
                      if (isRecruiterOrAdmin)
                        IconButton(
                          icon: Icon(
                            HugeIcons.strokeRoundedAdd01,
                            color: AppColors.primary,
                            size: 24.r,
                          ),
                          onPressed: () {
                            Navigator.pushNamed(context, AppRoutes.createJob);
                          },
                        ),
                    ],
                  ),
                  SizedBox(height: 16.h),
                  SlideTransition(
                    position: _slideAnimation,
                    child: TextField(
                      controller: _searchController,
                      decoration: InputDecoration(
                        hintText: 'Search jobs...',
                        hintStyle: TextStyle(color: AppColors.textSecondary),
                        prefixIcon: Icon(
                          HugeIcons.strokeRoundedSearch02,
                          color: AppColors.textSecondary,
                        ),
                        suffixIcon: IconButton(
                          icon: Icon(
                            HugeIcons.strokeRoundedFilter,
                            color: AppColors.textSecondary,
                          ),
                          onPressed: () {
                            // TODO: Implement filter dialog if needed
                          },
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(30.r),
                          borderSide: BorderSide.none,
                        ),
                        filled: true,
                        fillColor: AppColors.cardBackground.withOpacity(0.9),
                      ),
                    ),
                  ),
                  SizedBox(height: 24.h),
                  Text(
                    'Available Jobs',
                    style: TextStyle(
                      fontSize: 18.sp,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  SizedBox(height: 16.h),
                  jobs.isNotEmpty
                      ? Column(
                        children: List.generate(
                          jobs.length,
                          (index) => Padding(
                            padding: EdgeInsets.only(bottom: 16.h),
                            child: _buildJobCard(
                              context,
                              job: jobs[index],
                              color:
                                  [
                                    Colors.blueAccent,
                                    Colors.greenAccent,
                                    Colors.purpleAccent,
                                    Colors.orangeAccent,
                                  ][index % 4],
                            ),
                          ),
                        ),
                      )
                      : state is JobsLoading
                      ? const Center(child: CircularProgressIndicator())
                      : const Center(child: Text('No jobs available')),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildJobCard(
    BuildContext context, {
    required Job job,
    required Color color,
  }) {
    final timeAgo = DateTime.now().difference(job.createdAt);
    final timeAgoText =
        timeAgo.inDays > 0
            ? '${timeAgo.inDays} days ago'
            : timeAgo.inHours > 0
            ? '${timeAgo.inHours} hours ago'
            : '${timeAgo.inMinutes} minutes ago';

    String salaryDisplay;
    if (job.minSalary != null && job.maxSalary != null) {
      salaryDisplay =
          '\$${job.minSalary!.toStringAsFixed(0)} - \$${job.maxSalary!.toStringAsFixed(0)}';
    } else if (job.minSalary != null) {
      salaryDisplay = '\$${job.minSalary!.toStringAsFixed(0)}';
    } else if (job.maxSalary != null) {
      salaryDisplay = 'Up to \$${job.maxSalary!.toStringAsFixed(0)}';
    } else {
      salaryDisplay = 'N/A';
    }

    return GestureDetector(
      onTap: () {
        Navigator.pushNamed(context, AppRoutes.jobDetails, arguments: job);
      },
      child: Container(
        padding: EdgeInsets.all(16.r),
        decoration: BoxDecoration(
          color: AppColors.cardBackground.withOpacity(0.9),
          borderRadius: BorderRadius.circular(16.r),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 12.r,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 40.w,
              height: 40.h,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: color.withOpacity(0.3),
              ),
              child: Icon(
                HugeIcons.strokeRoundedBriefcase01,
                size: 24.r,
                color: color,
              ),
            ),
            SizedBox(width: 16.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    job.title,
                    style: TextStyle(
                      fontSize: 16.sp,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  SizedBox(height: 4.h),
                  Text(
                    job.company,
                    style: TextStyle(
                      fontSize: 14.sp,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  SizedBox(height: 4.h),
                  Text(
                    job.location,
                    style: TextStyle(
                      fontSize: 12.sp,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  salaryDisplay,
                  style: TextStyle(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w600,
                    color: AppColors.primary,
                  ),
                ),
                SizedBox(height: 4.h),
                Text(
                  timeAgoText,
                  style: TextStyle(
                    fontSize: 12.sp,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
