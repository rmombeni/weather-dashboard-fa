import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'screens/home_screen.dart';
import 'theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
      statusBarBrightness: Brightness.dark,
    ),
  );

  final prefs = await SharedPreferences.getInstance();
  final saved = prefs.getString('theme');
  final initialMode = saved == 'light'
      ? ThemeMode.light
      : saved == 'dark'
      ? ThemeMode.dark
      : ThemeMode.system;

  runApp(WeatherApp(prefs: prefs, initialMode: initialMode));
}

class WeatherApp extends StatefulWidget {
  const WeatherApp({super.key, required this.prefs, required this.initialMode});

  final SharedPreferences prefs;
  final ThemeMode initialMode;

  @override
  State<WeatherApp> createState() => _WeatherAppState();
}

class _WeatherAppState extends State<WeatherApp> {
  late ThemeMode _mode;

  @override
  void initState() {
    super.initState();
    _mode = widget.initialMode;
  }

  void _setTheme(bool isDark) {
    final mode = isDark ? ThemeMode.light : ThemeMode.dark;
    setState(() => _mode = mode);
    widget.prefs.setString('theme', mode == ThemeMode.dark ? 'dark' : 'light');
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'آب و هوا',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: _mode,
      locale: const Locale('fa'),
      supportedLocales: const [Locale('fa'), Locale('en')],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      home: HomeScreen(onToggleTheme: _setTheme),
    );
  }
}
