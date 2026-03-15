import 'dart:io';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/models/ad_model.dart';
import '../data/services/mock_service.dart';
import 'auth_provider.dart';

/// حالة الإعلانات
class AdsState {
  final List<AdModel> ads;
  final bool isLoading;
  final bool isCreating;
  final bool isRemovingBg;
  final String? error;
  final AdModel? lastCreatedAd;
  final String? processedImagePath;

  AdsState({
    this.ads = const [],
    this.isLoading = false,
    this.isCreating = false,
    this.isRemovingBg = false,
    this.error,
    this.lastCreatedAd,
    this.processedImagePath,
  });

  AdsState copyWith({
    List<AdModel>? ads,
    bool? isLoading,
    bool? isCreating,
    bool? isRemovingBg,
    String? error,
    AdModel? lastCreatedAd,
    String? processedImagePath,
  }) {
    return AdsState(
      ads: ads ?? this.ads,
      isLoading: isLoading ?? this.isLoading,
      isCreating: isCreating ?? this.isCreating,
      isRemovingBg: isRemovingBg ?? this.isRemovingBg,
      error: error,
      lastCreatedAd: lastCreatedAd ?? this.lastCreatedAd,
      processedImagePath: processedImagePath ?? this.processedImagePath,
    );
  }
}

/// مزوّد الإعلانات
class AdsNotifier extends StateNotifier<AdsState> {
  final MockService _mockService;

  AdsNotifier(this._mockService) : super(AdsState());

  Future<void> loadAds() async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final ads = await _mockService.getAds();
      state = state.copyWith(ads: ads, isLoading: false);
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: 'حدث خطأ في تحميل الإعلانات',
      );
    }
  }

  Future<void> removeBackground(File imageFile) async {
    state = state.copyWith(isRemovingBg: true, error: null);
    try {
      final processedPath = await _mockService.removeBackground(imageFile);
      state = state.copyWith(
        isRemovingBg: false,
        processedImagePath: processedPath,
      );
    } catch (e) {
      state = state.copyWith(
        isRemovingBg: false,
        error: 'حدث خطأ في إزالة الخلفية',
      );
    }
  }

  Future<AdModel?> createAd({
    required File imageFile,
    required String prompt,
    required String adType,
  }) async {
    state = state.copyWith(isCreating: true, error: null);
    try {
      final ad = await _mockService.createAd(
        imageFile: imageFile,
        prompt: prompt,
        adType: adType,
      );
      state = state.copyWith(
        isCreating: false,
        lastCreatedAd: ad,
        ads: [ad, ...state.ads],
      );
      return ad;
    } catch (e) {
      state = state.copyWith(
        isCreating: false,
        error: 'حدث خطأ في إنشاء الإعلان',
      );
      return null;
    }
  }

  void clearProcessedImage() {
    state = state.copyWith(processedImagePath: null);
  }

  void clearError() {
    state = state.copyWith(error: null);
  }
}

final adsProvider = StateNotifierProvider<AdsNotifier, AdsState>((ref) {
  final mockService = ref.read(mockServiceProvider);
  return AdsNotifier(mockService);
});
