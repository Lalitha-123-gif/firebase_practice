// Decides which screen to show: Login or Home

import 'package:firebase_practice/src/login_screens/presentation/login_screen.dart';
import 'package:firebase_practice/src/login_screens/provider/auth_provider.dart';
import 'package:firebase_practice/src/notes/presentation/notes_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class AuthGate extends ConsumerWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authStateProvider);
    return authState.when(
      loading: () =>
          const Scaffold(body: Center(child: CircularProgressIndicator())),
      error: (e, _) => Scaffold(body: Center(child: Text('Error: $e'))),
      data: (user) => user == null ? const LoginScreen() : const NotesScreen(),
    );
  }
}
