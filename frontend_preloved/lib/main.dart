import 'package:flutter/material.dart';
import 'pages/splash_screen.dart';
import 'utils/colors.dart';

void main() {
  runApp(const PrelovedHubApp());
}

class PrelovedHubApp extends StatelessWidget {
  const PrelovedHubApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'PRELOVED HUB',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primaryColor: AppColors.primary,
        scaffoldBackgroundColor: AppColors.background,
        fontFamily: 'Roboto',
        colorScheme: ColorScheme.fromSeed(
          seedColor: AppColors.primary,
          primary: AppColors.primary,
          secondary: AppColors.secondary,
        ),
        useMaterial3: true,
      ),
      home: SplashScreen(),
    );
  }
}
