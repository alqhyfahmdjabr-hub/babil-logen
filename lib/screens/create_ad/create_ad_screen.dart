import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:image_picker/image_picker.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_strings.dart';
import '../../providers/ad_provider.dart';
import '../../data/models/ad_model.dart';

/// شاشة إنشاء الإعلان
class CreateAdScreen extends ConsumerStatefulWidget {
  final void Function(AdModel ad) onAdCreated;

  const CreateAdScreen({super.key, required this.onAdCreated});

  @override
  ConsumerState<CreateAdScreen> createState() => _CreateAdScreenState();
}

class _CreateAdScreenState extends ConsumerState<CreateAdScreen> {
  final _promptController = TextEditingController();
  File? _selectedImage;
  bool _backgroundRemoved = false;
  String _selectedAdType = 'image';
  final ImagePicker _picker = ImagePicker();

  @override
  void dispose() {
    _promptController.dispose();
    super.dispose();
  }

  Future<void> _pickImage(ImageSource source) async {
    final XFile? pickedFile = await _picker.pickImage(
      source: source,
      maxWidth: 1920,
      maxHeight: 1920,
      imageQuality: 90,
    );

    if (pickedFile != null) {
      setState(() {
        _selectedImage = File(pickedFile.path);
        _backgroundRemoved = false;
      });
    }
  }

