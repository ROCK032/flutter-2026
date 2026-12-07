String? validateName(String? value) =>
    (value ?? '').trim().length < 2 ? 'Enter at least two characters' : null;

// This is a small input-format check, not proof that an address exists.
String? validateEmail(String? value) {
  final email = (value ?? '').trim();
  return RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email)
      ? null
      : 'Enter a valid email';
}
