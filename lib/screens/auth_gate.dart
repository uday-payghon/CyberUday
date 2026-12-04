import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../core/cyber_design_system.dart';
import '../services/auth_service.dart';
import '../services/onboarding_preference_service.dart';
import '../widgets/auth_unavailable_notice.dart';
import 'home_screen.dart';
import 'login_screen.dart';
import 'onboarding_screen.dart';

class AuthGate extends StatefulWidget {
  const AuthGate({super.key, this.watchSession});

  /// Allows an isolated Firebase app in tests. Production uses AuthService.
  final Stream<User?> Function()? watchSession;

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  late Future<bool> _onboarding;
  Stream<User?>? _session;

  @override
  void initState() {
    super.initState();
    _onboarding = OnboardingPreferenceService.instance.isComplete();
  }

  Stream<User?> _watchSession() {
    try {
      return widget.watchSession?.call() ??
          AuthService.instance.authStateChanges;
    } catch (error, stackTrace) {
      return Stream<User?>.error(error, stackTrace);
    }
  }

  void _retry() {
    setState(() {
      _onboarding = OnboardingPreferenceService.instance.isComplete();
      _session = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<bool>(
      future: _onboarding,
      builder: (context, onboardingSnapshot) {
        if (onboardingSnapshot.connectionState != ConnectionState.done) {
          return const _AuthGateLoader();
        }

        if (onboardingSnapshot.hasError) {
          return AuthUnavailableNotice(onRetry: _retry);
        }

        if (onboardingSnapshot.data != true) {
          return const OnboardingScreen();
        }

        return StreamBuilder<User?>(
          stream: _session ??= _watchSession(),
          builder: (context, snapshot) {
            // Show a themed loader while checking auth state.
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const _AuthGateLoader();
            }

            if (snapshot.hasError ||
                snapshot.connectionState == ConnectionState.done) {
              return AuthUnavailableNotice(onRetry: _retry);
            }

            // Only a real Firebase session opens the citizen workspace.
            if (snapshot.hasData && snapshot.data != null) {
              return const HomeScreen();
            }

            // Otherwise, show LoginScreen.
            return const LoginScreen();
          },
        );
      },
    );
  }
}

class _AuthGateLoader extends StatelessWidget {
  const _AuthGateLoader();

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = CyberTheme.lightTheme;
    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: Container(
        color: theme.scaffoldBackgroundColor,
        child: const Center(child: _AuthGateLoaderContent()),
      ),
    );
  }
}

class _AuthGateLoaderContent extends StatelessWidget {
  const _AuthGateLoaderContent();

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        CircularProgressIndicator(
          valueColor: AlwaysStoppedAnimation<Color>(
            theme.colorScheme.secondary,
          ),
          strokeWidth: 3,
        ),
        const SizedBox(height: 24),
        Text(
          'VERIFYING IDENTITY...',
          style: TextStyle(
            color: theme.colorScheme.secondary,
            letterSpacing: 2,
            fontSize: 12,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }
}
