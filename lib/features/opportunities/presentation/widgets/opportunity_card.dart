import 'package:flutter/material.dart';

import '../../domain/entities/opportunity.dart';

/// Reusable card rendering a single opportunity with save + share actions.
class OpportunityCard extends StatelessWidget {
  const OpportunityCard({
    super.key,
    required this.opportunity,
    required this.isSaved,
    required this.onToggleSave,
    required this.onShare,
    this.onApply,
  });

  final Opportunity opportunity;
  final bool isSaved;
  final VoidCallback onToggleSave;
  final VoidCallback onShare;
  final VoidCallback? onApply;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final deadline = opportunity.deadline;
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(opportunity.title,
                      style: theme.textTheme.titleMedium),
                ),
                IconButton(
                  tooltip: isSaved ? 'Unsave' : 'Save',
                  icon: Icon(isSaved ? Icons.bookmark : Icons.bookmark_border),
                  onPressed: onToggleSave,
                ),
                IconButton(
                  tooltip: 'Share',
                  icon: const Icon(Icons.share_outlined),
                  onPressed: onShare,
                ),
              ],
            ),
            Text(opportunity.organizer, style: theme.textTheme.bodySmall),
            const SizedBox(height: 8),
            Text(
              opportunity.description,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodyMedium,
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                if (deadline != null)
                  Chip(
                    avatar: const Icon(Icons.event_outlined, size: 16),
                    label: Text(
                      '${deadline.year}-${deadline.month.toString().padLeft(2, '0')}-${deadline.day.toString().padLeft(2, '0')}',
                    ),
                  ),
                const Spacer(),
                if (opportunity.applyLink != null)
                  FilledButton.tonal(
                    onPressed: onApply,
                    child: const Text('Apply'),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
