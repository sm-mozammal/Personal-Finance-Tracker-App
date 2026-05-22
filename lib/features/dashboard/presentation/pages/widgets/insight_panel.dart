import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:spendarc/config/theme/app_theme.dart';
import 'package:spendarc/shared/widgets/app_card.dart';
import 'package:spendarc/shared/widgets/section_header.dart';


class InsightPanel extends StatelessWidget {
  const InsightPanel({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionHeader(
            title: 'Smart tips',
            actionLabel: 'Refresh',
            onAction: () => HapticFeedback.selectionClick(),
          ),
          const SizedBox(height: AppSpacing.md),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Cut 12% on delivery fees',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 8),
                Text(
                  'Batch orders into one slot to reduce delivery charges.',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}


