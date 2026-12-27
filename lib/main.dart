import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:todolist_flut/home/home_cubit.dart';
import 'package:todolist_flut/home/home_page.dart';
import 'const.dart';
import 'onboarding/onboarding_page.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final prefs = await SharedPreferences.getInstance();
  final bool isOnboardingViewed = prefs.getBool(onboardingKey) ?? false;

  runApp(
    BlocProvider(
      create: (_) => HomeCubit(),
      child: MyApp(
        isOnboardingViewed: isOnboardingViewed,
      ),
    ),
  );
}

class MyApp extends StatelessWidget {
  final bool isOnboardingViewed;

  const MyApp({
    super.key,
    required this.isOnboardingViewed,
  });

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Мои задачи',
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: backgroundColor,
        colorScheme: ColorScheme.fromSeed(
          seedColor: primaryColor,
        ),
      ),
      home: isOnboardingViewed
          ? const HomePage()
          : const OnboardingPage(),
    );
  }
}