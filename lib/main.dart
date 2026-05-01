import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'screens/main_navigation.dart';
import 'viewmodels/memory_viewmodel.dart';
import 'viewmodels/chat_viewmodel.dart';
import 'viewmodels/theme_viewmodel.dart';
import 'services/intent_service.dart';
import 'theme/app_theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  // Set system UI overlay style for dark premium feel
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
      systemNavigationBarColor: Colors.transparent,
      systemNavigationBarIconBrightness: Brightness.light,
    ),
  );

  // Enable edge-to-edge display
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);

  runApp(const MemoryAIApp());
}

class MemoryAIApp extends StatefulWidget {
  const MemoryAIApp({super.key});

  @override
  State<MemoryAIApp> createState() => _MemoryAIAppState();
}

class _MemoryAIAppState extends State<MemoryAIApp> {
  @override
  void initState() {
    super.initState();
    IntentService().initialize();
  }

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => MemoryViewModel()),
        ChangeNotifierProvider(create: (_) => ChatViewModel()),
        ChangeNotifierProvider(create: (_) => ThemeViewModel()),
      ],
      child: Consumer<ThemeViewModel>(
        builder: (context, themeVM, child) {
          return MaterialApp(
            navigatorKey: IntentService().navigatorKey,
            title: 'Memory AI',
            debugShowCheckedModeBanner: false,
            themeMode: themeVM.themeMode,
            theme: AppTheme.lightTheme(),
            darkTheme: AppTheme.darkTheme(),
            home: const MainNavigation(),
          );
        },
      ),
    );
  }
}
