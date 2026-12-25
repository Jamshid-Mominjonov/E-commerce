import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../data/models/user.dart';
import '../../providers/auth_provider.dart';
import '../widgets/common.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key, required this.user});

  final User user;

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  late final _first = TextEditingController(text: widget.user.name.firstname);
  late final _last = TextEditingController(text: widget.user.name.lastname);
  late final _username = TextEditingController(text: widget.user.username);
  late final _email = TextEditingController(text: widget.user.email);
  late final _phone = TextEditingController(text: widget.user.phone);
  late final _city = TextEditingController(text: widget.user.address?.city);
  late final _street = TextEditingController(text: widget.user.address?.street);
  late final _number = TextEditingController(
    text: '${widget.user.address?.number ?? ''}',
  );
  late final _zip = TextEditingController(text: widget.user.address?.zipcode);
  bool _saving = false;

  List<TextEditingController> get _controllers => [
    _first,
    _last,
    _username,
    _email,
    _phone,
    _city,
    _street,
    _number,
    _zip,
  ];

  @override
  void dispose() {
    for (final c in _controllers) {
      c.dispose();
    }
    super.dispose();
  }

  String? _required(String? v) =>
      (v ?? '').trim().isEmpty ? 'Required field' : null;

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    final user = widget.user;
    final updated = user.copyWith(
      username: _username.text.trim(),
      email: _email.text.trim(),
      phone: _phone.text.trim(),
      name: Name(firstname: _first.text.trim(), lastname: _last.text.trim()),
      address: (user.address ?? const Address()).copyWith(
        city: _city.text.trim(),
        street: _street.text.trim(),
        number: int.tryParse(_number.text.trim()) ?? 0,
        zipcode: _zip.text.trim(),
      ),
    );
    try {
      await context.read<AuthProvider>().updateProfile(updated);
      if (!mounted) return;
      showMessage(context, 'Profile updated (PUT /users/${user.id})');
      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;
      setState(() => _saving = false);
      showMessage(context, 'Error: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: backAppBar(context),
      body: Form(
        key: _formKey,
        child: ListView(
          children: [
            const ScreenTitle('Edit Profile'),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: TextFormField(
                          controller: _first,
                          decoration: const InputDecoration(
                            labelText: 'First name',
                          ),
                          validator: _required,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: TextFormField(
                          controller: _last,
                          decoration: const InputDecoration(
                            labelText: 'Last name',
                          ),
                        ),
                      ),
                    ],
                  ),
                  TextFormField(
                    controller: _username,
                    decoration: const InputDecoration(labelText: 'Username'),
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
                    controller: _phone,
                    keyboardType: TextInputType.phone,
                    decoration: const InputDecoration(labelText: 'Phone'),
                  ),
                  TextFormField(
                    controller: _city,
                    decoration: const InputDecoration(labelText: 'City'),
                  ),
                  Row(
                    children: [
                      Expanded(
                        flex: 3,
                        child: TextFormField(
                          controller: _street,
                          decoration: const InputDecoration(
                            labelText: 'Street',
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: TextFormField(
                          controller: _number,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(labelText: 'No.'),
                        ),
                      ),
                    ],
                  ),
                  TextFormField(
                    controller: _zip,
                    decoration: const InputDecoration(labelText: 'Zipcode'),
                  ),
                  const SizedBox(height: 32),
                  FilledButton(
                    onPressed: _saving ? null : _save,
                    child: const Text('Save changes'),
                  ),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
