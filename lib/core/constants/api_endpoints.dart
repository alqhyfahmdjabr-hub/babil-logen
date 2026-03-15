/// نقاط الاتصال بالخادم
class ApiEndpoints {
  ApiEndpoints._();

  // Base URL - يتم تغييرها حسب البيئة
  static const String baseUrl = 'http://10.0.2.2:3000/api'; // للمحاكي
  // static const String baseUrl = 'http://localhost:3000/api'; // للمتصفح

  // المصادقة
  static const String login = '/auth/login';
  static const String register = '/auth/register';
  static const String profile = '/auth/profile';

  // الإعلانات
  static const String ads = '/ads';
  static const String createAd = '/ads/create';
  static const String removeBackground = '/ads/remove-background';

  // المستخدمين
  static const String workers = '/users/workers';
  static const String addWorker = '/users/workers/add';
  static const String deleteWorker = '/users/workers'; // + /{id}

  // سجل النشاط
  static const String activityLog = '/activity';
}
