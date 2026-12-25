import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../data/models/user.dart';
import '../../providers/auth_provider.dart';
import '../widgets/common.dart';

class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key});

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _username = TextEditingController();
  final _password = TextEditingController();
  bool _saving = false;

  @override
  void dispose() {
    for (final c in [_name, _email, _username, _password]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    final parts = _name.text.trim().split(RegExp(r'\s+'));
    final user = User(
      id: 0,
      email: _email.text.trim(),
      username: _username.text.trim(),
      password: _password.text,
      name: Name(
        firstname: parts.first,
        lastname: parts.length > 1 ? parts.sublist(1).join(' ') : '',
      ),
    );
    try {
      final id = await context.read<AuthProvider>().register(user);
      if (!mounted) return;
      await Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => AccountCreatedScreen(name: parts.first, id: id),
        ),
      );
      if (mounted) Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;
      setState(() => _saving = false);
      showMessage(context, '$e');
    }
  }

  String? _required(String? v) =>
      (v ?? '').trim().isEmpty ? 'Required field' : null;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.peach,
      appBar: backAppBar(context, background: AppColors.peach),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(28, 24, 28, 28),
          children: [
            const Text(
              'Sign up',
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.w600,
                color: AppColors.indigo,
              ),
            ),
            const SizedBox(height: 24),
            TextFormField(
              controller: _name,
              decoration: const InputDecoration(labelText: 'Full name'),
              validator: _required,
            ),
            TextFormField(
              controller: _email,
              keyboardType: TextInputType.emailAddress,
              decoration: const InputDecoration(labelText: 'Email'),
              validator: (v) => RegExp(r'^\S+@\S+\.\S+$').hasMatch(v ?? '')
                  ? null
                  : 'Enter a valid email',
            ),
            TextFormField(
              controller: _username,
              decoration: const InputDecoration(labelText: 'Username'),
              validator: _required,
            ),
            TextFormField(
              controller: _password,
              obscureText: true,
              decoration: const InputDecoration(labelText: 'Password'),
              validator: (v) =>
                  (v ?? '').length < 6 ? 'At least 6 characters' : null,
            ),
            const SizedBox(height: 32),
            FilledButton(
              onPressed: _saving ? null : _submit,
              child: const Text('Sign up'),
            ),
          ],
        ),
      ),
    );
  }
}

class AccountCreatedScreen extends StatelessWidget {
  const AccountCreatedScreen({super.key, required this.name, required this.id});

  final String name;
  final int id;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.peach,
      body: Stack(
        children: [
          const Positioned(
            top: -30,
            right: -40,
            child: Blob(color: AppColors.orange, width: 140, height: 170),
          ),
          const Positioned(
            bottom: 140,
            right: -60,
            child: Blob(color: AppColors.yellow, width: 150, height: 130),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(28),
              child: Column(
                children: [
                  const Spacer(),
                  const Text(
                    'Congratulations',
                    style: TextStyle(fontSize: 26, color: AppColors.indigo),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    '$name, your account has been created (POST /users → id '
                    '$id).\nFakeStoreAPI does not store new users, so sign in '
                    'with the demo account.',
                    textAlign: TextAlign.center,
                  ),
                  const Spacer(),
                  FilledButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Sign in'),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
