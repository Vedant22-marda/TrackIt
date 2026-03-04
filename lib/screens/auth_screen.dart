import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/settings_provider.dart';

class AuthScreen extends StatefulWidget {
  final VoidCallback onAuthenticated;

  const AuthScreen({super.key, required this.onAuthenticated});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();
  String? _error;

  @override
  Widget build(BuildContext context) {
    final settings = Provider.of<SettingsProvider>(context);
    final isSetup = settings.hasLoginCredentials;

    return Scaffold(
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isSetup ? 'Welcome Back' : 'Create Login',
                  style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 6),
                Text(
                  isSetup
                      ? 'Enter your password to continue'
                      : 'Set username and password (password is your secret key)',
                ),
                const SizedBox(height: 20),
                if (!isSetup) ...[
                  TextField(
                    controller: _usernameController,
                    decoration: const InputDecoration(labelText: 'Username'),
                  ),
                  const SizedBox(height: 12),
                ] else ...[
                  Text(
                    'Username: ${settings.loginUsername ?? ''}',
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 12),
                ],
                TextField(
                  controller: _passwordController,
                  obscureText: true,
                  decoration: const InputDecoration(labelText: 'Password'),
                ),
                if (_error != null) ...[
                  const SizedBox(height: 10),
                  Text(
                    _error!,
                    style: const TextStyle(color: Colors.red),
                  ),
                ],
                const SizedBox(height: 18),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () async {
                      final password = _passwordController.text.trim();
                      if (password.isEmpty) {
                        setState(() {
                          _error = isSetup
                              ? 'Password is required.'
                              : 'Username and password are required.';
                        });
                        return;
                      }

                      if (!isSetup) {
                        final username = _usernameController.text.trim();
                        if (username.isEmpty) {
                          setState(() {
                            _error = 'Username and password are required.';
                          });
                          return;
                        }
                        await settings.saveLoginCredentials(
                          username: username,
                          password: password,
                        );
                        if (!mounted) return;
                        widget.onAuthenticated();
                        return;
                      }

                      final ok = settings.validateSecretKey(password);
                      if (!ok) {
                        setState(() {
                          _error = 'Invalid password.';
                        });
                        return;
                      }

                      widget.onAuthenticated();
                    },
                    child: Text(isSetup ? 'Login' : 'Create & Login'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
