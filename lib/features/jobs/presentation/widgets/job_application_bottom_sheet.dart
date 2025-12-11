import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:job_portal_mobile/config/theme/app_colors.dart';
import 'package:job_portal_mobile/features/authentication/presentation/bloc/auth_state.dart';
import 'package:job_portal_mobile/features/jobs/data/models/job.dart';

class JobApplicationBottomSheet extends StatefulWidget {
  final Job job;
  final String applicantName;
  final String applicantId;
  final Function(Map<String, dynamic>) onApply;

  const JobApplicationBottomSheet({
    super.key,
    required this.job,
    required this.applicantName,
    required this.applicantId,
    required this.onApply,
  });

  @override
  State<JobApplicationBottomSheet> createState() =>
      _JobApplicationBottomSheetState();
}

class _JobApplicationBottomSheetState extends State<JobApplicationBottomSheet> {
  final TextEditingController _coverLetterController = TextEditingController();
  bool _isSubmitting = false;
  String? _message;
  Color? _messageColor;

  @override
  void dispose() {
    _coverLetterController.dispose();
    super.dispose();
  }

  Future<void> _submitApplication() async {
    setState(() {
      _isSubmitting = true;
      _message = null;
    });

    final applicationData = {
      'jobId': widget.job.id,
      'jobTitle': widget.job.title,
      'applicantName': widget.applicantName,
      'applicantId': widget.applicantId,
      'coverLetter': _coverLetterController.text,
      'appliedAt': DateTime.now().toIso8601String(),
    };

    try {
      await widget.onApply(applicationData);
      setState(() {
        _isSubmitting = false;
        _message = 'Application submitted successfully';
        _messageColor = AppColors.secondary;
      });
    } catch (e) {
      setState(() {
        _isSubmitting = false;
        _message = 'Error: Failed to submit application';
        _messageColor = AppColors.error;
      });
    }

    if (_message != null) {
      await Future.delayed(const Duration(seconds: 2));
      if (mounted) {
        Navigator.pop(context);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        FocusScope.of(context).unfocus();
      },
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.backgroundLight,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom,
          ),
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 40.w,
                      height: 5.h,
                      margin: EdgeInsets.only(bottom: 16.h),
                      decoration: BoxDecoration(
                        color: AppColors.textSecondary.withOpacity(0.5),
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                  Text(
                    'Apply for ${widget.job.title}',
                    style: TextStyle(
                      fontSize: 20.sp,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  SizedBox(height: 16.h),
                  Text(
                    'Applicant: ${widget.applicantName}',
                    style: TextStyle(
                      fontSize: 16.sp,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  SizedBox(height: 16.h),
                  Text(
                    'Company: ${widget.job.company}',
                    style: TextStyle(
                      fontSize: 16.sp,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  SizedBox(height: 16.h),
                  Text(
                    'Location: ${widget.job.location}',
                    style: TextStyle(
                      fontSize: 16.sp,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  SizedBox(height: 24.h),
                  Text(
                    'Cover Letter',
                    style: TextStyle(
                      fontSize: 16.sp,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  SizedBox(height: 8.h),
                  TextField(
                    controller: _coverLetterController,
                    maxLines: 5,
                    decoration: InputDecoration(
                      hintText: 'Write your cover letter here...',
                      hintStyle: TextStyle(
                        color: AppColors.textSecondary.withOpacity(0.6),
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12.r),
                        borderSide: BorderSide(color: AppColors.textSecondary),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12.r),
                        borderSide: BorderSide(color: AppColors.textSecondary),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12.r),
                        borderSide: BorderSide(color: AppColors.primary),
                      ),
                      filled: true,
                      fillColor: Colors.white,
                    ),
                    style: TextStyle(color: AppColors.textPrimary),
                  ),
                  SizedBox(height: 24.h),
                  if (_message != null)
                    Padding(
                      padding: EdgeInsets.only(bottom: 16.h),
                      child: Text(
                        _message!,
                        style: TextStyle(
                          fontSize: 14.sp,
                          color: _messageColor,
                          fontWeight: FontWeight.w500,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: _isSubmitting ? null : _submitApplication,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        padding: EdgeInsets.symmetric(vertical: 16.h),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(30.r),
                        ),
                        elevation: 8,
                        shadowColor: AppColors.primary.withOpacity(0.4),
                      ),
                      child:
                          _isSubmitting
                              ? SizedBox(
                                width: 20.w,
                                height: 20.h,
                                child: CircularProgressIndicator(
                                  color: Colors.white,
                                  strokeWidth: 2.w,
                                ),
                              )
                              : Text(
                                'Submit Application',
                                style: TextStyle(
                                  fontSize: 16.sp,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.white,
                                ),
                              ),
                    ),
                  ),
                  SizedBox(height: 16.h),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
