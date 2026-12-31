import 'dart:io';

import 'package:flutter/services.dart';

import '../../../core/utils/app_logger.dart';
import '../../../core/utils/result.dart';
import '../domain/text_recognition_service.dart';

/// Creates the [TextRecognitionService] for `dart:io` platforms. Only the
/// Android and iOS hosts implement the recognition channel, so
/// [NativeTextRecognitionService.isSupported] still gates out desktop at
/// runtime.
TextRecognitionService createTextRecognitionService() =>
    NativeTextRecognitionService();

/// Whether scan entry points should be shown at all: recognition is
/// implemented by the Android and iOS host apps only.
bool get isScanSupported => Platform.isAndroid || Platform.isIOS;

/// On-device text recognition implemented by the host app and reached over a
/// method channel.
///
/// - Android (`MainActivity.kt`): Google ML Kit, bundled Latin model.
/// - iOS (`AppDelegate.swift`): Apple's Vision framework. ML Kit is not used
///   on iOS because Google ships no arm64 simulator binaries for it.
///
/// Both hosts return the recognized lines joined by newlines.
class NativeTextRecognitionService implements TextRecognitionService {
  /// [supported] overrides the platform check; tests use it to exercise the
  /// channel on the host VM.
  NativeTextRecognitionService({bool? supported})
      : isSupported = supported ?? isScanSupported;

  /// Channel implemented by both host apps.
  static const MethodChannel channel = MethodChannel(
    'com.tallbutaverage.commonplacebook/text_recognition',
  );

  @override
  final bool isSupported;

  @override
  Future<Result<String, TextRecognitionError>> recognizeText(
    String imagePath,
  ) async {
    if (!isSupported) {
      return const Failure(TextRecognitionError.unsupportedPlatform);
    }
    try {
      final recognized = await channel.invokeMethod<String>(
        'recognizeText',
        <String, Object?>{'path': imagePath},
      );
      final text = (recognized ?? '').trim();
      if (text.isEmpty) {
        return const Failure(TextRecognitionError.noTextFound);
      }
      return Success(text);
    } on Exception catch (e, stackTrace) {
      AppLogger.error(
        'Text recognition failed',
        tag: 'Scanner',
        error: e,
        stackTrace: stackTrace,
      );
      return const Failure(TextRecognitionError.recognitionFailed);
    }
  }
}
