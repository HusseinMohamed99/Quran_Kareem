import 'dart:async';

import 'package:audio_service/audio_service.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';

/// Background audio handler bridging `audio_service` system controls
/// (notification / lock screen / media buttons) with `MainCubit` players.
class QuranAudioHandler extends BaseAudioHandler {
  QuranAudioHandler();

  static QuranAudioHandler? instance;

  Future<void> Function()? _onPlay;
  Future<void> Function()? _onPause;
  Future<void> Function()? _onStop;
  Future<void> Function()? _onNext;
  Future<void> Function()? _onPrevious;

  static Future<void> init() async {
    if (instance != null) return;
    try {
      await AudioPlayer.global.setAudioContext(
        AudioContext(
          iOS: AudioContextIOS(
            category: AVAudioSessionCategory.playback,
          ),
          android: const AudioContextAndroid(
            isSpeakerphoneOn: false,
            stayAwake: true,
            contentType: AndroidContentType.speech,
            usageType: AndroidUsageType.media,
            audioFocus: AndroidAudioFocus.gain,
          ),
        ),
      );
    } catch (e) {
      debugPrint('AudioContext setup skipped: $e');
    }

    try {
      instance = await AudioService.init(
        builder: QuranAudioHandler.new,
        config: const AudioServiceConfig(
          androidNotificationChannelId:
              'com.hsmsoftware.qurankareem.channel.audio',
          androidNotificationChannelName: 'Quran Kareem Audio',
          androidNotificationOngoing: true,
        ),
      );
    } catch (e) {
      // Allows headless tests or unsupported platforms to proceed safely.
      debugPrint('AudioService init skipped: $e');
    }
  }

  void updateSession({
    required MediaItem item,
    required bool playing,
    bool allowSkip = false,
    Future<void> Function()? onPlay,
    Future<void> Function()? onPause,
    Future<void> Function()? onStop,
    Future<void> Function()? onNext,
    Future<void> Function()? onPrevious,
  }) {
    _onPlay = onPlay;
    _onPause = onPause;
    _onStop = onStop;
    _onNext = onNext;
    _onPrevious = onPrevious;

    mediaItem.add(item);
    playbackState.add(
      PlaybackState(
        controls: [
          if (allowSkip && onPrevious != null) MediaControl.skipToPrevious,
          if (playing) MediaControl.pause else MediaControl.play,
          MediaControl.stop,
          if (allowSkip && onNext != null) MediaControl.skipToNext,
        ],
        systemActions: const {
          MediaAction.playPause,
        },
        androidCompactActionIndices: allowSkip && onPrevious != null && onNext != null
            ? const [0, 1, 3]
            : const [0, 1],
        processingState: AudioProcessingState.ready,
        playing: playing,
      ),
    );
  }

  void clearSession() {
    playbackState.add(
      playbackState.value.copyWith(
        playing: false,
        processingState: AudioProcessingState.idle,
      ),
    );
  }

  @override
  Future<void> play() async {
    await _onPlay?.call();
  }

  @override
  Future<void> pause() async {
    await _onPause?.call();
  }

  @override
  Future<void> stop() async {
    await _onStop?.call();
    clearSession();
    await super.stop();
  }

  @override
  Future<void> skipToNext() async {
    await _onNext?.call();
  }

  @override
  Future<void> skipToPrevious() async {
    await _onPrevious?.call();
  }
}
