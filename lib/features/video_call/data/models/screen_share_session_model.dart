import 'package:agora_rtc_engine/agora_rtc_engine.dart';
import '../../domain/entities/screen_share_session.dart';
import '../../domain/entities/screen_share_source.dart';
import 'screen_share_source_model.dart';

class ScreenShareSessionModel extends ScreenShareSession {
  const ScreenShareSessionModel({
    required super.channelName,
    super.engine,
    super.status,
    super.activeSource,
    super.availableSources,
    super.isAudioIncluded,
    super.localUid,
    super.remoteUids,
    super.startTime,
    super.error,
    super.configuration,
  });

  factory ScreenShareSessionModel.fromEntity(ScreenShareSession session) {
    return ScreenShareSessionModel(
      channelName: session.channelName,
      engine: session.engine,
      status: session.status,
      activeSource: session.activeSource,
      availableSources: session.availableSources
          .map((source) => ScreenShareSourceModel.fromEntity(source))
          .toList(),
      isAudioIncluded: session.isAudioIncluded,
      localUid: session.localUid,
      remoteUids: session.remoteUids,
      startTime: session.startTime,
      error: session.error,
      configuration: session.configuration,
    );
  }

  factory ScreenShareSessionModel.fromJson(Map<String, dynamic> json) {
    return ScreenShareSessionModel(
      channelName: json['channelName'] as String,
      status: ScreenShareConnectionStatus.values.firstWhere(
        (e) => e.name == json['status'],
        orElse: () => ScreenShareConnectionStatus.idle,
      ),
      activeSource: json['activeSource'] != null
          ? ScreenShareSourceModel.fromJson(json['activeSource'] as Map<String, dynamic>)
          : null,
      availableSources: (json['availableSources'] as List<dynamic>?)
              ?.map((source) => ScreenShareSourceModel.fromJson(source as Map<String, dynamic>))
              .toList() ??
          [],
      isAudioIncluded: json['isAudioIncluded'] as bool? ?? false,
      localUid: json['localUid'] as int?,
      remoteUids: (json['remoteUids'] as List<dynamic>?)?.cast<int>() ?? [],
      startTime: json['startTime'] != null
          ? DateTime.parse(json['startTime'] as String)
          : null,
      error: json['error'] as String?,
      configuration: json['configuration'] as Map<String, dynamic>?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'channelName': channelName,
      'status': status.name,
      'activeSource': activeSource != null
          ? (activeSource as ScreenShareSourceModel).toJson()
          : null,
      'availableSources': availableSources
          .map((source) => (source as ScreenShareSourceModel).toJson())
          .toList(),
      'isAudioIncluded': isAudioIncluded,
      'localUid': localUid,
      'remoteUids': remoteUids,
      'startTime': startTime?.toIso8601String(),
      'error': error,
      'configuration': configuration,
    };
  }

  @override
  ScreenShareSessionModel copyWith({
    String? channelName,
    RtcEngine? engine,
    ScreenShareConnectionStatus? status,
    ScreenShareSource? activeSource,
    List<ScreenShareSource>? availableSources,
    bool? isAudioIncluded,
    int? localUid,
    List<int>? remoteUids,
    DateTime? startTime,
    String? error,
    Map<String, dynamic>? configuration,
  }) {
    return ScreenShareSessionModel(
      channelName: channelName ?? this.channelName,
      engine: engine ?? this.engine,
      status: status ?? this.status,
      activeSource: activeSource ?? this.activeSource,
      availableSources: availableSources ?? this.availableSources,
      isAudioIncluded: isAudioIncluded ?? this.isAudioIncluded,
      localUid: localUid ?? this.localUid,
      remoteUids: remoteUids ?? this.remoteUids,
      startTime: startTime ?? this.startTime,
      error: error ?? this.error,
      configuration: configuration ?? this.configuration,
    );
  }
}