import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../core/di/injection_container.dart';
import '../../domain/repositories/user_repository.dart';
import '../../core/constants/app_constants.dart';
import '../auth/login_screen.dart';
import '../buyer/home_screen.dart';
import '../admin/admin_dashboard.dart';

class AuthWrapper extends StatelessWidget {
  const AuthWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(
              child: CircularProgressIndicator(),
            ),
          );
        }

        if (snapshot.hasData && snapshot.data != null) {
          return FutureBuilder(
            future: sl<UserRepository>().getUserById(snapshot.data!.uid),
            builder: (context, userSnapshot) {
              if (userSnapshot.connectionState == ConnectionState.waiting) {
                return const Scaffold(
                  body: Center(
                    child: CircularProgressIndicator(),
                  ),
                );
              }

              return userSnapshot.data?.fold(
                    (failure) => const LoginScreen(),
                    (user) {
                  if (user.role == AppConstants.adminRole) {
                    return const AdminDashboard();
                  }
                  return const HomeScreen();
                },
              ) ??
                  const LoginScreen();
            },
          );
        }

        return const LoginScreen();
      },
    );
  }
}
