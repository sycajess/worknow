import 'package:flutter/material.dart';

class AppLoadingState extends StatelessWidget {
  const AppLoadingState({super.key, this.message});

  final String? message;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const CircularProgressIndicator(),
          if (message != null) ...[
            const SizedBox(height: 10),
            Text(message!),
          ],
        ],
      ),
    );
  }
}

class AppEmptyState extends StatelessWidget {
  const AppEmptyState({
    required this.message,
    super.key,
    this.secondaryMessage,
    this.retryLabel = 'Retry',
    this.actionIcon,
    this.onRetry,
  });

  final String message;
  final String? secondaryMessage;
  final String retryLabel;
  final IconData? actionIcon;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(message, textAlign: TextAlign.center),
          if (secondaryMessage != null && secondaryMessage!.trim().isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              secondaryMessage!.trim(),
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context)
                        .colorScheme
                        .onSurface
                        .withValues(alpha: 0.55),
                  ),
            ),
          ],
          if (onRetry != null) ...[
            const SizedBox(height: 12),
            if (actionIcon != null)
              OutlinedButton.icon(
                onPressed: onRetry,
                icon: Icon(actionIcon, size: 18),
                label: Text(retryLabel),
              )
            else
              TextButton(onPressed: onRetry, child: Text(retryLabel)),
          ],
        ],
      ),
    );
  }
}

class AppErrorState extends StatelessWidget {
  const AppErrorState({
    required this.message,
    super.key,
    this.onRetry,
    this.retryLabel = 'Retry',
    this.actionIcon,
    this.iconOnlyRetry = false,
  });

  final String message;
  final VoidCallback? onRetry;
  final String retryLabel;
  final IconData? actionIcon;
  final bool iconOnlyRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(message, textAlign: TextAlign.center),
          if (onRetry != null) ...[
            const SizedBox(height: 12),
            if (iconOnlyRetry && actionIcon != null)
              IconButton.filledTonal(
                onPressed: onRetry,
                icon: Icon(actionIcon, size: 22),
                tooltip: retryLabel,
              )
            else if (actionIcon != null)
              OutlinedButton.icon(
                onPressed: onRetry,
                icon: Icon(actionIcon, size: 18),
                label: Text(retryLabel),
              )
            else
              OutlinedButton(onPressed: onRetry, child: Text(retryLabel)),
          ],
        ],
      ),
    );
  }
}


