/// نموذج سجل النشاط
class ActivityModel {
  final String id;
  final String userId;
  final String adId;
  final String action;
  final DateTime createdAt;
  final String? userName;
  final String? adPrompt;

  ActivityModel({
    required this.id,
    required this.userId,
    required this.adId,
    required this.action,
    required this.createdAt,
    this.userName,
    this.adPrompt,
  });

  String get actionText {
    switch (action) {
      case 'created':
        return 'أنشأ إعلان';
      case 'downloaded':
        return 'حمّل إعلان';
      case 'shared':
        return 'شارك إعلان';
      default:
        return action;
    }
  }

  factory ActivityModel.fromJson(Map<String, dynamic> json) {
    return ActivityModel(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      adId: json['ad_id'] as String,
      action: json['action'] as String,
      createdAt: DateTime.parse(json['created_at'] as String),
      userName: json['user_name'] as String?,
      adPrompt: json['ad_prompt'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'ad_id': adId,
      'action': action,
      'created_at': createdAt.toIso8601String(),
      'user_name': userName,
      'ad_prompt': adPrompt,
    };
  }
}
