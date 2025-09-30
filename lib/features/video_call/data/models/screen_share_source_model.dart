import '../../domain/entities/screen_share_source.dart';

class ScreenShareSourceModel extends ScreenShareSource {
  const ScreenShareSourceModel({
    required super.id,
    required super.name,
    required super.type,
    super.thumbnailPath,
    super.isAvailable,
    super.metadata,
  });

  factory ScreenShareSourceModel.fromEntity(ScreenShareSource source) {
    return ScreenShareSourceModel(
      id: source.id,
      name: source.name,
      type: source.type,
      thumbnailPath: source.thumbnailPath,
      isAvailable: source.isAvailable,
      metadata: source.metadata,
    );
  }

  factory ScreenShareSourceModel.fromJson(Map<String, dynamic> json) {
    return ScreenShareSourceModel(
      id: json['id'] as String,
      name: json['name'] as String,
      type: ScreenShareSourceType.values.firstWhere(
        (e) => e.name == json['type'],
        orElse: () => ScreenShareSourceType.screen,
      ),
      thumbnailPath: json['thumbnailPath'] as String?,
      isAvailable: json['isAvailable'] as bool? ?? true,
      metadata: json['metadata'] as Map<String, dynamic>?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'type': type.name,
      'thumbnailPath': thumbnailPath,
      'isAvailable': isAvailable,
      'metadata': metadata,
    };
  }

  @override
  ScreenShareSourceModel copyWith({
    String? id,
    String? name,
    ScreenShareSourceType? type,
    String? thumbnailPath,
    bool? isAvailable,
    Map<String, dynamic>? metadata,
  }) {
    return ScreenShareSourceModel(
      id: id ?? this.id,
      name: name ?? this.name,
      type: type ?? this.type,
      thumbnailPath: thumbnailPath ?? this.thumbnailPath,
      isAvailable: isAvailable ?? this.isAvailable,
      metadata: metadata ?? this.metadata,
    );
  }
}