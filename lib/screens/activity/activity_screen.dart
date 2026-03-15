import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_strings.dart';
import '../../providers/user_provider.dart';

/// شاشة سجل النشاط
class ActivityScreen extends ConsumerStatefulWidget {
  const ActivityScreen({super.key});

  @override
  ConsumerState<ActivityScreen> createState() => _ActivityScreenState();
}

class _ActivityScreenState extends ConsumerState<ActivityScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() => ref.read(activityProvider.notifier).loadActivity());
  }

  @override
  Widget build(BuildContext context) {
    final activityState = ref.watch(activityProvider);

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: AppColors.darkGradient),
        child: SafeArea(
          child: Column(
            children: [
              // العنوان
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
                child: Row(
                  children: [
                    const Icon(Icons.timeline, color: AppColors.gold),
                    const SizedBox(width: 12),
                    Text(
                      AppStrings.activityLog,
                      style:
                          Theme.of(context).textTheme.headlineMedium?.copyWith(
                                color: AppColors.gold,
                              ),
                    ),
                  ],
                ),
              ),

              // القائمة
              Expanded(
                child: activityState.isLoading
                    ? const Center(
                        child: CircularProgressIndicator(color: AppColors.gold),
                      )
                    : activityState.activities.isEmpty
                        ? _buildEmptyState()
                        : _buildActivityList(activityState),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.timeline,
            size: 80,
            color: AppColors.textMuted.withValues(alpha: 0.3),
          ),
          const SizedBox(height: 16),
          Text(
            AppStrings.noActivity,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: AppColors.textMuted,
                ),
          ),
        ],
      ),
    ).animate().fadeIn(duration: 500.ms);
  }

  Widget _buildActivityList(ActivityState activityState) {
    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      itemCount: activityState.activities.length,
      itemBuilder: (context, index) {
        final activity = activityState.activities[index];
        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          decoration: BoxDecoration(
            color: AppColors.backgroundCard,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.surfaceDark),
          ),
          child: ListTile(
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
            leading: Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: _getActionColor(activity.action).withValues(alpha: 0.15),
              ),
              child: Icon(
                _getActionIcon(activity.action),
                color: _getActionColor(activity.action),
              ),
            ),
            title: Text(
              activity.actionText,
              style: const TextStyle(
                color: AppColors.textPrimary,
                fontWeight: FontWeight.w600,
              ),
            ),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (activity.userName != null) ...[
                  const SizedBox(height: 4),
                  Text(
                    activity.userName!,
                    style: const TextStyle(
                      color: AppColors.gold,
                      fontSize: 12,
                    ),
                  ),
                ],
                if (activity.adPrompt != null) ...[
                  const SizedBox(height: 2),
                  Text(
                    activity.adPrompt!,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: AppColors.textMuted,
                      fontSize: 11,
                    ),
                  ),
                ],
              ],
            ),
            trailing: Text(
              _formatTime(activity.createdAt),
              style: const TextStyle(
                color: AppColors.textMuted,
                fontSize: 11,
              ),
            ),
          ),
        )
            .animate()
            .fadeIn(delay: (100 * index).ms, duration: 400.ms)
            .slideX(begin: 0.05);
      },
    );
  }

  IconData _getActionIcon(String action) {
    switch (action) {
      case 'created':
        return Icons.add_circle_outline;
      case 'downloaded':
        return Icons.download;
      case 'shared':
        return Icons.share;
      default:
        return Icons.info_outline;
    }
  }

  Color _getActionColor(String action) {
    switch (action) {
      case 'created':
        return AppColors.success;
      case 'downloaded':
        return AppColors.info;
      case 'shared':
        return AppColors.gold;
      default:
        return AppColors.textMuted;
    }
  }

  String _formatTime(DateTime date) {
    final now = DateTime.now();
    final diff = now.difference(date);

    if (diff.inMinutes < 1) return 'الآن';
    if (diff.inMinutes < 60) return 'منذ ${diff.inMinutes} دقيقة';
    if (diff.inHours < 24) return 'منذ ${diff.inHours} ساعة';
    return '${date.day}/${date.month}';
  }
}