  void _showImageSourceDialog() {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.backgroundElevated,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) => Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.textMuted,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 24),
            ListTile(
              leading: Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: AppColors.gold.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.camera_alt, color: AppColors.gold),
              ),
              title: const Text(AppStrings.camera,
                  style: TextStyle(color: AppColors.textPrimary)),
              onTap: () {
                Navigator.pop(context);
                _pickImage(ImageSource.camera);
              },
            ),
            const SizedBox(height: 8),
            ListTile(
              leading: Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: AppColors.gold.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.photo_library, color: AppColors.gold),
              ),
              title: const Text(AppStrings.gallerySource,
                  style: TextStyle(color: AppColors.textPrimary)),
              onTap: () {
                Navigator.pop(context);
                _pickImage(ImageSource.gallery);
              },
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  Future<void> _removeBackground() async {
    if (_selectedImage == null) return;
    await ref.read(adsProvider.notifier).removeBackground(_selectedImage!);
    setState(() => _backgroundRemoved = true);
  }

  Future<void> _createAd() async {
    if (_selectedImage == null) {
      _showError(AppStrings.imageRequired);
      return;
    }
    if (_promptController.text.trim().isEmpty) {
      _showError(AppStrings.promptRequired);
      return;
    }

    final ad = await ref.read(adsProvider.notifier).createAd(
          imageFile: _selectedImage!,
          prompt: _promptController.text.trim(),
          adType: _selectedAdType,
        );

    if (ad != null && mounted) {
      widget.onAdCreated(ad);
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: AppColors.error,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final adsState = ref.watch(adsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text(AppStrings.createAd),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: Container(
        decoration: const BoxDecoration(gradient: AppColors.darkGradient),
        child: adsState.isCreating
            ? _buildLoadingState()
            : SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // الخطوة 1: رفع الصورة
                    _buildStepHeader('1', AppStrings.uploadImage, Icons.image),
                    const SizedBox(height: 12),
                    _buildImagePicker(),
                    const SizedBox(height: 24),

                    // الخطوة 2: إزالة الخلفية
                    if (_selectedImage != null) ...[
                      _buildStepHeader(
                          '2', AppStrings.removeBackground, Icons.auto_fix_high),
                      const SizedBox(height: 12),
                      _buildRemoveBackgroundButton(adsState),
                      const SizedBox(height: 24),
                    ],

                    // الخطوة 3: كتابة الوصف
                    _buildStepHeader(
                        _selectedImage != null ? '3' : '2',
                        AppStrings.writePrompt,
                        Icons.edit_note),
                    const SizedBox(height: 12),
                    _buildPromptField(),
                    const SizedBox(height: 24),

                    // الخطوة 4: نوع الإعلان
                    _buildStepHeader(
                        _selectedImage != null ? '4' : '3',
                        AppStrings.adType,
                        Icons.category),
                    const SizedBox(height: 12),
                    _buildAdTypeSelector(),
                    const SizedBox(height: 40),

                    // زر الإنشاء
                    _buildCreateButton(),
                    const SizedBox(height: 40),
                  ],
                ),
              ),
      ),
    );
  }

  Widget _buildLoadingState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 100,
            height: 100,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AppColors.backgroundCard,
              boxShadow: [
                BoxShadow(
                  color: AppColors.gold.withValues(alpha: 0.3),
                  blurRadius: 30,
                ),
              ],
            ),
            child: const Icon(
              Icons.auto_awesome,
              size: 50,
              color: AppColors.gold,
            ),
          )
              .animate(onPlay: (c) => c.repeat())
              .shimmer(duration: 2000.ms, color: AppColors.goldShimmer.withValues(alpha: 0.3))
              .animate(onPlay: (c) => c.repeat())
              .scale(
                begin: const Offset(1.0, 1.0),
                end: const Offset(1.1, 1.1),
                duration: 1000.ms,
              )
              .then()
              .scale(
                begin: const Offset(1.1, 1.1),
                end: const Offset(1.0, 1.0),
                duration: 1000.ms,
              ),
          const SizedBox(height: 32),
          Text(
            AppStrings.generating,
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  color: AppColors.gold,
                ),
          ),
          const SizedBox(height: 8),
          Text(
            AppStrings.generatingHint,
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
      ),
    );
  }

  Widget _buildStepHeader(String number, String title, IconData icon) {
    return Row(
      children: [
        Container(
          width: 32,
          height: 32,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: AppColors.goldGradient,
          ),
          child: Center(
            child: Text(
              number,
              style: const TextStyle(
                color: AppColors.backgroundDark,
                fontWeight: FontWeight.bold,
                fontSize: 14,
              ),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Icon(icon, color: AppColors.gold, size: 20),
        const SizedBox(width: 8),
        Text(
          title,
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                color: AppColors.gold,
              ),
        ),
      ],
    );
  }

  Widget _buildImagePicker() {
    return GestureDetector(
      onTap: _showImageSourceDialog,
      child: Container(
        height: _selectedImage != null ? 250 : 180,
        width: double.infinity,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          color: AppColors.backgroundCard,
          border: Border.all(
            color: _selectedImage != null
                ? AppColors.gold.withValues(alpha: 0.5)
                : AppColors.surfaceDark,
            width: 2,
            strokeAlign: BorderSide.strokeAlignInside,
          ),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(18),
          child: _selectedImage != null
              ? Stack(
                  fit: StackFit.expand,
                  children: [
                    Image.file(
                      _selectedImage!,
                      fit: BoxFit.cover,
                    ),
                    // أيقونة تغيير الصورة
                    Positioned(
                      top: 12,
                      left: 12,
                      child: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: AppColors.backgroundDark.withValues(alpha: 0.7),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(
                          Icons.swap_horiz,
                          color: AppColors.gold,
                          size: 20,
                        ),
                      ),
                    ),
                    if (_backgroundRemoved)
                      Positioned(
                        top: 12,
                        right: 12,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            color: AppColors.success.withValues(alpha: 0.9),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.check, color: Colors.white, size: 16),
                              SizedBox(width: 4),
                              Text(
                                'تم إزالة الخلفية',
                                style: TextStyle(
                                    color: Colors.white, fontSize: 12),
                              ),
                            ],
                          ),
                        ),
                      ),
                  ],
                )
              : Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.add_photo_alternate_outlined,
                      size: 48,
                      color: AppColors.textMuted.withValues(alpha: 0.5),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      AppStrings.uploadImageHint,
                      style: Theme.of(context).textTheme.bodySmall,
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
        ),
      ),
    ).animate().fadeIn(duration: 400.ms);
  }

  Widget _buildRemoveBackgroundButton(AdsState adsState) {
    return SizedBox(
      width: double.infinity,
      child: OutlinedButton.icon(
        onPressed: adsState.isRemovingBg || _backgroundRemoved
            ? null
            : _removeBackground,
        icon: adsState.isRemovingBg
            ? const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: AppColors.gold,
                ),
              )
            : Icon(
                _backgroundRemoved ? Icons.check_circle : Icons.auto_fix_high,
                color: _backgroundRemoved ? AppColors.success : AppColors.gold,
              ),
        label: Text(
          adsState.isRemovingBg
              ? AppStrings.removingBackground
              : _backgroundRemoved
                  ? AppStrings.backgroundRemoved
                  : AppStrings.removeBackground,
        ),
      ),
    ).animate().fadeIn(delay: 200.ms, duration: 400.ms);
  }

  Widget _buildPromptField() {
    return TextFormField(
      controller: _promptController,
      maxLines: 4,
      decoration: InputDecoration(
        hintText: AppStrings.promptHint,
        alignLabelWithHint: true,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
        ),
      ),
    ).animate().fadeIn(delay: 300.ms, duration: 400.ms);
  }

  Widget _buildAdTypeSelector() {
    return Row(
      children: [
        Expanded(
          child: _buildAdTypeCard(
            'image',
            AppStrings.imageAd,
            Icons.image,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _buildAdTypeCard(
            'video',
            AppStrings.videoAd,
            Icons.videocam,
            enabled: false, // مؤجل في MVP
          ),
        ),
      ],
    ).animate().fadeIn(delay: 400.ms, duration: 400.ms);
  }

  Widget _buildAdTypeCard(String type, String label, IconData icon,
      {bool enabled = true}) {
    final isSelected = _selectedAdType == type;
    return GestureDetector(
      onTap: enabled
          ? () => setState(() => _selectedAdType = type)
          : null,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 20),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          color: isSelected
              ? AppColors.gold.withValues(alpha: 0.15)
              : AppColors.backgroundCard,
          border: Border.all(
            color: isSelected ? AppColors.gold : AppColors.surfaceDark,
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Column(
          children: [
            Icon(
              icon,
              size: 32,
              color: enabled
                  ? (isSelected ? AppColors.gold : AppColors.textMuted)
                  : AppColors.textMuted.withValues(alpha: 0.3),
            ),
            const SizedBox(height: 8),
            Text(
              label,
              style: TextStyle(
                color: enabled
                    ? (isSelected ? AppColors.gold : AppColors.textSecondary)
                    : AppColors.textMuted.withValues(alpha: 0.3),
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
              ),
            ),
            if (!enabled)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(
                  'قريباً',
                  style: TextStyle(
                    fontSize: 10,
                    color: AppColors.textMuted.withValues(alpha: 0.3),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildCreateButton() {
    return Container(
      width: double.infinity,
      height: 60,
      decoration: BoxDecoration(
        gradient: AppColors.goldGradient,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: AppColors.gold.withValues(alpha: 0.4),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: ElevatedButton.icon(
        onPressed: _createAd,
        icon: const Icon(Icons.auto_awesome, color: AppColors.backgroundDark),
        label: const Text(
          AppStrings.generateAd,
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: AppColors.backgroundDark,
          ),
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.transparent,
          shadowColor: Colors.transparent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
        ),
      ),
    ).animate().fadeIn(delay: 500.ms, duration: 500.ms).slideY(begin: 0.2);
  }
}
