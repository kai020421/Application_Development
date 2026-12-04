import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../bloc/auth_bloc.dart';

class AuthPage extends StatefulWidget {
  const AuthPage({super.key});
  @override
  State<AuthPage> createState() => _AuthPageState();
}

class _AuthPageState extends State<AuthPage> {
  final _email = TextEditingController();
  final _pass = TextEditingController();
  bool _signUp = false;

  @override
  void dispose() {
    _email.dispose();
    _pass.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_signUp ? 'Sign Up' : 'Log In')),
      body: BlocBuilder<AuthBloc, AuthState>(
        builder: (context, s) => Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              TextField(controller: _email, decoration: const InputDecoration(labelText: 'Email')),
              const SizedBox(height: 12),
              TextField(controller: _pass, obscureText: true, decoration: const InputDecoration(labelText: 'Password')),
              if (s.error != null) ...[
                const SizedBox(height: 8),
                Text(s.error!, style: TextStyle(color: Theme.of(context).colorScheme.error)),
              ],
              const SizedBox(height: 16),
              FilledButton(
                onPressed: s.busy
                    ? null
                    : () => context.read<AuthBloc>().add(
                          AuthSubmitted(email: _email.text, password: _pass.text, isSignUp: _signUp),
                        ),
                child: Text(_signUp ? 'Create Account' : 'Log In'),
              ),
              TextButton(
                onPressed: () => setState(() => _signUp = !_signUp),
                child: Text(_signUp ? 'Have an account? Log in' : 'Need an account? Sign up'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}