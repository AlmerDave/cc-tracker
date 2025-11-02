import 'package:flutter/material.dart';
import 'package:cc_tracker/config/constants.dart';
import 'package:cc_tracker/screens/main_navigation_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _navigateToHome();
  }

  Future<void> _navigateToHome() async {
    await Future.delayed(AppConstants.splashDuration);
    if (mounted) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const MainNavigationScreen()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppConstants.primaryColor,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Credit Card Icon
            Image.asset(
              AppImages.appIcon,
              width: 150,
              height: 150,
            ),
            SizedBox(height: AppConstants.paddingLarge),
            
            // App Name
            Text(
              AppConstants.appName,
              style: TextStyle(
                fontSize: AppConstants.fontSizeXXLarge,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            SizedBox(height: AppConstants.paddingSmall),
            
            // Tagline
            Text(
              AppConstants.appTagline,
              style: TextStyle(
                fontSize: AppConstants.fontSizeLarge,
                color: Colors.white70,
              ),
            ),
            SizedBox(height: AppConstants.paddingXLarge),
            
            // Loading Indicator
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  '${AppEmojis.hourglass} ${AppStrings.loading}',
                  style: TextStyle(
                    fontSize: AppConstants.fontSizeMedium,
                    color: Colors.white70,
                  ),
                ),
              ],
            ),
            SizedBox(height: AppConstants.paddingMedium),
            
            // Progress Indicator
            SizedBox(
              width: 40,
              height: 40,
              child: CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                strokeWidth: 3,
              ),
            ),
          ],
        ),
      ),
    );
  }
}