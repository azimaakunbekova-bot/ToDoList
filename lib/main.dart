import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:todolist_flut/home/home_cubit.dart';
import 'package:todolist_flut/home/home_page.dart';
import 'const.dart';
import 'onboarding/onboarding_page.dart';
import 'database/database.dart';


void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Hive.initFlutter();
  await Hive.openBox('todoBox');

  final prefs = await SharedPreferences.getInstance();
  final bool isOnboardingViewed = prefs.getBool(onboardingKey) ?? false;

  runApp(
    RepositoryProvider(
      create: (_) => AppDatabase(),
      child: BlocProvider(
  create: (context) => HomeCubit(
    database: context.read<AppDatabase>(),
  ),
  child: MyApp(
    isOnboardingViewed: isOnboardingViewed,
  ),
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