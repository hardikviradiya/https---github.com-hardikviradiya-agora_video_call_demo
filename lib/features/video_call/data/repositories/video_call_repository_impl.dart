import 'dart:async';

import 'package:dartz/dartz.dart';

import '../../../../core/errors/exceptions.dart';
import '../../../../core/errors/failures.dart';
import '../../domain/entities/call_session.dart';
import '../../domain/repositories/video_call_repository.dart';
import '../datasources/agora_video_call_datasource.dart';

class VideoCallRepositoryImpl implements VideoCallRepository {
  final AgoraVideoCallDataSource dataSource;

  VideoCallRepositoryImpl({required this.dataSource});

  @override
  Future<Either<Failure, void>> initializeEngine() async {
    try {
      await dataSource.initializeEngine();
      return const Right(null);
    } on VideoCallException catch (e) {
      return Left(VideoCallFailure(e.message));
    } on PermissionException catch (e) {
      return Left(PermissionFailure(e.message));
    } catch (e) {
      return Left(VideoCallFailure('Failed to initialize engine: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, CallSession>> joinChannel(String channelName, int uid) async {
    try {
      final session = await dataSource.joinChannel(channelName, uid);
      return Right(session);
    } on VideoCallException catch (e) {
      return Left(VideoCallFailure(e.message));
    } on PermissionException catch (e) {
      return Left(PermissionFailure(e.message));
    } catch (e) {
      return Left(VideoCallFailure('Failed to join channel: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, void>> leaveChannel() async {
    try {
      await dataSource.leaveChannel();
      return const Right(null);
    } on VideoCallException catch (e) {
      return Left(VideoCallFailure(e.message));
    } catch (e) {
      return Left(VideoCallFailure('Failed to leave channel: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, void>> toggleLocalVideo() async {
    try {
      await dataSource.toggleLocalVideo();
      return const Right(null);
    } on VideoCallException catch (e) {
      return Left(VideoCallFailure(e.message));
    } catch (e) {
      return Left(VideoCallFailure('Failed to toggle video: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, void>> toggleLocalAudio() async {
    try {
      await dataSource.toggleLocalAudio();
      return const Right(null);
    } on VideoCallException catch (e) {
      return Left(VideoCallFailure(e.message));
    } catch (e) {
      return Left(VideoCallFailure('Failed to toggle audio: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, void>> switchCamera() async {
    try {
      await dataSource.switchCamera();
      return const Right(null);
    } on VideoCallException catch (e) {
      return Left(VideoCallFailure(e.message));
    } catch (e) {
      return Left(VideoCallFailure('Failed to switch camera: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, void>> startScreenShare() async {
    try {
      await dataSource.startScreenShare();
      return const Right(null);
    } on VideoCallException catch (e) {
      return Left(VideoCallFailure(e.message));
    } catch (e) {
      return Left(VideoCallFailure('Failed to start screen share: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, void>> stopScreenShare() async {
    try {
      await dataSource.stopScreenShare();
      return const Right(null);
    } on VideoCallException catch (e) {
      return Left(VideoCallFailure(e.message));
    } catch (e) {
      return Left(VideoCallFailure('Failed to stop screen share: ${e.toString()}'));
    }
  }

  @override
  Stream<CallSession> get callSessionStream => dataSource.callSessionStream;

  @override
  Future<Either<Failure, void>> dispose() async {
    try {
      await dataSource.dispose();
      return const Right(null);
    } on VideoCallException catch (e) {
      return Left(VideoCallFailure(e.message));
    } catch (e) {
      return Left(VideoCallFailure('Failed to dispose: ${e.toString()}'));
    }
  }
}