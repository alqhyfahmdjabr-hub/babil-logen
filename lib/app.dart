import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'core/constants/app_colors.dart';
import 'core/constants/app_strings.dart';
import 'core/theme/app_theme.dart';
import 'data/models/ad_model.dart';
import 'providers/auth_provider.dart';
import 'screens/login/login_screen.dart';
import 'screens/home/home_screen.dart';
import 'screens/create_ad/create_ad_screen.dart';
import 'screens/ad_result/ad_result_screen.dart';
import 'screens/gallery/gallery_screen.dart';
import 'screens/workers/workers_screen.dart';
import 'screens/activity/activity_screen.dart';

/// التطبيق الرئيسي
class BabelGoldApp extends ConsumerWidget {
  const BabelGoldApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return MaterialApp(
      title: AppStrings.appNameEn,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.darkTheme,
      locale: const Locale('ar', 'SA'),
      builder: (context, child) {
        return Directionality(textDirection: TextDirection.rtl, child: child!);
      },
      home: const _AppShell(),
    );
  }
}

/// الهيكل الرئيسي للتطبيق
class _AppShell extends ConsumerStatefulWidget {
  const _AppShell();

  @override
  ConsumerState<_AppShell> createState() => _AppShellState();
}

class _AppShellState extends ConsumerState<_AppShell> {
  int _currentIndex = 0;

  void _onLoginSuccess() {
    setState(() => _currentIndex = 0);
  }

  void _onLogout() async {
    await ref.read(authProvider.notifier).logout();
    setState(() {
      _currentIndex = 0;
    });
  }

  void _navigateToCreateAd() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) =>
            CreateAdScreen(onAdCreated: (ad) => _navigateToAdResult(ad)),
      ),
    );
  }

  void _navigateToAdResult(AdModel ad) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) =>
            AdResultScreen(ad: ad, onCreateAnother: _navigateToCreateAd),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authProvider);

    if (!authState.isLoggedIn) {
      return LoginScreen(onLoginSuccess: _onLoginSuccess);
    }

    final isOwner = authState.user?.isOwner == true;

    // الشاشات المتاحة
    final screens = <Widget>[
      HomeScreen(onCreateAd: _navigateToCreateAd, onViewAd: (path) {}),
      const GalleryScreen(),
      if (isOwner) const WorkersScreen(),
      if (isOwner) const ActivityScreen(),
    ];

    // عناصر التنقل
    final navItems = <BottomNavigationBarItem>[
      const BottomNavigationBarItem(
        icon: Icon(Icons.home_outlined),
        activeIcon: Icon(Icons.home),
        label: AppStrings.home,
      ),
      const BottomNavigationBarItem(
        icon: Icon(Icons.photo_library_outlined),
        activeIcon: Icon(Icons.photo_library),
        label: AppStrings.gallery,
      ),
      if (isOwner)
        const BottomNavigationBarItem(
          icon: Icon(Icons.people_outline),
          activeIcon: Icon(Icons.people),
          label: AppStrings.workers,
        ),
      if (isOwner)
        const BottomNavigationBarItem(
          icon: Icon(Icons.timeline),
          activeIcon: Icon(Icons.timeline),
          label: AppStrings.activityLog,
        ),
    ];

    final currentIndex = _currentIndex.clamp(0, screens.length - 1);

    return Scaffold(
      body: IndexedStack(index: currentIndex, children: screens),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: AppColors.backgroundCard,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.3),
              blurRadius: 20,
              offset: const Offset(0, -5),
            ),
          ],
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: BottomNavigationBar(
              currentIndex: currentIndex,
              onTap: (index) => setState(() => _currentIndex = index),
              items: navItems,
            ),
          ),
        ),
      ),
      floatingActionButton: currentIndex == 0
          ? FloatingActionButton(
                  onPressed: _navigateToCreateAd,
                  child: const Icon(Icons.add),
                )
                .animate()
                .fadeIn(duration: 400.ms)
                .scale(begin: const Offset(0.5, 0.5), duration: 400.ms)
          : null,
      // زر تسجيل الخروج في AppBar (يظهر في جميع الشاشات)
      appBar: AppBar(
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 28,
              height: 28,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                gradient: AppColors.goldGradient,
              ),
              child: const Icon(
                Icons.diamond,
                size: 16,
                color: AppColors.backgroundDark,
              ),
            ),
            const SizedBox(width: 8),
            const Text(AppStrings.appName),
          ],
        ),
        actions: [
          PopupMenuButton<String>(
            icon: const Icon(Icons.more_vert, color: AppColors.gold),
            color: AppColors.backgroundElevated,
            onSelected: (value) {
              if (value == 'logout') _onLogout();
            },
            itemBuilder: (context) => [
              PopupMenuItem(
                value: 'profile',
                child: Row(
                  children: [
                    const Icon(Icons.person, color: AppColors.gold, size: 18),
                    const SizedBox(width: 8),
                    Text(
                      authState.user?.name ?? '',
                      style: const TextStyle(color: AppColors.textPrimary),
                    ),
                  ],
                ),
              ),
              PopupMenuItem(
                value: 'role',
                child: Row(
                  children: [
                    const Icon(
                      Icons.badge,
                      color: AppColors.textMuted,
                      size: 18,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      authState.user?.isOwner == true ? 'صاحب العمل' : 'عامل',
                      style: const TextStyle(color: AppColors.textSecondary),
                    ),
                  ],
                ),
              ),
              const PopupMenuDivider(),
              const PopupMenuItem(
                value: 'logout',
                child: Row(
                  children: [
                    Icon(Icons.logout, color: AppColors.error, size: 18),
                    SizedBox(width: 8),
                    Text(
                      AppStrings.logout,
                      style: TextStyle(color: AppColors.error),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
