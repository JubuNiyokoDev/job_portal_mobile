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

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;
  bool _isFetchingJobs = false;
  final TextEditingController _searchController = TextEditingController();
  Timer? _debounce;
  List<Job> _allJobs = [];
  List<String> _locations = [];
  String? _selectedFilterType;
  dynamic _selectedFilterValue;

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
    print('Auth state: $authState');
    if (authState is AuthAuthenticated && !_isFetchingJobs) {
      _isFetchingJobs = true;
      print('Fetching distinct locations');
      context.read<JobsCubit>().fetchDistinctLocations();
      print('Fetching jobs for user: ${authState.userProfile?.username}');
      context.read<JobsCubit>().fetchAvailableJobs(
        query: '',
        location: '',
        minSalary: null,
        maxSalary: null,
        dateFilter: null,
        page: 0,
        size: 10,
      );
    } else {
      print(
        'Not fetching jobs: authState=$authState, isFetchingJobs=$_isFetchingJobs',
      );
    }

    _searchController.addListener(_onSearch);
  }

  void _onSearch() {
    if (_debounce?.isActive ?? false) _debounce!.cancel();
    _debounce = Timer(const Duration(milliseconds: 500), _applySearchFilter);
  }

  void _applySearchFilter() {
    if (!_isFetchingJobs) {
      _isFetchingJobs = true;
      final query =
          _searchController.text.isEmpty ? '' : _searchController.text;
      print('Applying search with query: $query');
      context.read<JobsCubit>().fetchAvailableJobs(
        query: query,
        location:
            _selectedFilterType == 'location'
                ? _selectedFilterValue as String?
                : '',
        minSalary:
            _selectedFilterType == 'salary'
                ? (_selectedFilterValue as List<double?>)[0]?.toString()
                : null,
        maxSalary:
            _selectedFilterType == 'salary'
                ? (_selectedFilterValue as List<double?>)[1]?.toString()
                : null,
        dateFilter: _selectedFilterType == 'recent' ? 'week' : null,
        page: 0,
        size: 10,
      );
    }
  }

  void _applyFilter(String filterType, dynamic value) {
    setState(() {
      _selectedFilterType = filterType;
      _selectedFilterValue = value;
    });
    _applySearchFilter();
  }

  void _resetFilters() {
    setState(() {
      _searchController.clear();
      _selectedFilterType = null;
      _selectedFilterValue = null;
    });
    _applySearchFilter();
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
    return BlocListener<AuthCubit, AuthState>(
      listener: (context, state) {
        if (state is AuthUnauthenticated) {
          print('Unauthenticated, redirecting to login page');
          Navigator.pushReplacementNamed(context, AppRoutes.login);
        }
      },
      child: BlocConsumer<JobsCubit, JobsState>(
        listener: (context, state) {
          if (state is LocationsLoaded) {
            setState(() {
              _locations = state.locations;
            });
            print('Loaded ${_locations.length} locations: $_locations');
          } else if (state is JobsError) {
            _isFetchingJobs = false;
            print('Jobs error: ${state.message}');
            floatingSnackBar(
              message: 'Error: ${state.message}',
              context: context,
              textStyle: const TextStyle(color: Colors.white),
              backgroundColor: AppColors.error,
              duration: const Duration(seconds: 5),
            );
          } else if (state is JobsLoaded) {
            _isFetchingJobs = false;
            setState(() {
              _allJobs = state.jobs;
            });
            print(
              'Jobs loaded: ${_allJobs.length} jobs: ${_allJobs.map((j) => j.title).toList()}',
            );
          }
        },
        builder: (context, jobsState) {
          final authState = context.read<AuthCubit>().state;
          if (authState is! AuthAuthenticated) {
            print('Unauthenticated, redirecting to login page');
            WidgetsBinding.instance.addPostFrameCallback((_) {
              Navigator.pushReplacementNamed(context, AppRoutes.login);
            });
            return const Center(child: CircularProgressIndicator());
          }
          String userName = authState.userProfile?.firstName ?? 'User';
          bool isRecruiter = authState.userProfile?.isRecruiter ?? false;
          bool isAdmin = authState.userProfile?.isAdmin ?? false;
          print(
            'Authenticated user: $userName, isRecruiter=$isRecruiter, isAdmin=$isAdmin',
          );

          if (jobsState is JobsError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text('Error: ${jobsState.message}'),
                  SizedBox(height: 16.h),
                  ElevatedButton(
                    onPressed: _resetFilters,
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
                FadeTransition(
                  opacity: _fadeAnimation,
                  child: Row(
                    children: [
                      Text(
                        'Welcome, $userName! 👋',
                        style: TextStyle(
                          fontSize: 24.sp,
                          fontWeight: FontWeight.bold,
                          color: AppColors.primary,
                        ),
                      ),
                      SizedBox(width: 8.w),
                      Icon(
                        HugeIcons.strokeRoundedHandBag01,
                        color: AppColors.primary,
                        size: 24.w,
                      ),
                    ],
                  ),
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
                          HugeIcons.strokeRoundedSearch01,
                          color: AppColors.primary,
                        ),
                        onPressed: _applySearchFilter,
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
                FadeTransition(
                  opacity: _fadeAnimation,
                  child: Text(
                    'Explore Filters',
                    style: TextStyle(
                      fontSize: 18.sp,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ),
                SizedBox(height: 16.h),
                SizedBox(
                  height: 80.h,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    children: [
                      ..._locations.map(
                        (location) => _buildCategoryCard(
                          location,
                          HugeIcons.strokeRoundedLocation01,
                          Colors.blueAccent,
                          isSelected:
                              _selectedFilterType == 'location' &&
                              _selectedFilterValue == location,
                          onTap: () => _applyFilter('location', location),
                        ),
                      ),
                      _buildCategoryCard(
                        '0-1000',
                        HugeIcons.strokeRoundedMoneyBag01,
                        Colors.greenAccent,
                        isSelected:
                            _selectedFilterType == 'salary' &&
                            _selectedFilterValue.toString() == '[0.0, 1000.0]',
                        onTap: () => _applyFilter('salary', [0.0, 1000.0]),
                      ),
                      _buildCategoryCard(
                        '1000-5000',
                        HugeIcons.strokeRoundedMoneyBag01,
                        Colors.greenAccent,
                        isSelected:
                            _selectedFilterType == 'salary' &&
                            _selectedFilterValue.toString() ==
                                '[1000.0, 5000.0]',
                        onTap: () => _applyFilter('salary', [1000.0, 5000.0]),
                      ),
                      _buildCategoryCard(
                        '5000-10000',
                        HugeIcons.strokeRoundedMoneyBag01,
                        Colors.greenAccent,
                        isSelected:
                            _selectedFilterType == 'salary' &&
                            _selectedFilterValue.toString() ==
                                '[5000.0, 10000.0]',
                        onTap: () => _applyFilter('salary', [5000.0, 10000.0]),
                      ),
                      _buildCategoryCard(
                        '10000+',
                        HugeIcons.strokeRoundedMoneyBag01,
                        Colors.greenAccent,
                        isSelected:
                            _selectedFilterType == 'salary' &&
                            _selectedFilterValue.toString() ==
                                '[10000.0, null]',
                        onTap: () => _applyFilter('salary', [10000.0, null]),
                      ),
                      _buildCategoryCard(
                        'Recent',
                        HugeIcons.strokeRoundedClock01,
                        Colors.purpleAccent,
                        isSelected: _selectedFilterType == 'recent',
                        onTap: () => _applyFilter('recent', null),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: 24.h),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Available Jobs',
                      style: TextStyle(
                        fontSize: 18.sp,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    TextButton(
                      onPressed: _resetFilters,
                      child: Text(
                        'View All',
                        style: TextStyle(color: AppColors.primary),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 16.h),
                _allJobs.isNotEmpty
                    ? Column(
                      children: List.generate(
                        _allJobs.length,
                        (index) => Padding(
                          padding: EdgeInsets.only(bottom: 16.h),
                          child: _buildJobCard(
                            context,
                            job: _allJobs[index],
                            icon: HugeIcons.strokeRoundedBriefcase01,
                            color:
                                [
                                  Colors.blueAccent,
                                  Colors.greenAccent,
                                  Colors.purpleAccent,
                                  Colors.orangeAccent,
                                ][index % 4],
                            isRecruiter: isRecruiter,
                            isAdmin: isAdmin,
                          ),
                        ),
                      ),
                    )
                    : jobsState is JobsLoading
                    ? const Center(child: CircularProgressIndicator())
                    : const Center(child: Text('No jobs available')),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildCategoryCard(
    String title,
    IconData icon,
    Color color, {
    bool isSelected = false,
    VoidCallback? onTap,
  }) {
    return Padding(
      padding: EdgeInsets.only(right: 16.w),
      child: GestureDetector(
        onTap: onTap,
        child: Column(
          children: [
            Container(
              width: 50.w,
              height: 50.h,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: color.withOpacity(0.3),
                border:
                    isSelected ? Border.all(color: color, width: 3.r) : null,
                boxShadow: [
                  BoxShadow(
                    color: color.withOpacity(0.2),
                    blurRadius: 8.r,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Icon(icon, size: 30.r, color: color),
            ),
            SizedBox(height: 8.h),
            Text(
              title,
              style: TextStyle(
                fontSize: 12.sp,
                color: AppColors.textPrimary,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildJobCard(
    BuildContext context, {
    required Job job,
    required IconData icon,
    required Color color,
    required bool isRecruiter,
    required bool isAdmin,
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
        Navigator.pushNamed(
          context,
          AppRoutes.jobDetails,
          arguments: job, // Pass Job object directly
        );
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
              child: Icon(icon, size: 24.r, color: color),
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
