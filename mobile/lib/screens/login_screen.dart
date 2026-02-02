import 'package:flutter/material.dart';

import '../widgets/social_button.dart';
import 'home_screen.dart';

class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key});

  static const routeName = '/login';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 16),
              Center(
                child: Image.asset(
                  'assets/logo.png',
                  width: 96,
                  height: 96,
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'Welcome to Drape',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF102A1E),
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Log in to start finding your perfect fit.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Color(0xFF5E6D63),
                ),
              ),
              const SizedBox(height: 28),
              const Text(
                'Email',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 6),
              TextField(
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(
                  hintText: 'you@drape.app',
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'Password',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 6),
              TextField(
                obscureText: true,
                decoration: const InputDecoration(
                  hintText: '••••••••',
                ),
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: () {
                  Navigator.of(context).pushReplacementNamed(
                    HomeScreen.routeName,
                  );
                },
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                  backgroundColor: const Color(0xFF1F8A57),
                  foregroundColor: Colors.white,
                ),
                child: const Text(
                  'Log In',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
              TextButton(
                onPressed: () {},
                child: const Text('Create an account'),
              ),
              const SizedBox(height: 8),
              const Divider(height: 32),
              const Text(
                'Or continue with',
                textAlign: TextAlign.center,
                style: TextStyle(color: Color(0xFF5E6D63)),
              ),
              const SizedBox(height: 16),
              SocialButton(
                label: 'Continue with Google',
                shortLabel: 'G',
                onPressed: () {},
              ),
              const SizedBox(height: 12),
              SocialButton(
                label: 'Continue with Apple',
                shortLabel: 'A',
                onPressed: () {},
              ),
              const SizedBox(height: 12),
              SocialButton(
                label: 'Continue with Facebook',
                shortLabel: 'F',
                onPressed: () {},
              ),
            ],
          ),
        ),
      ),
    );
  }
}
