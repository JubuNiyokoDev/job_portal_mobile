import 'package:flutter/material.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:job_portal_mobile/config/theme/app_colors.dart';

class CustomLoadingWidget extends StatelessWidget {
  final bool isLoading;
  final Color leftDotColor;
  final Color rightDotColor;
  final Color backgroundColor;

  const CustomLoadingWidget({
    super.key,
    required this.isLoading,
    this.leftDotColor = AppColors.primary,
    this.rightDotColor = AppColors.secondary,
    this.backgroundColor = Colors.transparent,
  });

  @override
  Widget build(BuildContext context) {
    return isLoading
        ? Center(
          child: SpinKitDoubleBounce(
            color: leftDotColor,
            size: 50.0,
            controller: AnimationController(
              vsync: Navigator.of(context),
              duration: const Duration(milliseconds: 1000),
            ),
          ),
        )
        : const SizedBox.shrink();
  }
}
