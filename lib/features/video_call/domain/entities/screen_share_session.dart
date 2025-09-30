import 'package:agora_rtc_engine/agora_rtc_engine.dart';
import 'package:equatable/equatable.dart';
import 'screen_share_source.dart';

enum ScreenShareConnectionStatus {
  idle,
  initializing,
  connecting,
  connected,
  disconnecting,
  disconnected,
  failed,
}

class ScreenShareSession extends Equatable {
  final String channelName;
  final RtcEngine? engine;
  final ScreenShareConnectionStatus status;
  final ScreenShareSource? activeSource;
  final List<ScreenShareSource> availableSources;
  final bool isAudioIncluded;
  final int? localUid;
  final List<int> remoteUids;
  final DateTime? startTime;
  final String? error;
  final Map<String, dynamic>? configuration;

  const ScreenShareSession({
    required this.channelName,
    this.engine,
    this.status = ScreenShareConnectionStatus.idle,
    this.activeSource,
    this.availableSources = const [],
    this.isAudioIncluded = false,
    this.localUid,
    this.remoteUids = const [],
    this.startTime,
    this.error,
    this.configuration,
  });

  ScreenShareSession copyWith({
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
    return ScreenShareSession(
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

  bool get isActive => status == ScreenShareConnectionStatus.connected;
  bool get isConnecting => status == ScreenShareConnectionStatus.connecting;
  bool get isInitializing => status == ScreenShareConnectionStatus.initializing;
  bool get hasError => status == ScreenShareConnectionStatus.failed;
  bool get hasRemoteScreenShare => remoteUids.isNotEmpty;

  Duration? get duration {
    if (startTime == null) return null;
    return DateTime.now().difference(startTime!);
  }

  @override
  List<Object?> get props => [
        channelName,
        engine,
        status,
        activeSource,
        availableSources,
        isAudioIncluded,
        localUid,
        remoteUids,
        startTime,
        error,
        configuration,
      ];
}