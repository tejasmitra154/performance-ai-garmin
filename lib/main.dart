import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import 'services/storage_service.dart';
import 'viewmodels/coach_viewmodel.dart';
import 'views/coach/coach_view.dart';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'theme/app_theme.dart';
import 'viewmodels/navigation_viewmodel.dart';
import 'viewmodels/home_viewmodel.dart';
import 'viewmodels/nutrition_viewmodel.dart';
import 'viewmodels/profile_viewmodel.dart';
import 'viewmodels/garmin_viewmodel.dart';

import 'views/home/home_view.dart';
import 'views/training/training_view.dart';
import 'views/nutrition/nutrition_view.dart';
import 'views/profile/profile_view.dart';
import 'viewmodels/training_viewmodel.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final storage = StorageService(await SharedPreferences.getInstance());
  const secure = FlutterSecureStorage();
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => NavigationViewModel()),
        ChangeNotifierProvider(
          create: (_) => GarminViewModel(secure: secure)..restore(),
        ),
        ChangeNotifierProxyProvider<GarminViewModel, HomeViewModel>(
          create: (_) => HomeViewModel(),
          update: (_, garminViewModel, homeViewModel) {
            return homeViewModel!..setRepository(garminViewModel.repository);
          },
        ),
        ChangeNotifierProxyProvider<GarminViewModel, TrainingViewModel>(
          create: (_) => TrainingViewModel(storage: storage),
          update: (_, garminViewModel, trainingViewModel) {
            return trainingViewModel!
              ..setRepository(garminViewModel.repository);
          },
        ),
        ChangeNotifierProvider(
          create: (_) => NutritionViewModel(storage: storage),
        ),
        ChangeNotifierProvider(
          create: (_) => ProfileViewModel(storage: storage),
        ),
        ChangeNotifierProvider(
          create: (_) => CoachViewModel(storage, secure)..restore(),
        ),
      ],
      child: const PerformanceAIApp(),
    ),
  );
}

class PerformanceAIApp extends StatelessWidget {
  const PerformanceAIApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Performance AI',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.darkTheme,
      home: const MainNavigation(),
    );
  }
}

class MainNavigation extends StatelessWidget {
  const MainNavigation({super.key});

  static const List<Widget> _screens = [
    HomeView(),
    TrainingView(),
    NutritionView(),
    CoachView(),
    ProfileView(),
  ];

  @override
  Widget build(BuildContext context) {
    return Consumer<NavigationViewModel>(
      builder: (context, navigation, child) {
        return Scaffold(
          body: IndexedStack(
            index: navigation.selectedIndex,
            children: _screens,
          ),
          bottomNavigationBar: BottomNavigationBar(
            type: BottomNavigationBarType.fixed,
            currentIndex: navigation.selectedIndex,
            onTap: navigation.changeTab,
            items: const [
              BottomNavigationBarItem(
                icon: Icon(Icons.home_outlined),
                activeIcon: Icon(Icons.home),
                label: 'Home',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.fitness_center),
                label: 'Training',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.restaurant_outlined),
                label: 'Nutrition',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.auto_awesome),
                label: 'Coach',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.person_outline),
                label: 'Profile',
              ),
            ],
          ),
        );
      },
    );
  }
}
