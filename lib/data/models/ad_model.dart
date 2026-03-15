/// نموذج الإعلان
class AdModel {
  final String id;
  final String userId;
  final String prompt;
  final String? originalImageUrl;
  final String? processedImageUrl;
  final String? adImageUrl;
  final AdStatus status;
  final AdType adType;
  final DateTime createdAt;
  final String? userName; // اسم المستخدم الذي أنشأ الإعلان

  AdModel({
    required this.id,
    required this.userId,
    required this.prompt,
    this.originalImageUrl,
    this.processedImageUrl,
    this.adImageUrl,
    required this.status,
    required this.adType,
    required this.createdAt,
    this.userName,
  });

  bool get isCompleted => status == AdStatus.completed;
  bool get isProcessing => status == AdStatus.processing || status == AdStatus.pending;
  bool get isFailed => status == AdStatus.failed;

  factory AdModel.fromJson(Map<String, dynamic> json) {
    return AdModel(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      prompt: json['prompt'] as String,
      originalImageUrl: json['original_image_url'] as String?,
      processedImageUrl: json['processed_image_url'] as String?,
      adImageUrl: json['ad_image_url'] as String?,
      status: AdStatus.values.firstWhere(
        (s) => s.name == json['status'],
        orElse: () => AdStatus.pending,
      ),
      adType: AdType.values.firstWhere(
        (t) => t.name == json['ad_type'],
        orElse: () => AdType.image,
      ),
      createdAt: DateTime.parse(json['created_at'] as String),
      userName: json['user_name'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'prompt': prompt,
      'original_image_url': originalImageUrl,
      'processed_image_url': processedImageUrl,
      'ad_image_url': adImageUrl,
      'status': status.name,
      'ad_type': adType.name,
      'created_at': createdAt.toIso8601String(),
      'user_name': userName,
    };
  }

  AdModel copyWith({
    String? id,
    String? userId,
    String? prompt,
    String? originalImageUrl,
    String? processedImageUrl,
    String? adImageUrl,
    AdStatus? status,
    AdType? adType,
    DateTime? createdAt,
    String? userName,
  }) {
    return AdModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      prompt: prompt ?? this.prompt,
      originalImageUrl: originalImageUrl ?? this.originalImageUrl,
      processedImageUrl: processedImageUrl ?? this.processedImageUrl,
      adImageUrl: adImageUrl ?? this.adImageUrl,
      status: status ?? this.status,
      adType: adType ?? this.adType,
      createdAt: createdAt ?? this.createdAt,
      userName: userName ?? this.userName,
    );
  }
}

enum AdStatus { pending, processing, completed, failed }

enum AdType { image, video }
