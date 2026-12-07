import 'package:flutter/material.dart';

import '../../../core/api/api_exception.dart';

class UsersErrorView extends StatelessWidget {
  const UsersErrorView({super.key, required this.error, required this.onRetry});

  final ApiException error;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final (message, canRetry) = switch (error) {
      NoConnectionException() => ('No connection', true),
      ServerException(status: final status) => (
        'Server error ($status). Please try again.',
        true,
      ),
      NotFoundException() => ('Users not found.', false),
      UnauthorizedException() => ('Sign-in required.', false),
      BadResponseException() => ('Unexpected response from the server.', false),
    };

    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(message),
          if (error is NoConnectionException)
            const Text('Check your internet connection.'),
          if (canRetry) ...[
            const SizedBox(height: 12),
            FilledButton(onPressed: onRetry, child: const Text('Retry')),
          ],
        ],
      ),
    );
  }
}
