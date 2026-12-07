import 'package:flutter/material.dart';

import '../api/api_exception.dart';
import 'api_problem.dart';

class ResourceList extends StatelessWidget {
  const ResourceList({
    required this.loading,
    required this.error,
    required this.empty,
    required this.emptyMessage,
    required this.emptyLabel,
    required this.onEmpty,
    required this.refresh,
    required this.data,
    super.key,
  });

  final bool loading;
  final ApiException? error;
  final bool empty;
  final String emptyMessage;
  final String emptyLabel;
  final VoidCallback onEmpty;
  final Future<void> Function() refresh;
  final Widget data;

  @override
  Widget build(BuildContext context) {
    if (loading) return const Center(child: CircularProgressIndicator());
    if (error case final problem?) {
      return ApiProblem(problem, onRetry: refresh);
    }
    if (empty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(emptyMessage, textAlign: TextAlign.center),
              TextButton(onPressed: onEmpty, child: Text(emptyLabel)),
            ],
          ),
        ),
      );
    }
    return RefreshIndicator(onRefresh: refresh, child: data);
  }
}
