import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pdf_annotations/src/data/models/plugin_state.dart';
import 'package:pdf_annotations/src/domain/entities/added_annotation.dart';
import 'package:pdf_annotations/src/domain/entities/line_annotation.dart';
import 'package:pdf_annotations/src/domain/entities/text_annotation.dart';
import 'package:pdf_annotations/src/utilities/enums.dart';
import 'package:pdf_annotations/src/utilities/errors.dart';

void main() {
  group('PluginState', () {
    late PluginState pluginState;

    setUp(() {
      pluginState = PluginState(
        savedAnnotationsJsonSuffix: 'test.json',
        initialOffset: const Offset(10, 20),
        initialAnnotationColour: Colors.blue,
        draggingTextFieldBackgroundColour: Colors.grey,
        initialFontSize: 24.0,
        initialFontFamily: 'Helvetica',
      );
    });

    test('should set initial values correctly', () {
      expect(pluginState.pdfOffsetNotifier.value, const Offset(10, 20));
      expect(pluginState.annotationColourNotifier.value, Colors.blue);
      expect(pluginState.draggingTextFieldBackgroundColor, Colors.grey);
      expect(pluginState.fontSizeNotifier.value, 24.0);
      expect(pluginState.fontFamilyNotifier.value, 'Helvetica');
      expect(pluginState.lineAnnotationsListNotifier.value, []);
    });

    test('should update streams correctly', () {
      expect(pluginState.textsStream, isNotNull);
      expect(pluginState.linesStream, isNotNull);
      expect(pluginState.currentLineStream, isNotNull);
    });

    test('should update notifiers correctly', () {
      pluginState.editMode = EditMode.text;
      expect(pluginState.editMode, EditMode.text);

      pluginState.textInsertionPointNotifier.value = const Offset(100, 200);
      expect(pluginState.textInsertionPoint, const Offset(100, 200));
    });

    test('should dispose streams', () {
      pluginState.dispose();
      // No direct way to check if streams are closed, but this ensures the method is called.
    });

    test('adding a line annotation enables undo when a listener is attached', () {
      final lineAnnotation = LineAnnotation(
        [const Offset(10, 10), const Offset(50, 50)],
        const Color(0xFFFF0000),
        2.0,
        true,
        'test-line-1',
      );

      expect(pluginState.lineAnnotationsListNotifier.value, isEmpty);
      expect(pluginState.undoEnabledNotifier.value, isFalse);

      void externalListener() {
        pluginState.updateUndoRedoEnabledState();
      }

      pluginState.lineAnnotationsListNotifier.addListener(externalListener);
      addTearDown(() => pluginState.lineAnnotationsListNotifier.removeListener(externalListener));

      pluginState.lineAnnotationsListNotifier.addAnnotations([lineAnnotation]);

      expect(pluginState.lineAnnotationsListNotifier.value, [lineAnnotation]);
      expect(pluginState.undoEnabledNotifier.value, isTrue);
      expect(pluginState.redoEnabledNotifier.value, isFalse);
    });

    test('setting an added line annotation to inactive in a list of 2 enables redo and undo', () {
      final lineAnnotation = LineAnnotation(
        [const Offset(10, 10), const Offset(50, 50)],
        const Color(0xFFFF0000),
        2.0,
        true,
        'test-line-1',
      );

      final lineAnnotation2 = LineAnnotation(
        [const Offset(100, 10), const Offset(50, 50)],
        const Color(0xFF00FF00),
        2.0,
        true,
        'test-line-2',
      );

      final lineAnnotation2Inactive = LineAnnotation(
        [const Offset(100, 10), const Offset(50, 50)],
        const Color(0xFF00FF00),
        2.0,
        false,
        'test-line-2',
      );

      expect(pluginState.lineAnnotationsListNotifier.value, isEmpty);
      expect(pluginState.undoEnabledNotifier.value, isFalse);
      expect(pluginState.redoEnabledNotifier.value, isFalse);

      void externalListener() {
        pluginState.updateUndoRedoEnabledState();
      }

      pluginState.lineAnnotationsListNotifier.addListener(externalListener);
      addTearDown(() => pluginState.lineAnnotationsListNotifier.removeListener(externalListener));

      pluginState.lineAnnotationsListNotifier.addAnnotations([lineAnnotation, lineAnnotation2]);
      pluginState.lineAnnotationsListNotifier.inactivateId('test-line-2');

      expect(pluginState.lineAnnotationsListNotifier.value, [
        lineAnnotation,
        lineAnnotation2Inactive,
      ]);
      expect(pluginState.undoEnabledNotifier.value, isTrue);
      expect(pluginState.redoEnabledNotifier.value, isTrue);
    });

    test('adding a text annotation enables undo when a listener is attached', () {
      final textAnnotation = TextAnnotation(
        'tester',
        'Roboto',
        24.0,
        12.0,
        Offset(100.0, 100.0),
        Colors.black,
        true,
        'test-text-1',
      );

      expect(pluginState.textAnnotationsListNotifier.value, isEmpty);
      expect(pluginState.undoEnabledNotifier.value, isFalse);

      void externalListener() {
        pluginState.updateUndoRedoEnabledState();
      }

      pluginState.textAnnotationsListNotifier.addListener(externalListener);
      addTearDown(() => pluginState.textAnnotationsListNotifier.removeListener(externalListener));

      pluginState.textAnnotationsListNotifier.addAnnotations([textAnnotation]);

      expect(pluginState.textAnnotationsListNotifier.value, [textAnnotation]);
      expect(pluginState.undoEnabledNotifier.value, isTrue);
      expect(pluginState.redoEnabledNotifier.value, isFalse);
    });

    test('setting an added text annotation to inactive enables redo and disables undo', () {
      final textAnnotation = TextAnnotation(
        'tester',
        'Roboto',
        24.0,
        12.0,
        Offset(100.0, 100.0),
        Colors.black,
        true,
        'test-text-1',
      );

      final textAnnotationInactive = TextAnnotation(
        'tester',
        'Roboto',
        24.0,
        12.0,
        Offset(100.0, 100.0),
        Colors.black,
        false,
        'test-text-1',
      );

      expect(pluginState.textAnnotationsListNotifier.value, isEmpty);
      expect(pluginState.undoEnabledNotifier.value, isFalse);
      expect(pluginState.redoEnabledNotifier.value, isFalse);

      void externalListener() {
        pluginState.updateUndoRedoEnabledState();
      }

      pluginState.textAnnotationsListNotifier.addListener(externalListener);
      addTearDown(() => pluginState.textAnnotationsListNotifier.removeListener(externalListener));

      pluginState.textAnnotationsListNotifier.addAnnotations([textAnnotation]);
      pluginState.textAnnotationsListNotifier.inactivateId('test-text-1');

      expect(pluginState.textAnnotationsListNotifier.value, [textAnnotationInactive]);
      expect(pluginState.undoEnabledNotifier.value, isFalse);
      expect(pluginState.redoEnabledNotifier.value, isTrue);
    });

    test(
      'added text annotation and line annotation and setting both to inactive enables redo and disables undo',
      () {
        final textAnnotation = TextAnnotation(
          'tester',
          'Roboto',
          24.0,
          12.0,
          Offset(100.0, 100.0),
          Colors.black,
          true,
          'test-text-1',
        );

        final lineAnnotation = LineAnnotation(
          [const Offset(10, 10), const Offset(50, 50)],
          const Color(0xFFFF0000),
          2.0,
          true,
          'test-line-1',
        );

        final textAnnotationInactive = TextAnnotation(
          'tester',
          'Roboto',
          24.0,
          12.0,
          Offset(100.0, 100.0),
          Colors.black,
          false,
          'test-text-1',
        );

        final lineAnnotationInactive = LineAnnotation(
          [const Offset(10, 10), const Offset(50, 50)],
          const Color(0xFFFF0000),
          2.0,
          false,
          'test-line-1',
        );

        expect(pluginState.undoEnabledNotifier.value, isFalse);
        expect(pluginState.redoEnabledNotifier.value, isFalse);

        void externalListener() {
          pluginState.updateUndoRedoEnabledState();
        }

        pluginState.textAnnotationsListNotifier.addListener(externalListener);
        pluginState.lineAnnotationsListNotifier.addListener(externalListener);
        addTearDown(() {
          pluginState.textAnnotationsListNotifier.removeListener(externalListener);
          pluginState.lineAnnotationsListNotifier.removeListener(externalListener);
        });

        pluginState.textAnnotationsListNotifier.addAnnotations([textAnnotation]);
        pluginState.lineAnnotationsListNotifier.addAnnotations([lineAnnotation]);
        pluginState.textAnnotationsListNotifier.inactivateId('test-text-1');
        pluginState.lineAnnotationsListNotifier.inactivateId('test-line-1');

        expect(pluginState.textAnnotationsListNotifier.value, [textAnnotationInactive]);
        expect(pluginState.lineAnnotationsListNotifier.value, [lineAnnotationInactive]);
        expect(pluginState.undoEnabledNotifier.value, isFalse);
        expect(pluginState.redoEnabledNotifier.value, isTrue);
      },
    );

    test('saveAnnotationsToJson should handle Failure', () async {
      final result = await pluginState.saveAnnotationsToJson(
        pdfPath: '', // Intentionally invalid path to trigger a failure in JsonAnnotationsRepository
        viewportPosition: Offset.zero,
        scaledOverlayWidth: 1.0,
        addedAnnotations: [],
      );
      expect(result, isA<Failure<SaveStateResult>>());
    });

    test('loadPreviousSavedJson should handle Failure', () async {
      final result = await pluginState.loadPreviousSavedJson(
        pdfPath: '', // Intentionally invalid path
        viewportPosition: Offset.zero,
        scaledOverlayWidth: 1.0,
        shortestSideEstimate: 1.0,
      );
      expect(result, isA<Failure<List<AddedAnnotation>>>());
    });

    testWidgets('PluginStateProvider updateShouldNotify returns true on new instances', (tester) async {
      final state1 = PluginState(
        savedAnnotationsJsonSuffix: 'test.json',
        initialOffset: const Offset(10, 20),
        initialAnnotationColour: Colors.blue,
        draggingTextFieldBackgroundColour: Colors.grey,
        initialFontSize: 24.0,
        initialFontFamily: 'Helvetica',
      );
      final state2 = PluginState(
        savedAnnotationsJsonSuffix: 'test.json',
        initialOffset: const Offset(10, 20),
        initialAnnotationColour: Colors.blue,
        draggingTextFieldBackgroundColour: Colors.grey,
        initialFontSize: 24.0,
        initialFontFamily: 'Helvetica',
      );

      final provider1 = PluginStateProvider(state1, child: const SizedBox());
      final provider2 = PluginStateProvider(state2, child: const SizedBox());

      expect(provider1.updateShouldNotify(provider2), isTrue); // They are distinct instances
    });
  });
}
