import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:job_portal_mobile/config/theme/app_colors.dart';
import 'package:job_portal_mobile/features/jobs/data/models/application.dart';
import 'package:loading_icon_button/loading_icon_button.dart';
import 'package:floating_snackbar/floating_snackbar.dart';

class ApplicationActionBottomSheet extends StatefulWidget {
  final JobApplication application;
  final VoidCallback onAccept;
  final VoidCallback onReject;

  const ApplicationActionBottomSheet({
    super.key,
    required this.application,
    required this.onAccept,
    required this.onReject,
  });

  @override
  State<ApplicationActionBottomSheet> createState() =>
      _ApplicationActionBottomSheetState();
}

class _ApplicationActionBottomSheetState
    extends State<ApplicationActionBottomSheet> {
  final LoadingButtonController _acceptButtonController =
      LoadingButtonController();
  final LoadingButtonController _rejectButtonController =
      LoadingButtonController();
  String? previousStatus;

  @override
  void initState() {
    super.initState();
    previousStatus =
        widget.application.status ?? 'Pending'; // Default to 'Pending' if null
  }

  void _handleAccept() async {
    print(
      'ApplicationActionBottomSheet: Accepting application ${widget.application.id}',
    );
    _acceptButtonController.start();
    try {
      widget.onAccept();
      _acceptButtonController.success();
      Future.delayed(const Duration(seconds: 1), () {
        if (mounted) {
          _acceptButtonController.reset();
          floatingSnackBar(
            message:
                'Candidature acceptée avec succès (Statut: $previousStatus -> Accepted)',
            context: context,
            textStyle: const TextStyle(color: Colors.white),
            backgroundColor: AppColors.primary,
            duration: const Duration(seconds: 3),
          );
          Navigator.pop(context);
        }
      });
    } catch (e) {
      print('ApplicationActionBottomSheet: Error accepting application: $e');
      _acceptButtonController.error();
      Future.delayed(const Duration(seconds: 1), () {
        if (mounted) {
          _acceptButtonController.reset();
          floatingSnackBar(
            message: 'Erreur lors de l\'acceptation: $e',
            context: context,
            textStyle: const TextStyle(color: Colors.white),
            backgroundColor: AppColors.error,
            duration: const Duration(seconds: 3),
          );
        }
      });
    }
  }

  void _handleReject() async {
    print(
      'ApplicationActionBottomSheet: Rejecting application ${widget.application.id}',
    );
    _rejectButtonController.start();
    try {
      widget.onReject();
      _rejectButtonController.success();
      Future.delayed(const Duration(seconds: 1), () {
        if (mounted) {
          _rejectButtonController.reset();
          floatingSnackBar(
            message:
                'Candidature rejetée avec succès (Statut: $previousStatus -> Rejected)',
            context: context,
            textStyle: const TextStyle(color: Colors.white),
            backgroundColor: AppColors.error,
            duration: const Duration(seconds: 3),
          );
          Navigator.pop(context);
        }
      });
    } catch (e) {
      print('ApplicationActionBottomSheet: Error rejecting application: $e');
      _rejectButtonController.error();
      Future.delayed(const Duration(seconds: 1), () {
        if (mounted) {
          _rejectButtonController.reset();
          floatingSnackBar(
            message: 'Erreur lors du rejet: $e',
            context: context,
            textStyle: const TextStyle(color: Colors.white),
            backgroundColor: AppColors.error,
            duration: const Duration(seconds: 3),
          );
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.backgroundLight,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
      ),
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Drag handle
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
            // Title
            Text(
              'Application from ${widget.application.applicantName}',
              style: TextStyle(
                fontSize: 20.sp,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
            SizedBox(height: 16.h),
            // Candidate Information Section
            Text(
              'Candidate Information',
              style: TextStyle(
                fontSize: 16.sp,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
            SizedBox(height: 8.h),
            // Applicant Name
            _buildInfoRow('Name', widget.application.applicantName),
            // Applicant ID
            _buildInfoRow('Applicant ID', widget.application.id),
            // Applied Date
            _buildInfoRow(
              'Applied On',
              widget.application.appliedAt.toLocal().toString().split(' ')[0],
            ),
            // Current Status
            _buildInfoRow(
              'Current Status',
              widget.application.status ?? 'Pending',
            ),
            SizedBox(height: 16.h),
            // Cover Letter Section
            Text(
              'Cover Letter',
              style: TextStyle(
                fontSize: 16.sp,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
            SizedBox(height: 8.h),
            Container(
              padding: EdgeInsets.all(12.w),
              decoration: BoxDecoration(
                color: AppColors.backgroundLight,
                border: Border.all(
                  color: AppColors.textSecondary.withOpacity(0.2),
                ),
                borderRadius: BorderRadius.circular(10.r),
              ),
              child: Text(
                widget.application.coverLetter ?? 'No cover letter provided.',
                style: TextStyle(
                  fontSize: 14.sp,
                  color: AppColors.textSecondary,
                  height: 1.5,
                ),
              ),
            ),
            SizedBox(height: 24.h),
            // Action Buttons
            Row(
              children: [
                Expanded(
                  child: LoadingButton(
                    primaryColor: AppColors.primary,
                    iconColor: Colors.white,
                    successColor: AppColors.primary,
                    errorColor: AppColors.error,
                    successIcon: HugeIcons.strokeRoundedCheckmarkCircle01,
                    failedIcon: HugeIcons.strokeRoundedXml01,
                    iconData: HugeIcons.strokeRoundedCheckmarkCircle01,
                    child: Text(
                      'Accepter',
                      style: TextStyle(color: Colors.white, fontSize: 16.sp),
                    ),
                    onPressed: _handleAccept,
                    controller: _acceptButtonController,
                    borderRadius: 30.r,
                    loaderSize: 24.w,
                    duration: const Duration(seconds: 1),
                  ),
                ),
                SizedBox(width: 16.w),
                Expanded(
                  child: LoadingButton(
                    primaryColor: AppColors.error,
                    iconColor: Colors.white,
                    successColor: AppColors.error,
                    errorColor: AppColors.error,
                    successIcon: HugeIcons.strokeRoundedCheckmarkCircle01,
                    failedIcon: HugeIcons.strokeRoundedXml01,
                    iconData: HugeIcons.strokeRoundedXml01,
                    child: Text(
                      'Rejeter',
                      style: TextStyle(color: Colors.white, fontSize: 16.sp),
                    ),
                    onPressed: _handleReject,
                    controller: _rejectButtonController,
                    borderRadius: 30.r,
                    loaderSize: 24.w,
                    duration: const Duration(seconds: 1),
                  ),
                ),
              ],
            ),
            SizedBox(height: 16.h),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 4.h),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100.w,
            child: Text(
              '$label:',
              style: TextStyle(
                fontSize: 14.sp,
                fontWeight: FontWeight.w500,
                color: AppColors.textSecondary,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: TextStyle(fontSize: 14.sp, color: AppColors.textPrimary),
            ),
          ),
        ],
      ),
    );
  }
}
