import 'package:equatable/equatable.dart';

enum ScreenShareSourceType {
  screen,
  window,
  application,
}

class ScreenShareSource extends Equatable {
  final String id;
  final String name;
  final ScreenShareSourceType type;
  final String? thumbnailPath;
  final bool isAvailable;
  final Map<String, dynamic>? metadata;

  const ScreenShareSource({
    required this.id,
    required this.name,
    required this.type,
    this.thumbnailPath,
    this.isAvailable = true,
    this.metadata,
  });

  ScreenShareSource copyWith({
    String? id,
    String? name,
    ScreenShareSourceType? type,
    String? thumbnailPath,
    bool? isAvailable,
    Map<String, dynamic>? metadata,
  }) {
    return ScreenShareSource(
      id: id ?? this.id,
      name: name ?? this.name,
      type: type ?? this.type,
      thumbnailPath: thumbnailPath ?? this.thumbnailPath,
      isAvailable: isAvailable ?? this.isAvailable,
      metadata: metadata ?? this.metadata,
    );
  }

  @override
  List<Object?> get props => [
        id,
        name,
        type,
        thumbnailPath,
        isAvailable,
        metadata,
      ];
}