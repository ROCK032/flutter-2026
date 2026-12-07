import 'package:flutter/material.dart';

import '../api/api_exception.dart';

String apiMessage(ApiException error) => switch (error) {
  NoConnectionException() => 'You are offline. Check your connection.',
  UnauthorizedException() => 'Your session ended. Sign in to continue.',
  NotFoundException() => 'This item is gone. Go back and refresh the list.',
  ServerException(:final status) => 'Server error ($status). Try again.',
  RequestException(:final status) =>
    'The server rejected the request ($status).',
  BadResponseException() => 'The server returned unreadable data.',
  BackendConfigurationException() => 'Set SHELF_URL to connect your shelf.',
};

class ApiProblem extends StatelessWidget {
  const ApiProblem(this.error, {required this.onRetry, super.key});
  final ApiException error;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(apiMessage(error), textAlign: TextAlign.center),
          const SizedBox(height: 12),
          OutlinedButton(onPressed: onRetry, child: const Text('Retry')),
        ],
      ),
    ),
  );
}
