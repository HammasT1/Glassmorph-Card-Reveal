import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'core/theme/app_fonts.dart';
import 'features/card_reveal/data/repos/glass_card_repo_impl.dart';
import 'features/card_reveal/presentation/bloc/card_cubit.dart';
import 'features/card_reveal/presentation/pages/glass_card_page.dart';

void main() {
  AppFonts.registerLicenses();
  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  ThemeMode _mode = ThemeMode.dark;

  void _toggleTheme() {
    setState(() {
      _mode = _mode == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: "Glass Morph Card Reveal",
      debugShowCheckedModeBanner: false,
      themeMode: _mode,
      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.light,
        fontFamily: AppFonts.body,
        colorSchemeSeed: const Color(0xFF7C83FD),
        scaffoldBackgroundColor: const Color(0xFFF7F8FB),
      ),
      darkTheme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        fontFamily: AppFonts.body,
        colorSchemeSeed: const Color(0xFF7C83FD),
        scaffoldBackgroundColor: Colors.black,
      ),
      home: BlocProvider(
        create: (context) => CardCubit(GlassCardRepoImpl())..loadCards(),
        child: GlassCardPage(
          isDark: _mode == ThemeMode.dark,
          onToggleTheme: _toggleTheme,
        ),
      ),
    );
  }
}
