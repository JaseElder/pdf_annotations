import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pdf_annotations/src/presentation/utilities/gesture_recognizers.dart';

void main() {
  group('AllowMultipleGestureRecognizer', () {
    test('can be created and disposed cleanly', () {
      final recognizer = AllowMultipleGestureRecognizer();
      expect(recognizer, isNotNull);
      recognizer.dispose();
    });

    testWidgets('triggers onStart when gesture starts and handles rejectGesture by accepting', (tester) async {
      DragStartDetails? startDetails;

      await tester.pumpWidget(
        RawGestureDetector(
          behavior: HitTestBehavior.opaque,
          gestures: {
            AllowMultipleGestureRecognizer: GestureRecognizerFactoryWithHandlers<AllowMultipleGestureRecognizer>(
              () => AllowMultipleGestureRecognizer(),
              (AllowMultipleGestureRecognizer instance) {
                instance.onStart = (details) => startDetails = details;
              },
            ),
          },
          child: const SizedBox(width: 200, height: 200),
        ),
      );

      final gesture = await tester.startGesture(const Offset(100, 100));
      await tester.pump(const Duration(milliseconds: 600));
      await gesture.moveBy(const Offset(50, 50));
      await gesture.up();
      await tester.pump();

      expect(startDetails, isNotNull);
      expect(startDetails!.globalPosition, equals(const Offset(100, 100)));
    });
  });
}
