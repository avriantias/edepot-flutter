import 'dart:async';

import 'package:edepot/services/storage_service.dart';
import 'package:flutter/material.dart';
import 'package:edepot/shared/theme.dart';

class SplashPage extends StatefulWidget {
  const SplashPage({super.key});

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage> {
  final storage = StorageService();
  @override
  void initState() {
    super.initState();
    _checkLoginStatus();
  }

  Future<void> _checkLoginStatus() async {
    final token = await storage.getToken();
    final role = await storage.getRole();

    if (token != null && role != null) {
      // Token dan role tersedia, arahkan sesuai
      if (role == 'user') {
        // ignore: use_build_context_synchronously
        Navigator.pushReplacementNamed(context, '/bottomnavigation');
      } else if (role == 'merchant') {
        // ignore: use_build_context_synchronously
        Navigator.pushReplacementNamed(context, '/bottomnavigationdepot');
      } else {
        // ignore: use_build_context_synchronously
        Navigator.pushReplacementNamed(context, '/home'); // fallback
      }
    } else {
      // Token tidak ada → arahkan ke login
      // ignore: use_build_context_synchronously
      Navigator.pushReplacementNamed(context, '/onboarding');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: whiteColor,
      body: Center(
        child: Container(
          width: 200,
          height: 200,
          decoration: const BoxDecoration(
            image: DecorationImage(
              image: AssetImage('assets/logo.png'),
            ),
          ),
        ),
      ),
    );
  }
}
