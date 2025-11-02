import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _scaleAnimation;
  late Animation<double> _fadeAnimation;
  bool _isInitialized = false;
  String _statusMessage = 'Initializing...';

  @override
  void initState() {
    super.initState();
    _setupAnimations();
    _initializeApp();
  }

  void _setupAnimations() {
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 2000),
      vsync: this,
    );

    _scaleAnimation = Tween<double>(
      begin: 0.8,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.elasticOut,
    ));

    _fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: const Interval(0.0, 0.6, curve: Curves.easeIn),
    ));

    _animationController.forward();
  }

  Future<void> _initializeApp() async {
    try {
      // Simulate authentication check
      setState(() => _statusMessage = 'Checking authentication...');
      await Future.delayed(const Duration(milliseconds: 800));

      // Simulate loading user preferences
      setState(() => _statusMessage = 'Loading preferences...');
      await Future.delayed(const Duration(milliseconds: 600));

      // Simulate Gemini API connection
      setState(() => _statusMessage = 'Connecting to AI service...');
      await Future.delayed(const Duration(milliseconds: 700));

      // Simulate chat history preparation
      setState(() => _statusMessage = 'Preparing chat history...');
      await Future.delayed(const Duration(milliseconds: 500));

      setState(() {
        _statusMessage = 'Ready!';
        _isInitialized = true;
      });

      // Wait for animation to complete
      await Future.delayed(const Duration(milliseconds: 800));

      if (mounted) {
        _navigateToNextScreen();
      }
    } catch (e) {
      setState(() => _statusMessage = 'Connection failed. Retrying...');
      await Future.delayed(const Duration(seconds: 2));
      if (mounted) {
        _initializeApp();
      }
    }
  }

  void _navigateToNextScreen() {
    // Mock authentication status - in real app, check actual auth state
    final bool isAuthenticated = false; // Mock: user not authenticated
    final bool isFirstTime = true; // Mock: first time user

    if (isAuthenticated) {
      Navigator.pushReplacementNamed(context, '/main-chat-interface');
    } else if (isFirstTime) {
      Navigator.pushReplacementNamed(context, '/sign-up-screen');
    } else {
      Navigator.pushReplacementNamed(context, '/login-screen');
    }
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              AppTheme.lightTheme.colorScheme.primary,
              AppTheme.lightTheme.colorScheme.primary.withValues(alpha: 0.8),
              AppTheme.lightTheme.colorScheme.secondary.withValues(alpha: 0.6),
            ],
            stops: const [0.0, 0.6, 1.0],
          ),
        ),
        child: SafeArea(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Expanded(
                flex: 3,
                child: AnimatedBuilder(
                  animation: _animationController,
                  builder: (context, child) {
                    return Transform.scale(
                      scale: _scaleAnimation.value,
                      child: Opacity(
                        opacity: _fadeAnimation.value,
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            // App Logo
                            Container(
                              width: 25.w,
                              height: 25.w,
                              decoration: BoxDecoration(
                                color: AppTheme.lightTheme.colorScheme.surface,
                                borderRadius: BorderRadius.circular(4.w),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withValues(alpha: 0.2),
                                    blurRadius: 20,
                                    offset: const Offset(0, 10),
                                  ),
                                ],
                              ),
                              child: Center(
                                child: CustomIconWidget(
                                  iconName: 'psychology',
                                  color:
                                      AppTheme.lightTheme.colorScheme.primary,
                                  size: 12.w,
                                ),
                              ),
                            ),
                            SizedBox(height: 4.h),
                            // App Name
                            Text(
                              'TeachBot',
                              style: AppTheme.lightTheme.textTheme.headlineLarge
                                  ?.copyWith(
                                color: AppTheme.lightTheme.colorScheme.surface,
                                fontWeight: FontWeight.w700,
                                letterSpacing: -0.5,
                              ),
                            ),
                            SizedBox(height: 1.h),
                            Text(
                              'Your AI Learning Companion',
                              style: AppTheme.lightTheme.textTheme.bodyLarge
                                  ?.copyWith(
                                color: AppTheme.lightTheme.colorScheme.surface
                                    .withValues(alpha: 0.9),
                                fontWeight: FontWeight.w400,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
              // Loading Section
              Expanded(
                flex: 1,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // Loading Indicator
                    SizedBox(
                      width: 8.w,
                      height: 8.w,
                      child: CircularProgressIndicator(
                        strokeWidth: 3,
                        valueColor: AlwaysStoppedAnimation<Color>(
                          AppTheme.lightTheme.colorScheme.surface,
                        ),
                      ),
                    ),
                    SizedBox(height: 3.h),
                    // Status Message
                    AnimatedSwitcher(
                      duration: const Duration(milliseconds: 300),
                      child: Text(
                        _statusMessage,
                        key: ValueKey(_statusMessage),
                        style:
                            AppTheme.lightTheme.textTheme.bodyMedium?.copyWith(
                          color: AppTheme.lightTheme.colorScheme.surface
                              .withValues(alpha: 0.8),
                          fontWeight: FontWeight.w500,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                    SizedBox(height: 2.h),
                    // Progress Indicator
                    Container(
                      width: 60.w,
                      height: 0.5.h,
                      decoration: BoxDecoration(
                        color: AppTheme.lightTheme.colorScheme.surface
                            .withValues(alpha: 0.3),
                        borderRadius: BorderRadius.circular(1.w),
                      ),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 500),
                        width: _isInitialized ? 60.w : 20.w,
                        decoration: BoxDecoration(
                          color: AppTheme.lightTheme.colorScheme.surface,
                          borderRadius: BorderRadius.circular(1.w),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              // Version Info
              Padding(
                padding: EdgeInsets.only(bottom: 4.h),
                child: Text(
                  'Version 1.0.0',
                  style: AppTheme.lightTheme.textTheme.bodySmall?.copyWith(
                    color: AppTheme.lightTheme.colorScheme.surface
                        .withValues(alpha: 0.6),
                    fontSize: 10.sp,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
