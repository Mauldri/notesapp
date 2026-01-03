import 'package:flutter/material.dart';
import 'package:noteds_app_5sia3/auth/login_screen.dart';
import 'package:noteds_app_5sia3/provider/theme_provider.dart';
import 'package:provider/provider.dart';

void main() {
  runApp(
    ChangeNotifierProvider(
      create: (_) => ThemeProvider(),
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
  @override
  void initState() {
    super.initState();
    // Fetch the theme preference when the app starts
    Provider.of<ThemeProvider>(context, listen: false).getTheme();
  }

  @override
  Widget build(BuildContext context) {
    // Use Consumer to rebuild the MaterialApp when the theme changes
    return Consumer<ThemeProvider>(
      builder: (context, themeProvider, child) {
        return MaterialApp(
          debugShowCheckedModeBanner: false,
          title: 'Notes App',
          theme: ThemeData(
            brightness:
                themeProvider.getIsDarkTheme ? Brightness.dark : Brightness.light,
            colorScheme: ColorScheme.fromSeed(
              seedColor: Colors.teal,
              brightness:
                  themeProvider.getIsDarkTheme ? Brightness.dark : Brightness.light,
            ),
            useMaterial3: true,
          ),
          home: const LoginScreen(),
        );
      },
    );
  }
}