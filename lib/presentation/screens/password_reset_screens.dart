import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../data/models/user.dart';
import '../../providers/auth_provider.dart';
import '../widgets/common.dart';

const _title = TextStyle(
  fontSize: 26,
  fontWeight: FontWeight.w600,
  color: AppColors.indigo,
);
const _body = TextStyle(color: AppColors.textDark, height: 1.4);

class _PeachPage extends StatelessWidget {
  const _PeachPage({required this.children, this.blobs = false});

  final List<Widget> children;
  final bool blobs;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.peach,
      appBar: backAppBar(context, background: AppColors.peach),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(28),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (blobs)
                  const SizedBox(
                    height: 90,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        Positioned(
                          left: 110,
                          child: Blob(
                            color: Color(0xFFFBD8C4),
                            width: 60,
                            height: 70,
                          ),
                        ),
                        Positioned(
                          left: 130,
                          child: Blob(
                            color: AppColors.orange,
                            width: 60,
                            height: 70,
                            angle: 0.4,
                          ),
                        ),
                        Positioned(
                          left: 165,
                          top: 20,
                          child: Blob(
                            color: AppColors.yellow,
                            width: 50,
                            height: 45,
                            angle: -0.6,
                          ),
                        ),
                      ],
                    ),
                  ),
                ...children,
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class PasswordResetScreen extends StatefulWidget {
  const PasswordResetScreen({super.key, this.initialEmail = ''});

  final String initialEmail;

  @override
  State<PasswordResetScreen> createState() => _PasswordResetScreenState();
}

class _PasswordResetScreenState extends State<PasswordResetScreen> {
  final _formKey = GlobalKey<FormState>();
  late final _email = TextEditingController(text: widget.initialEmail);
  bool _loading = false;
  String? _error;

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final user = await context.read<AuthProvider>().findByEmail(_email.text);
      if (!mounted) return;
      if (user == null) {
        setState(() => _error = 'No account found with this email');
        return;
      }
      Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => InstructionsSentScreen(user: user),
        ),
      );
    } catch (e) {
      if (mounted) setState(() => _error = '$e');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return _PeachPage(
      children: [
        const Text('Password Reset', textAlign: TextAlign.center, style: _title),
        const SizedBox(height: 12),
        const Text(
          "Enter your email address. We'll send a link to reset your "
          'password.',
          textAlign: TextAlign.center,
          style: _body,
        ),
        const SizedBox(height: 24),
        Form(
          key: _formKey,
          child: TextFormField(
            controller: _email,
            keyboardType: TextInputType.emailAddress,
            decoration: InputDecoration(labelText: 'Email', errorText: _error),
            validator: (v) => RegExp(r'^\S+@\S+\.\S+$').hasMatch(v ?? '')
                ? null
                : 'Enter a valid email',
          ),
        ),
        const SizedBox(height: 8),
        const Text(
          'Demo email: john@gmail.com',
          style: TextStyle(color: AppColors.textGrey, fontSize: 12),
        ),
        const SizedBox(height: 24),
        FilledButton(
          onPressed: _loading ? null : _send,
          child: const Text('Send'),
        ),
      ],
    );
  }
}

class InstructionsSentScreen extends StatelessWidget {
  const InstructionsSentScreen({super.key, required this.user});

  final User user;

  @override
  Widget build(BuildContext context) {
    return _PeachPage(
      blobs: true,
      children: [
        const SizedBox(height: 16),
        const Text(
          'Instructions sent!',
          textAlign: TextAlign.center,
          style: _title,
        ),
        const SizedBox(height: 12),
        Text(
          'Check your inbox (${user.email}) and follow the instructions to '
          'reset your password.',
          textAlign: TextAlign.center,
          style: _body,
        ),
        const SizedBox(height: 24),
        FilledButton(
          onPressed: () => Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => ResetEmailScreen(user: user),
            ),
          ),
          child: const Text('Go to Email'),
        ),
      ],
    );
  }
}

