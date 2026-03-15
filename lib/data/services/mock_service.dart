import 'dart:io';
import 'package:uuid/uuid.dart';
import '../models/ad_model.dart';
import '../models/user_model.dart';
import '../models/activity_model.dart';

/// خدمة Mock للاختبار المحلي بدون خادم
class MockService {
  static final MockService _instance = MockService._internal();
  factory MockService() => _instance;
  MockService._internal();

  final _uuid = const Uuid();

  // بيانات تجريبية
  UserModel? _currentUser;
  final List<AdModel> _ads = [];
  final List<UserModel> _workers = [];
  final List<ActivityModel> _activities = [];

  // ======== المصادقة ========

  Future<Map<String, dynamic>> login(String email, String password) async {
    await Future.delayed(const Duration(seconds: 1)); // محاكاة التأخير

    // بيانات المالك الافتراضي
    if (email == 'owner@babel.com' && password == '123456') {
      _currentUser = UserModel(
        id: 'owner-001',
        name: 'أحمد المالك',
        email: email,
        role: UserRole.owner,
        createdAt: DateTime.now(),
      );
      return {'token': 'mock-jwt-token-owner', 'user': _currentUser!.toJson()};
    }

    // بيانات العامل الافتراضي
    if (email == 'worker@babel.com' && password == '123456') {
      _currentUser = UserModel(
        id: 'worker-001',
        name: 'محمد العامل',
        email: email,
        role: UserRole.worker,
        ownerId: 'owner-001',
        createdAt: DateTime.now(),
      );
      return {'token': 'mock-jwt-token-worker', 'user': _currentUser!.toJson()};
    }

    // التحقق من العمال المضافين
    for (final worker in _workers) {
      if (worker.email == email) {
        _currentUser = worker;
        return {
          'token': 'mock-jwt-token-${worker.id}',
          'user': worker.toJson(),
        };
      }
    }

    throw Exception('البريد الإلكتروني أو كلمة المرور غير صحيحة');
  }

  // ======== الإعلانات ========

  Future<List<AdModel>> getAds() async {
    await Future.delayed(const Duration(milliseconds: 500));
    if (_currentUser?.isOwner == true) {
      return List.from(_ads.reversed);
    }
    return _ads
        .where((ad) => ad.userId == _currentUser?.id)
        .toList()
        .reversed
        .toList();
  }

  Future<AdModel> createAd({
    required File imageFile,
    required String prompt,
    required String adType,
  }) async {
    // محاكاة إزالة الخلفية
    await Future.delayed(const Duration(seconds: 2));

    final ad = AdModel(
      id: _uuid.v4(),
      userId: _currentUser?.id ?? 'unknown',
      prompt: prompt,
      originalImageUrl: imageFile.path,
      processedImageUrl: imageFile.path, // في الـ mock نستخدم نفس الصورة
      adImageUrl: imageFile.path, // في الـ mock نستخدم نفس الصورة
      status: AdStatus.completed,
      adType: adType == 'video' ? AdType.video : AdType.image,
      createdAt: DateTime.now(),
      userName: _currentUser?.name,
    );

    _ads.add(ad);

    // إضافة نشاط
    _activities.add(
      ActivityModel(
        id: _uuid.v4(),
        userId: _currentUser?.id ?? 'unknown',
        adId: ad.id,
        action: 'created',
        createdAt: DateTime.now(),
        userName: _currentUser?.name,
        adPrompt: prompt,
      ),
    );

    return ad;
  }

  Future<String> removeBackground(File imageFile) async {
    await Future.delayed(const Duration(seconds: 2));
    // في الـ mock نعيد نفس مسار الصورة
    return imageFile.path;
  }

  // ======== العمال ========

  Future<List<UserModel>> getWorkers() async {
    await Future.delayed(const Duration(milliseconds: 500));
    return List.from(_workers);
  }

  Future<UserModel> addWorker({
    required String name,
    required String email,
    required String password,
  }) async {
    await Future.delayed(const Duration(seconds: 1));

    final worker = UserModel(
      id: _uuid.v4(),
      name: name,
      email: email,
      role: UserRole.worker,
      ownerId: _currentUser?.id,
      createdAt: DateTime.now(),
    );

    _workers.add(worker);
    return worker;
  }

  Future<void> deleteWorker(String workerId) async {
    await Future.delayed(const Duration(milliseconds: 500));
    _workers.removeWhere((w) => w.id == workerId);
  }

  // ======== سجل النشاط ========

  Future<List<ActivityModel>> getActivityLog() async {
    await Future.delayed(const Duration(milliseconds: 500));
    return List.from(_activities.reversed);
  }

  UserModel? get currentUser => _currentUser;

  void logout() {
    _currentUser = null;
  }

  void setCurrentUser(UserModel user) {
    _currentUser = user;
    if (user.isWorker && !_workers.any((w) => w.id == user.id)) {
      _workers.add(user);
    }
  }
}
