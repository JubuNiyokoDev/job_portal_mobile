import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:job_portal_mobile/config/theme/app_colors.dart';
import 'package:job_portal_mobile/features/authentication/presentation/pages/profile_page.dart';
import 'package:job_portal_mobile/features/home/presentation/pages/home_page.dart';
import 'package:job_portal_mobile/features/jobs/presentation/pages/jobs_page.dart';

class BackgroundWidget extends StatefulWidget {
  final int initialIndex;
  final Widget? child;
  final bool showNavBar;

  const BackgroundWidget({
    super.key,
    this.initialIndex = 0,
    this.child,
    this.showNavBar = true,
  });

  @override
  State<BackgroundWidget> createState() => _BackgroundWidgetState();
}

class _BackgroundWidgetState extends State<BackgroundWidget> {
  late int _currentIndex;

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex;
  }

  final List<Widget> _pages = [
    const HomePage(),
    const JobsPage(),
    const ProfilePage(),
  ];

  void _onNavTap(int index) {
    setState(() {
      _currentIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            AppColors.backgroundLight.withOpacity(0.9),
            AppColors.cardBackground,
          ],
        ),
      ),
      child: Stack(
        children: [
          // Cercles colorés inspirés des mockups
          Positioned(
            top: -50.h,
            left: -50.w,
            child: Container(
              width: 150.w,
              height: 150.h,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.blue.withOpacity(0.2),
              ),
            ),
          ),
          Positioned(
            bottom: -30.h,
            right: -30.w,
            child: Container(
              width: 120.w,
              height: 120.h,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.yellow.withOpacity(0.2),
              ),
            ),
          ),
          Positioned(
            top: 100.h,
            right: 20.w,
            child: Container(
              width: 80.w,
              height: 80.h,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.pink.withOpacity(0.2),
              ),
            ),
          ),
          SafeArea(
            child: Scaffold(
              backgroundColor: Colors.transparent,
              body: widget.child ?? _pages[_currentIndex],
              bottomNavigationBar:
                  widget.showNavBar && widget.child == null
                      ? BottomNavigationBar(
                        backgroundColor: AppColors.cardBackground.withOpacity(
                          0.8,
                        ),
                        selectedItemColor: AppColors.primary,
                        unselectedItemColor: AppColors.textSecondary,
                        currentIndex: _currentIndex,
                        onTap: _onNavTap,
                        items: const [
                          BottomNavigationBarItem(
                            icon: Icon(HugeIcons.strokeRoundedHome01),
                            label: 'Home',
                          ),
                          BottomNavigationBarItem(
                            icon: Icon(HugeIcons.strokeRoundedBriefcase01),
                            label: 'Jobs',
                          ),
                          BottomNavigationBarItem(
                            icon: Icon(HugeIcons.strokeRoundedUser),
                            label: 'Profile',
                          ),
                        ],
                      )
                      : null,
            ),
          ),
        ],
      ),
    );
  }
}
