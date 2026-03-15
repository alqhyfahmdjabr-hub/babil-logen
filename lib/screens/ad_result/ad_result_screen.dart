import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:share_plus/share_plus.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_strings.dart';
import '../../data/models/ad_model.dart';

/// شاشة نتيجة الإعلان
class AdResultScreen extends StatelessWidget {
  final AdModel ad;
  final VoidCallback onCreateAnother;

  const AdResultScreen({
    super.key,
    required this.ad,
    required this.onCreateAnother,
  });

  void _shareAd(BuildContext context) async {
    if (ad.adImageUrl != null) {
      try {
        await Share.shareXFiles(
          [XFile(ad.adImageUrl!)],
          text: ad.prompt,
        );
      } catch (e) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('حدث خطأ في المشاركة'),
              backgroundColor: AppColors.error,
            ),
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(AppStrings.adResult),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: Container(
        decoration: const BoxDecoration(gradient: AppColors.darkGradient),
        child: SafeArea(
          child: Column(
            children: [
              // الإعلان
              Expanded(
                child: _buildAdPreview(context),
              ),

              // الأزرار
              _buildActions(context),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAdPreview(BuildContext context) {
    final hasImage =
        ad.adImageUrl != null && File(ad.adImageUrl!).existsSync();

    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          // شارة النجاح
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            decoration: BoxDecoration(
              color: AppColors.success.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(30),
              border: Border.all(color: AppColors.success.withValues(alpha: 0.3)),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.check_circle, color: AppColors.success, size: 20),
                const SizedBox(width: 8),
                Text(
                  AppStrings.adResult,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: AppColors.success,
                      ),
                ),
              ],
            ),
          )
              .animate()
              .fadeIn(duration: 500.ms)
              .scale(begin: const Offset(0.8, 0.8), duration: 500.ms),
          const SizedBox(height: 20),

          // الصورة
          Expanded(
            child: Container(
              width: double.infinity,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(24),
                color: AppColors.backgroundCard,
                border: Border.all(
                  color: AppColors.gold.withValues(alpha: 0.3),
                  width: 2,
                ),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.gold.withValues(alpha: 0.2),
                    blurRadius: 30,
                    spreadRadius: 2,
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(22),
                child: hasImage
                    ? Image.file(
                        File(ad.adImageUrl!),
                        fit: BoxFit.contain,
                      )
                    : const Center(
                        child: Icon(
                          Icons.image_outlined,
                          size: 80,
                          color: AppColors.textMuted,
                        ),
                      ),
              ),
            )
                .animate()
                .fadeIn(delay: 300.ms, duration: 600.ms)
                .slideY(begin: 0.1),
          ),
          const SizedBox(height: 16),

          // النص
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.backgroundCard.withValues(alpha: 0.5),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Text(
              ad.prompt,
              style: Theme.of(context).textTheme.bodyMedium,
              textAlign: TextAlign.center,
            ),
          ).animate().fadeIn(delay: 500.ms, duration: 400.ms),
        ],
      ),
    );
  }

  Widget _buildActions(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
      child: Column(
        children: [
          // صف أزرار التحميل والمشاركة
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text(AppStrings.adSaved),
                        backgroundColor: AppColors.success,
                      ),
                    );
                  },
                  icon: const Icon(Icons.download),
                  label: const Text(AppStrings.download),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => _shareAd(context),
                  icon: const Icon(Icons.share),
                  label: const Text(AppStrings.share),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // زر إنشاء إعلان آخر
          SizedBox(
            width: double.infinity,
            height: 56,
            child: Container(
              decoration: BoxDecoration(
                gradient: AppColors.goldGradient,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.gold.withValues(alpha: 0.3),
                    blurRadius: 15,
                    offset: const Offset(0, 5),
                  ),
                ],
              ),
              child: ElevatedButton.icon(
                onPressed: () {
                  Navigator.of(context).pop();
                  onCreateAnother();
                },
                icon: const Icon(Icons.add, color: AppColors.backgroundDark),
                label: const Text(
                  AppStrings.createAnother,
                  style: TextStyle(
                    color: AppColors.backgroundDark,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.transparent,
                  shadowColor: Colors.transparent,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
              ),
            ),
          ),
        ],
      ).animate().fadeIn(delay: 700.ms, duration: 400.ms).slideY(begin: 0.1),
    );
  }
}
