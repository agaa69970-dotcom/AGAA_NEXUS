import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'core/theme/nexus_theme.dart';
import 'screens/home_screen.dart';

void main() {
  runApp(const AgaaNexusApp());
}

class AgaaNexusApp extends StatefulWidget {
  const AgaaNexusApp({super.key});

  @override
  State<AgaaNexusApp> createState() => _AgaaNexusAppState();
}

class _AgaaNexusAppState extends State<AgaaNexusApp> {
  Locale _locale = const Locale('ar');

  void _toggleLanguage() {
    setState(() {
      _locale = _locale.languageCode == 'ar'
          ? const Locale('en')
          : const Locale('ar');
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'AGAA NEXUS',
      debugShowCheckedModeBanner: false,
      theme: NexusTheme.darkTheme,
      locale: _locale,
      supportedLocales: const [
        Locale('ar'),
        Locale('en'),
      ],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      home: HomeScreen(
        currentLocale: _locale,
        onToggleLanguage: _toggleLanguage,
      ),
    );
  }
}
