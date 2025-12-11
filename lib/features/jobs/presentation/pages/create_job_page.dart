import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:job_portal_mobile/config/theme/app_colors.dart';
import 'package:job_portal_mobile/features/jobs/presentation/bloc/jobs_cubit.dart';
import 'package:job_portal_mobile/features/jobs/presentation/bloc/jobs_state.dart';
import 'package:loading_icon_button/loading_icon_button.dart';
import 'package:floating_snackbar/floating_snackbar.dart';

class CreateJobPage extends StatefulWidget {
  const CreateJobPage({super.key});

  @override
  State<CreateJobPage> createState() => _CreateJobPageState();
}

class _CreateJobPageState extends State<CreateJobPage> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _companyController = TextEditingController();
  final _locationController = TextEditingController();
  final _minSalaryController = TextEditingController();
  final _maxSalaryController = TextEditingController();
  final _btnController = LoadingButtonController();

  bool get isFormValid {
    return _titleController.text.isNotEmpty &&
        _descriptionController.text.isNotEmpty &&
        _companyController.text.isNotEmpty &&
        _locationController.text.isNotEmpty;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _companyController.dispose();
    _locationController.dispose();
    _minSalaryController.dispose();
    _maxSalaryController.dispose();
    super.dispose();
  }

  void _submitForm() {
    if (_formKey.currentState!.validate()) {
      final jobData = {
        'title': _titleController.text,
        'description': _descriptionController.text,
        'company': _companyController.text,
        'location': _locationController.text,
        'minSalary':
            _minSalaryController.text.isNotEmpty
                ? double.parse(_minSalaryController.text)
                : null,
        'maxSalary':
            _maxSalaryController.text.isNotEmpty
                ? double.parse(_maxSalaryController.text)
                : null,
        'createdAt': DateTime.now().toIso8601String(),
        'expiresAt': DateTime.now().add(Duration(days: 30)).toIso8601String(),
        'publisherName': 'Current User', // Replace with actual user data
        'isExpired': false,
        'hasApplied': false,
        'totalApplications': 0,
      };

      context.read<JobsCubit>().createJob(jobData);
    }
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: SingleChildScrollView(
        child: Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: 400.w),
            child: BlocConsumer<JobsCubit, JobsState>(
              listener: (context, state) {
                if (state is JobsLoading) {
                  _btnController.start();
                } else if (state is JobLoaded) {
                  _btnController.success();
                  Future.delayed(const Duration(seconds: 1), () {
                    if (mounted) {
                      _btnController.reset();
                      floatingSnackBar(
                        message: 'Job created successfully',
                        context: context,
                        textStyle: const TextStyle(color: Colors.white),
                        backgroundColor: AppColors.secondary,
                        duration: const Duration(seconds: 3),
                      );
                      Navigator.pop(context);
                    }
                  });
                } else if (state is JobsError) {
                  _btnController.error();
                  Future.delayed(const Duration(seconds: 1), () {
                    _btnController.reset();
                    floatingSnackBar(
                      message: state.message,
                      context: context,
                      textStyle: const TextStyle(color: Colors.white),
                      backgroundColor: AppColors.error,
                      duration: const Duration(seconds: 3),
                    );
                  });
                }
              },
              builder: (context, state) {
                return Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: 20.w,
                    vertical: 30.h,
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      IconButton(
                        icon: Icon(
                          Icons.arrow_back,
                          color: AppColors.textSecondary,
                        ),
                        onPressed: () => Navigator.pop(context),
                      ),
                      SizedBox(height: 20.h),
                      Text(
                        'Create New Job',
                        style: TextStyle(
                          fontSize: 28.sp,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textPrimary,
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
                          child: Form(
                            key: _formKey,
                            child: Column(
                              children: [
                                TextFormField(
                                  controller: _titleController,
                                  decoration: InputDecoration(
                                    labelText: 'Job Title',
                                    labelStyle: TextStyle(
                                      color: AppColors.textSecondary,
                                    ),
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(12.r),
                                    ),
                                    contentPadding: EdgeInsets.symmetric(
                                      horizontal: 12.w,
                                      vertical: 10.h,
                                    ),
                                  ),
                                  validator: (value) {
                                    if (value == null || value.isEmpty) {
                                      return 'Please enter a job title';
                                    }
                                    return null;
                                  },
                                  onChanged: (_) => setState(() {}),
                                ),
                                SizedBox(height: 20.h),
                                TextFormField(
                                  controller: _descriptionController,
                                  decoration: InputDecoration(
                                    labelText: 'Job Description',
                                    labelStyle: TextStyle(
                                      color: AppColors.textSecondary,
                                    ),
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(12.r),
                                    ),
                                    contentPadding: EdgeInsets.symmetric(
                                      horizontal: 12.w,
                                      vertical: 10.h,
                                    ),
                                  ),
                                  maxLines: 4,
                                  validator: (value) {
                                    if (value == null || value.isEmpty) {
                                      return 'Please enter a job description';
                                    }
                                    return null;
                                  },
                                  onChanged: (_) => setState(() {}),
                                ),
                                SizedBox(height: 20.h),
                                TextFormField(
                                  controller: _companyController,
                                  decoration: InputDecoration(
                                    labelText: 'Company Name',
                                    labelStyle: TextStyle(
                                      color: AppColors.textSecondary,
                                    ),
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(12.r),
                                    ),
                                    contentPadding: EdgeInsets.symmetric(
                                      horizontal: 12.w,
                                      vertical: 10.h,
                                    ),
                                  ),
                                  validator: (value) {
                                    if (value == null || value.isEmpty) {
                                      return 'Please enter a company name';
                                    }
                                    return null;
                                  },
                                  onChanged: (_) => setState(() {}),
                                ),
                                SizedBox(height: 20.h),
                                TextFormField(
                                  controller: _locationController,
                                  decoration: InputDecoration(
                                    labelText: 'Location',
                                    labelStyle: TextStyle(
                                      color: AppColors.textSecondary,
                                    ),
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(12.r),
                                    ),
                                    contentPadding: EdgeInsets.symmetric(
                                      horizontal: 12.w,
                                      vertical: 10.h,
                                    ),
                                  ),
                                  validator: (value) {
                                    if (value == null || value.isEmpty) {
                                      return 'Please enter a location';
                                    }
                                    return null;
                                  },
                                  onChanged: (_) => setState(() {}),
                                ),
                                SizedBox(height: 20.h),
                                TextFormField(
                                  controller: _minSalaryController,
                                  decoration: InputDecoration(
                                    labelText: 'Minimum Salary (optional)',
                                    labelStyle: TextStyle(
                                      color: AppColors.textSecondary,
                                    ),
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(12.r),
                                    ),
                                    contentPadding: EdgeInsets.symmetric(
                                      horizontal: 12.w,
                                      vertical: 10.h,
                                    ),
                                  ),
                                  keyboardType: TextInputType.number,
                                  validator: (value) {
                                    if (value != null && value.isNotEmpty) {
                                      final numValue = double.tryParse(value);
                                      if (numValue == null || numValue < 0) {
                                        return 'Please enter a valid salary';
                                      }
                                    }
                                    return null;
                                  },
                                ),
                                SizedBox(height: 20.h),
                                TextFormField(
                                  controller: _maxSalaryController,
                                  decoration: InputDecoration(
                                    labelText: 'Maximum Salary (optional)',
                                    labelStyle: TextStyle(
                                      color: AppColors.textSecondary,
                                    ),
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(12.r),
                                    ),
                                    contentPadding: EdgeInsets.symmetric(
                                      horizontal: 12.w,
                                      vertical: 10.h,
                                    ),
                                  ),
                                  keyboardType: TextInputType.number,
                                  validator: (value) {
                                    if (value != null && value.isNotEmpty) {
                                      final numValue = double.tryParse(value);
                                      if (numValue == null || numValue < 0) {
                                        return 'Please enter a valid salary';
                                      }
                                      if (_minSalaryController
                                          .text
                                          .isNotEmpty) {
                                        final minSalary = double.tryParse(
                                          _minSalaryController.text,
                                        );
                                        if (minSalary != null &&
                                            numValue < minSalary) {
                                          return 'Maximum salary must be greater than or equal to minimum salary';
                                        }
                                      }
                                    }
                                    return null;
                                  },
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      SizedBox(height: 16.h),
                      LoadingButton(
                        primaryColor: AppColors.secondary,
                        iconColor: Colors.white,
                        successColor: AppColors.secondary,
                        errorColor: AppColors.error,
                        successIcon: HugeIcons.strokeRoundedTextCheck,
                        failedIcon: HugeIcons.strokeRoundedAccess,
                        iconData: HugeIcons.strokeRoundedAdd01,
                        child: Text(
                          'Create Job',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 16.sp,
                          ),
                        ),
                        onPressed: isFormValid ? _submitForm : null,
                        controller: _btnController,
                        borderRadius: 12.r,
                        loaderSize: 24.w,
                        duration: const Duration(seconds: 1),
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
