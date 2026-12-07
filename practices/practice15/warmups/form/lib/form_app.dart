import 'package:flutter/material.dart';

import 'validation.dart';

class FormWarmup extends StatelessWidget {
  const FormWarmup({super.key});

  @override
  Widget build(BuildContext context) =>
      const MaterialApp(home: ContactFormScreen());
}

class ContactFormScreen extends StatefulWidget {
  const ContactFormScreen({super.key});

  @override
  State<ContactFormScreen> createState() => _ContactFormScreenState();
}

class _ContactFormScreenState extends State<ContactFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    super.dispose();
  }

  void _submit() {
    if (_formKey.currentState?.validate() != true) return;
    final name = _name.text.trim();
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text('Saved contact: $name')));
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Contact form')),
    body: Form(
      key: _formKey,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          TextFormField(
            controller: _name,
            decoration: const InputDecoration(labelText: 'Name'),
            validator: validateName,
          ),
          TextFormField(
            controller: _email,
            decoration: const InputDecoration(labelText: 'Email'),
            keyboardType: TextInputType.emailAddress,
            validator: validateEmail,
          ),
          const SizedBox(height: 16),
          FilledButton(onPressed: _submit, child: const Text('Save contact')),
        ],
      ),
    ),
  );
}
