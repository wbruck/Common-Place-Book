import 'package:common_place_book/core/utils/result.dart';
import 'package:common_place_book/features/scanner/data/native_text_recognition_service.dart';
import 'package:common_place_book/features/scanner/data/unsupported_text_recognition_service.dart';
import 'package:common_place_book/features/scanner/domain/text_recognition_service.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('UnsupportedTextRecognitionService', () {
    const service = UnsupportedTextRecognitionService();

    test('reports itself as unsupported', () {
      expect(service.isSupported, isFalse);
    });

    test('fails with unsupportedPlatform without touching the image', () async {
      final result = await service.recognizeText('/no/such/image.jpg');
      expect(
        result,
        const Failure<String, TextRecognitionError>(
          TextRecognitionError.unsupportedPlatform,
        ),
      );
    });
  });

  group('NativeTextRecognitionService', () {
    TestWidgetsFlutterBinding.ensureInitialized();
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;

    void mockHost(Future<Object?> Function(MethodCall call)? handler) {
      messenger.setMockMethodCallHandler(
        NativeTextRecognitionService.channel,
        handler,
      );
    }

    tearDown(() => mockHost(null));

    test('is unsupported off Android/iOS', () {
      // Tests run on the host VM (macOS/Linux), which has no recognizer.
      expect(NativeTextRecognitionService().isSupported, isFalse);
    });

    test('fails with unsupportedPlatform instead of calling the host',
        () async {
      var called = false;
      mockHost((call) async {
        called = true;
        return 'text';
      });
      final result =
          await NativeTextRecognitionService().recognizeText('/no/image.jpg');
      expect(
        result,
        const Failure<String, TextRecognitionError>(
          TextRecognitionError.unsupportedPlatform,
        ),
      );
      expect(called, isFalse);
    });

    test('sends the image path and returns the trimmed text', () async {
      MethodCall? received;
      mockHost((call) async {
        received = call;
        return '  First line\nSecond line\n';
      });
      final result = await NativeTextRecognitionService(supported: true)
          .recognizeText('/tmp/page.jpg');
      expect(received?.method, 'recognizeText');
      expect(received?.arguments, <String, Object?>{'path': '/tmp/page.jpg'});
      expect(
        result,
        const Success<String, TextRecognitionError>('First line\nSecond line'),
      );
    });

    test('maps blank host output to noTextFound', () async {
      mockHost((call) async => ' \n');
      final result = await NativeTextRecognitionService(supported: true)
          .recognizeText('/tmp/page.jpg');
      expect(
        result,
        const Failure<String, TextRecognitionError>(
          TextRecognitionError.noTextFound,
        ),
      );
    });

    test('maps a host error to recognitionFailed', () async {
      mockHost(
        (call) async => throw PlatformException(code: 'recognition_failed'),
      );
      final result = await NativeTextRecognitionService(supported: true)
          .recognizeText('/tmp/page.jpg');
      expect(
        result,
        const Failure<String, TextRecognitionError>(
          TextRecognitionError.recognitionFailed,
        ),
      );
    });
  });
}