class ResetEmailScreen extends StatelessWidget {
  const ResetEmailScreen({super.key, required this.user});

  final User user;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        actions: const [
          Icon(Icons.archive_outlined),
          SizedBox(width: 16),
          Icon(Icons.delete_outline),
          SizedBox(width: 16),
          Icon(Icons.mail_outline),
          SizedBox(width: 16),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Row(
            children: [
              const Text('Recover account', style: TextStyle(fontSize: 18)),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: AppColors.line,
                  borderRadius: BorderRadius.circular(4),
                ),
                child: const Text('Inbox', style: TextStyle(fontSize: 11)),
              ),
            ],
          ),
          const SizedBox(height: 16),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const CircleAvatar(
              backgroundColor: AppColors.orange,
              foregroundColor: Colors.white,
              child: Text('S'),
            ),
            title: const Text('Shopin'),
            subtitle: Text('to ${user.email}'),
          ),
          const SizedBox(height: 16),
          Text(
            'Reset your Shopin password',
            style: theme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 16),
          Text('Hi ${user.fullName},'),
          const SizedBox(height: 12),
          const Text(
            "We've received a request to reset your password.\n\n"
            'Click the button below to set up a new password.\n\n'
            'This link will expire in 1 hour.',
          ),
          const SizedBox(height: 24),
          Align(
            alignment: Alignment.centerLeft,
            child: SizedBox(
              width: 180,
              child: FilledButton(
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => NewPasswordScreen(user: user),
                  ),
                ),
                child: const Text('Reset Password'),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class NewPasswordScreen extends StatefulWidget {
  const NewPasswordScreen({super.key, required this.user});

  final User user;

  @override
  State<NewPasswordScreen> createState() => _NewPasswordScreenState();
}

class _NewPasswordScreenState extends State<NewPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _password = TextEditingController();
  final _confirm = TextEditingController();
  bool _saving = false;

  @override
  void dispose() {
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    try {
      await context.read<AuthProvider>().resetPassword(
        widget.user.id,
        _password.text,
      );
      if (!mounted) return;
      Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => PasswordSavedScreen(user: widget.user),
        ),
      );
    } catch (e) {
      if (mounted) showMessage(context, '$e');
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return _PeachPage(
      children: [
        const Text('New Password', style: _title),
        const SizedBox(height: 24),
        Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                controller: _password,
                obscureText: true,
                decoration: const InputDecoration(labelText: 'New Password'),
                validator: (v) =>
                    (v ?? '').length < 6 ? 'At least 6 characters' : null,
              ),
              TextFormField(
                controller: _confirm,
                obscureText: true,
                decoration: const InputDecoration(
                  labelText: 'Confirm Password',
                ),
                validator: (v) =>
                    v != _password.text ? 'Passwords do not match' : null,
              ),
            ],
          ),
        ),
        const SizedBox(height: 32),
        FilledButton(
          onPressed: _saving ? null : _save,
          child: const Text('Save'),
        ),
      ],
    );
  }
}

class PasswordSavedScreen extends StatelessWidget {
  const PasswordSavedScreen({super.key, required this.user});

  final User user;

  @override
  Widget build(BuildContext context) {
    return _PeachPage(
      children: [
        const Text('New Password', textAlign: TextAlign.center, style: _title),
        const SizedBox(height: 12),
        const Text(
          'You successfully reset your password (PATCH /users/{id}).\n'
          'FakeStoreAPI does not store it, so sign in with the demo '
          'password.',
          textAlign: TextAlign.center,
          style: _body,
        ),
        const SizedBox(height: 24),
        FilledButton(
          onPressed: () => Navigator.of(
            context,
          ).popUntil((route) => route.settings.name == 'login' || route.isFirst),
          child: const Text('Sign in'),
        ),
      ],
    );
  }
}
