import 'package:flutter/material.dart';

import '../config/theme.dart';
import '../models/activity_item.dart';
import '../utils/formatters.dart';

class ActivityTile extends StatelessWidget {
  const ActivityTile({super.key, required this.item});

  final ActivityItem item;

  @override
  Widget build(BuildContext context) {
    final isAnalysis = item.type == ActivityType.analysis;

    return ListTile(
      leading: CircleAvatar(
        backgroundColor: AppColors.primary.withValues(alpha: 0.18),
        child: Icon(
          isAnalysis ? Icons.description_outlined : Icons.mic_none,
          color: AppColors.primaryLight,
        ),
      ),
      title: Text(item.title, maxLines: 1, overflow: TextOverflow.ellipsis),
      subtitle: Text(
        item.subtitle,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(color: AppColors.textSecondary),
      ),
      trailing: item.date == null
          ? null
          : Text(
              formatDate(item.date!),
              style: const TextStyle(
                fontSize: 12,
                color: AppColors.textSecondary,
              ),
            ),
    );
  }
}
