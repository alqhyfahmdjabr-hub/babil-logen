import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_strings.dart';
import '../../providers/ad_provider.dart';

/// شاشة مكتبة الإعلانات
class GalleryScreen extends ConsumerStatefulWidget {
  const GalleryScreen({super.key});

  @override
  ConsumerState<GalleryScreen> createState() => _GalleryScreenState();
}

class _GalleryScreenState extends ConsumerState<GalleryScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() => ref.read(adsProvider.notifier).loadAds());
  }

  @override
  Widget build(BuildContext context) {
    final adsState = ref.watch(adsProvider);

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: AppColors.darkGradient),
        child: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // العنوان
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
                child: Row(
                  children: [
                    const Icon(Icons.photo_library, color: AppColors.gold),
                    const SizedBox(width: 12),
                    Text(
                      AppStrings.gallery,
                      style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                            color: AppColors.gold,
                          ),
                    ),
                    const Spacer(),
                    if (adsState.ads.isNotEmpty)
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: AppColors.gold.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          '${adsState.ads.length} إعلان',
                          style: const TextStyle(
                            color: AppColors.gold,
                            fontSize: 12,
                          ),
                        ),
                      ),
                  ],
                ),
              ),

              // المحتوى
              Expanded(
                child: adsState.isLoading
                    ? const Center(
                        child: CircularProgressIndicator(color: AppColors.gold),
                      )
                    : adsState.ads.isEmpty
                        ? _buildEmptyState()
                        : _buildGrid(adsState),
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
            Icons.photo_library_outlined,
            size: 80,
            color: AppColors.textMuted.withValues(alpha: 0.3),
          ),
          const SizedBox(height: 16),
          Text(
            AppStrings.emptyGallery,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: AppColors.textMuted,
                ),
          ),
        ],
      ),
    ).animate().fadeIn(duration: 500.ms);
  }

  Widget _buildGrid(AdsState adsState) {
    return GridView.builder(
      padding: const EdgeInsets.all(16),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: 12,
        crossAxisSpacing: 12,
        childAspectRatio: 0.75,
      ),
      itemCount: adsState.ads.length,
      itemBuilder: (context, index) {
        final ad = adsState.ads[index];
        final hasImage =
            ad.adImageUrl != null && File(ad.adImageUrl!).existsSync();

        return GestureDetector(
          onTap: () => _showAdDetail(context, ad),
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              color: AppColors.backgroundCard,
              border: Border.all(color: AppColors.surfaceDark),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.3),
                  blurRadius: 8,
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: Column(
                children: [
                  Expanded(
                    flex: 3,
                    child: hasImage
                        ? Image.file(
                            File(ad.adImageUrl!),
                            fit: BoxFit.cover,
                            width: double.infinity,
                          )
                        : Container(
                            color: AppColors.surfaceDark,
                            child: const Center(
                              child: Icon(
                                Icons.image,
                                size: 40,
                                color: AppColors.textMuted,
                              ),
                            ),
                          ),
                  ),
                  Expanded(
                    flex: 1,
                    child: Padding(
                      padding: const EdgeInsets.all(8),
                      child: Text(
                        ad.prompt,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: AppColors.textPrimary,
                              fontSize: 11,
                            ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        )
            .animate()
            .fadeIn(delay: (100 * index).ms, duration: 400.ms)
            .scale(begin: const Offset(0.95, 0.95), duration: 400.ms);
      },
    );
  }

  void _showAdDetail(BuildContext context, ad) {
    final hasImage =
        ad.adImageUrl != null && File(ad.adImageUrl!).existsSync();

    showDialog(
      context: context,
      builder: (context) => Dialog(
        backgroundColor: AppColors.backgroundElevated,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ClipRRect(
              borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(24)),
              child: hasImage
                  ? Image.file(
                      File(ad.adImageUrl!),
                      fit: BoxFit.contain,
                      width: double.infinity,
                    )
                  : Container(
                      height: 200,
                      color: AppColors.surfaceDark,
                      child: const Center(
                        child: Icon(Icons.image, size: 60, color: AppColors.textMuted),
                      ),
                    ),
            ),
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  Text(
                    ad.prompt,
                    style: Theme.of(context).textTheme.bodyMedium,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('إغلاق'),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
