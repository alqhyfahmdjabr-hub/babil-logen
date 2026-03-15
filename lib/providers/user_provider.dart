import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/models/user_model.dart';
import '../data/models/activity_model.dart';
import '../data/services/mock_service.dart';
import 'auth_provider.dart';

/// حالة إدارة العمال
class WorkersState {
  final List<UserModel> workers;
  final bool isLoading;
  final bool isAdding;
  final String? error;

  WorkersState({
    this.workers = const [],
    this.isLoading = false,
    this.isAdding = false,
    this.error,
  });

  WorkersState copyWith({
    List<UserModel>? workers,
    bool? isLoading,
    bool? isAdding,
    String? error,
  }) {
    return WorkersState(
      workers: workers ?? this.workers,
      isLoading: isLoading ?? this.isLoading,
      isAdding: isAdding ?? this.isAdding,
      error: error,
    );
  }
}

class WorkersNotifier extends StateNotifier<WorkersState> {
  final MockService _mockService;

  WorkersNotifier(this._mockService) : super(WorkersState());

  Future<void> loadWorkers() async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final workers = await _mockService.getWorkers();
      state = state.copyWith(workers: workers, isLoading: false);
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: 'حدث خطأ في تحميل العمال',
      );
    }
  }

  Future<bool> addWorker({
    required String name,
    required String email,
    required String password,
  }) async {
    state = state.copyWith(isAdding: true, error: null);
    try {
      final worker = await _mockService.addWorker(
        name: name,
        email: email,
        password: password,
      );
      state = state.copyWith(
        isAdding: false,
        workers: [...state.workers, worker],
      );
      return true;
    } catch (e) {
      state = state.copyWith(
        isAdding: false,
        error: 'حدث خطأ في إضافة العامل',
      );
      return false;
    }
  }

  Future<bool> deleteWorker(String workerId) async {
    try {
      await _mockService.deleteWorker(workerId);
      state = state.copyWith(
        workers: state.workers.where((w) => w.id != workerId).toList(),
      );
      return true;
    } catch (e) {
      state = state.copyWith(error: 'حدث خطأ في حذف العامل');
      return false;
    }
  }
}

/// حالة سجل النشاط
class ActivityState {
  final List<ActivityModel> activities;
  final bool isLoading;
  final String? error;

  ActivityState({
    this.activities = const [],
    this.isLoading = false,
    this.error,
  });

  ActivityState copyWith({
    List<ActivityModel>? activities,
    bool? isLoading,
    String? error,
  }) {
    return ActivityState(
      activities: activities ?? this.activities,
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }
}

class ActivityNotifier extends StateNotifier<ActivityState> {
  final MockService _mockService;

  ActivityNotifier(this._mockService) : super(ActivityState());

  Future<void> loadActivity() async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final activities = await _mockService.getActivityLog();
      state = state.copyWith(activities: activities, isLoading: false);
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: 'حدث خطأ في تحميل سجل النشاط',
      );
    }
  }
}

final workersProvider =
    StateNotifierProvider<WorkersNotifier, WorkersState>((ref) {
  final mockService = ref.read(mockServiceProvider);
  return WorkersNotifier(mockService);
});

final activityProvider =
    StateNotifierProvider<ActivityNotifier, ActivityState>((ref) {
  final mockService = ref.read(mockServiceProvider);
  return ActivityNotifier(mockService);
});
