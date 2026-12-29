import 'dart:io' show Platform;

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:kltheguide/features/auth/auth_view_model.dart';
import 'package:provider/provider.dart';

/// TEMPORARY: a bare page to exercise [AuthViewModel] against the live
/// backend. Delete once the real sign-in screens exist.
///
/// Open with `Navigator.pushNamed(context, '/auth-debug')` (debug builds).
class AuthDebugPage extends StatefulWidget {
  const AuthDebugPage({super.key});

  @override
  State<AuthDebugPage> createState() => _AuthDebugPageState();
}

class _AuthDebugPageState extends State<AuthDebugPage> {
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _displayName = TextEditingController();

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    _displayName.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<AuthViewModel>();
    final member = vm.member;
    final busy = vm.isLoading;

    return Scaffold(
      appBar: AppBar(title: const Text('Auth debug')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text('Status: ${vm.status.name}'
              '${busy ? '  (loading…)' : ''}'),
          Text('Show profile prompt: ${vm.showProfilePrompt}'),
          if (member != null)
            Text('Member: ${member.displayName} <${member.email}>\n'
                'initials=${member.initials} first=${member.firstName}\n'
                'profileCompleted=${member.profileCompleted} '
                'age=${member.ageGroup} ${member.country}/${member.state}\n'
                'interests=${member.interests.join(', ')} '
                'newsletter=${member.newsletterOptIn} '
                'news=${member.hasNewNews}'),
          if (vm.errorMessage != null)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Text(
                vm.errorMessage!,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ),
          const Divider(),
          TextField(
            controller: _email,
            decoration: const InputDecoration(labelText: 'Email'),
            keyboardType: TextInputType.emailAddress,
          ),
          TextField(
            controller: _password,
            decoration: const InputDecoration(labelText: 'Password'),
            obscureText: true,
          ),
          TextField(
            controller: _displayName,
            decoration:
                const InputDecoration(labelText: 'Display name (register)'),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              ElevatedButton(
                onPressed: busy
                    ? null
                    : () => vm.register(
                          email: _email.text,
                          password: _password.text,
                          displayName: _displayName.text,
                        ),
                child: const Text('Register'),
              ),
              ElevatedButton(
                onPressed: busy
                    ? null
                    : () => vm.login(
                          email: _email.text,
                          password: _password.text,
                        ),
                child: const Text('Login'),
              ),
              ElevatedButton(
                onPressed: busy ? null : vm.loginWithGoogle,
                child: const Text('Google'),
              ),
              if (!kIsWeb && Platform.isIOS)
                ElevatedButton(
                  onPressed: busy ? null : vm.loginWithApple,
                  child: const Text('Apple'),
                ),
              OutlinedButton(
                onPressed: busy ? null : vm.refreshMember,
                child: const Text('Me'),
              ),
              OutlinedButton(
                onPressed: busy || member == null
                    ? null
                    : () => vm.updateProfile(
                          displayName: member.displayName,
                          ageGroup: member.ageGroup,
                          country: member.country,
                          state: member.state,
                          interests: member.interests,
                          newsletter: member.newsletterOptIn,
                        ),
                child: const Text('Re-save profile'),
              ),
              OutlinedButton(
                onPressed: busy ? null : vm.continueAsGuest,
                child: const Text('Continue as guest'),
              ),
              OutlinedButton(
                onPressed: busy ? null : vm.logout,
                child: const Text('Logout'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
