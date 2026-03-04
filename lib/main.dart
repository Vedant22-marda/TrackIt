import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:provider/provider.dart';
import 'models/category_model.dart';
import 'models/card_detail_model.dart';
import 'models/expense_model.dart';
import 'models/user_profile_model.dart';
import 'providers/expense_provider.dart';
import 'providers/settings_provider.dart';
import 'screens/auth_screen.dart';
import 'screens/main_screen.dart';
import 'services/notification_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Notifications
  await NotificationService.init();

  // Initialize Hive
  await Hive.initFlutter();

  // Register Adapters
  Hive.registerAdapter(CategoryAdapter());
  Hive.registerAdapter(CardDetailAdapter());
  Hive.registerAdapter(ExpenseAdapter());
  Hive.registerAdapter(UserProfileAdapter());

  // Open Boxes
  await Hive.openBox<Expense>('expenses');
  await Hive.openBox<UserProfile>('userProfile');
  await Hive.openBox('settings'); // For theme and notifications

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => SettingsProvider()),
        ChangeNotifierProvider(create: (_) => ExpenseProvider()),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  bool _authenticated = false;

  @override
  Widget build(BuildContext context) {
    final settings = Provider.of<SettingsProvider>(context);

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'TrackIt',
      theme: settings.activeTheme,
      darkTheme: settings.activeTheme,
      themeMode: ThemeMode.light,
      home: _authenticated
          ? const MainScreen()
          : AuthScreen(
              onAuthenticated: () {
                setState(() {
                  _authenticated = true;
                });
              },
            ),
    );
  }
}
