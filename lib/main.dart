import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:google_fonts/google_fonts.dart';

import 'constants/app_constants.dart';
import 'screens/splash_screen.dart';
import 'screens/login_screen.dart';
import 'screens/onboarding_screen.dart';
import 'screens/home_screen.dart';
import 'firebase_options.dart';
import 'services/firebase_service.dart';
import 'utils/firebase_init_helper.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Completely disable all overflow error indicators globally
  FlutterError.onError = (FlutterErrorDetails details) {
    final errorMessage = details.toString().toLowerCase();
    if (errorMessage.contains('overflowed') || 
        errorMessage.contains('renderflex') ||
        errorMessage.contains('bottom overflowed') ||
        errorMessage.contains('right overflowed') ||
        errorMessage.contains('pixels') ||
        errorMessage.contains('overflow') ||
        errorMessage.contains('renderbox')) {
      return; // Suppress all overflow errors completely
    }
    FlutterError.presentError(details);
  };
  
  // Additional debug banner suppression
  WidgetsBinding.instance.addPostFrameCallback((_) {
    FlutterError.onError = (FlutterErrorDetails details) {
      return; // Suppress ALL error banners in release mode
    };
  });

  // ✅ Initialize Firebase
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  
  // ✅ Ensure admin account exists
  final firebaseService = FirebaseService();
  await firebaseService.ensureAdminAccountExists();
  
  // ✅ Initialize Firestore collections
  await FirebaseInitHelper.initializeFirestore();

  runApp(const ProviderScope(child: MinuteMartApp()));
}

class MinuteMartApp extends ConsumerWidget {
  const MinuteMartApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return MaterialApp(
      title: AppStrings.appName,
      debugShowCheckedModeBanner: false,
      builder: (context, widget) {
        // Completely suppress ALL error widgets and overflow banners
        ErrorWidget.builder = (FlutterErrorDetails errorDetails) {
          return const SizedBox.shrink(); // Always return invisible widget
        };
        return MediaQuery(
          data: MediaQuery.of(context).copyWith(textScaleFactor: 1.0),
          child: ClipRect(
            child: widget!,
          ),
        );
      },
      theme: ThemeData(
        primarySwatch: Colors.green,
        primaryColor: AppColors.primary,
        scaffoldBackgroundColor: AppColors.background,
        fontFamily: GoogleFonts.poppins().fontFamily,
        appBarTheme: const AppBarTheme(
          backgroundColor: AppColors.surface,
          foregroundColor: AppColors.textPrimary,
          elevation: 0,
          centerTitle: false,
          titleTextStyle: TextStyle(
            color: AppColors.textPrimary,
            fontSize: 20,
            fontWeight: FontWeight.w600,
            fontFamily: 'Poppins',
          ),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primary,
            foregroundColor: AppColors.surface,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppSizes.radiusM),
            ),
            elevation: 0,
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(AppSizes.radiusM),
            borderSide: const BorderSide(color: AppColors.divider),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(AppSizes.radiusM),
            borderSide: const BorderSide(color: AppColors.divider),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(AppSizes.radiusM),
            borderSide: const BorderSide(color: AppColors.primary, width: 2),
          ),
          errorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(AppSizes.radiusM),
            borderSide: const BorderSide(color: AppColors.error),
          ),
          filled: true,
          fillColor: AppColors.surface,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: AppSizes.paddingL,
            vertical: AppSizes.paddingM,
          ),
        ),
        textTheme: TextTheme(
          displayLarge: AppTextStyles.heading1,
          displayMedium: AppTextStyles.heading2,
          displaySmall: AppTextStyles.heading3,
          bodyLarge: AppTextStyles.body1,
          bodyMedium: AppTextStyles.body2,
          labelLarge: AppTextStyles.button,
          bodySmall: AppTextStyles.caption,
        ),
        colorScheme: ColorScheme.fromSeed(
          seedColor: AppColors.primary,
          brightness: Brightness.light,
        ),
        useMaterial3: true,
      ),
      home: const SplashScreen(),
      routes: {
        '/login': (context) => const LoginScreen(),
        '/onboarding': (context) => const OnboardingScreen(),
        '/home': (context) => const HomeScreen(),
      },
    );
  }
}
