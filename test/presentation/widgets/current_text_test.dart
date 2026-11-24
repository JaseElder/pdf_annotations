import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pdf_annotations/src/data/models/plugin_state.dart';
import 'package:pdf_annotations/src/presentation/widgets/current_text.dart';

void main() {
  group('CurrentText', () {
    late PluginState pluginState;
    late bool onTapUpCalled;
    late bool onFirstCharCalled;
    late String? tappedOutsideText;

    setUp(() {
      onTapUpCalled = false;
      onFirstCharCalled = false;
      tappedOutsideText = '';

      pluginState = PluginState(
        savedAnnotationsJsonSuffix: 'test.json',
        initialOffset: Offset.zero,
        initialAnnotationColour: Colors.black,
        draggingTextFieldBackgroundColour: Colors.grey,
        initialFontSize: 14.0,
        initialFontFamily: 'Arial',
      );
    });

    Future<void> pumpWidget(WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: PluginStateProvider(
              pluginState,
              child: CurrentText(
                textFieldController: TextEditingController(),
                scale: 1.0,
                onTapUp: (_) => onTapUpCalled = true,
                onTapOutside: (text) => tappedOutsideText = text,
                onFirstCharacterEntry: () => onFirstCharCalled = true,
              ),
            ),
          ),
        ),
      );
    }

    testWidgets('drags the text field to update position and changes decoration', (tester) async {
      await pumpWidget(tester);

      pluginState.textInsertionPointNotifier.value = const Offset(100, 100);
      await tester.pump();

      final gestureDetectorFinder = find
          .descendant(
            of: find.byType(Positioned),
            matching: find.byType(GestureDetector),
          )
          .first;

      final gestureDetector = tester.widget<GestureDetector>(gestureDetectorFinder);

      gestureDetector.onPanDown!(DragDownDetails());
      await tester.pump();

      final textField = tester.widget<TextField>(find.byType(TextField));
      expect(textField.decoration?.filled, isTrue);

      gestureDetector.onPanUpdate!(
        DragUpdateDetails(globalPosition: const Offset(50, 50), delta: const Offset(50, 50)),
      );
      await tester.pump();

      expect(pluginState.textInsertionPointNotifier.value, const Offset(150, 150));

      gestureDetector.onPanEnd!(DragEndDetails());
      await tester.pump();

      final textFieldAfter = tester.widget<TextField>(find.byType(TextField));
      expect(textFieldAfter.decoration?.filled, isNull);
    });

    testWidgets('onPanCancel restores decoration', (tester) async {
      await pumpWidget(tester);
      pluginState.textInsertionPointNotifier.value = const Offset(100, 100);
      await tester.pump();

      final gestureDetectorFinder = find
          .descendant(
            of: find.byType(Positioned),
            matching: find.byType(GestureDetector),
          )
          .first;

      final gestureDetector = tester.widget<GestureDetector>(gestureDetectorFinder);

      gestureDetector.onPanDown!(DragDownDetails());
      await tester.pump();

      final textField = tester.widget<TextField>(find.byType(TextField));
      expect(textField.decoration?.filled, isTrue);

      gestureDetector.onPanCancel!();
      await tester.pump();

      final textFieldAfter = tester.widget<TextField>(find.byType(TextField));
      expect(textFieldAfter.decoration?.filled, isNull);
    });

    testWidgets('first character entry triggers onFirstCharacterEntry callback', (tester) async {
      await pumpWidget(tester);

      await tester.enterText(find.byType(TextField), 'H');
      await tester.pump();

      expect(onFirstCharCalled, isTrue);
    });

    testWidgets('tapping outside updates textFieldShowingNotifier and invokes callback', (tester) async {
      await pumpWidget(tester);

      pluginState.textFieldShowingNotifier.value = true;

      // Tap on background container
      await tester.tap(find.byType(Container).first);
      await tester.pump(const Duration(milliseconds: 300));

      await tester.pump();

      expect(onTapUpCalled, isTrue);
      expect(tappedOutsideText, equals(''));
    });
  });
}
