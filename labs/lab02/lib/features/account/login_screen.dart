import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'session_model.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  // Ключ даёт доступ к состоянию формы и её методу validate().
  final _form = GlobalKey<FormState>();
  // Контроллеры хранят текст, который пользователь ввёл в поля.
  final _email = TextEditingController();
  final _password = TextEditingController();

  Future<void> _signIn() async {
    // validate() запускает проверку обоих полей и показывает ошибки под ними.
    if (_form.currentState?.validate() != true) return;
    // Передаём вход модели. В демо она записывает локальный токен.
    await context.read<SessionModel>().signIn();
  }

  @override
  void dispose() {
    // Освобождаем оба контроллера после закрытия экрана.
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // После notifyListeners() экран перечитывает состояние входа и ошибку.
    final session = context.watch<SessionModel>();
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 460),
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Form(
                key: _form,
                // Проверка поля появляется после взаимодействия с формой.
                autovalidateMode: AutovalidateMode.onUserInteraction,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Icon(Icons.auto_stories_outlined, size: 64),
                    const SizedBox(height: 12),
                    Text(
                      'Reading Tracker',
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.headlineMedium,
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Use any valid email and a password of at least 8 characters for this demo.',
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 24),
                    ..._fields(session.busy),
                    // Показываем сообщение модели, например при сбое хранилища.
                    if (session.error case final error?)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: Text(
                          error,
                          style: TextStyle(
                            color: Theme.of(context).colorScheme.error,
                          ),
                        ),
                      ),
                    // Во время входа кнопка блокируется и показывает загрузку.
                    FilledButton(
                      onPressed: session.busy ? null : _signIn,
                      child: session.busy
                          ? const SizedBox.square(
                              dimension: 18,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Text('Sign in'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  List<Widget> _fields(bool busy) => [
    TextFormField(
      controller: _email,
      enabled: !busy,
      keyboardType: TextInputType.emailAddress,
      textInputAction: TextInputAction.next,
      decoration: const InputDecoration(labelText: 'Email'),
      validator: (value) {
        // Проверяем две непустые части адреса и точку в домене.
        final parts = (value ?? '').trim().split('@');
        return parts.length == 2 &&
                parts.every((part) => part.isNotEmpty) &&
                parts.last.contains('.')
            ? null
            : 'Enter a valid email.';
      },
    ),
    const SizedBox(height: 12),
    TextFormField(
      controller: _password,
      enabled: !busy,
      // Пароль скрыт, а кнопка Done на клавиатуре запускает ту же проверку.
      obscureText: true,
      textInputAction: TextInputAction.done,
      onFieldSubmitted: (_) => _signIn(),
      decoration: const InputDecoration(labelText: 'Password'),
      // null означает успешную проверку. Иначе форма покажет сообщение.
      validator: (value) =>
          (value?.length ?? 0) >= 8 ? null : 'Enter at least 8 characters.',
    ),
    const SizedBox(height: 16),
  ];
}
