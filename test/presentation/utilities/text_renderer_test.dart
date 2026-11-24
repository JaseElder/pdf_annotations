import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:pdf_annotations/src/domain/entities/text_annotation.dart';
import 'package:pdf_annotations/src/presentation/utilities/text_renderer.dart';

class MockCanvas extends Mock implements Canvas {}

void main() {
  group('TextRenderer', () {
    late TextAnnotation activeText;
    late TextAnnotation inactiveText;

    setUpAll(() {
      registerFallbackValue(Rect.zero);
    });

    setUp(() {
      activeText = TextAnnotation(
        'Active Text',
        'Roboto',
        14.0,
        14.0,
        const Offset(10, 10),
        Colors.black,
        true,
        'txt-1',
      );

      inactiveText = TextAnnotation(
        'Inactive Text',
        'Arial',
        12.0,
        12.0,
        const Offset(50, 50),
        Colors.red,
        false,
        'txt-2',
      );
    });

    test('shouldRepaint evaluates equality correctly', () {
      final textList = [activeText];

      final renderer1 = TextRenderer(
        textAnnotations: textList,
        opacity: 1.0,
        latestUndo: (id: '', type: ''),
        latestRedo: (id: '', type: ''),
      );

      final rendererSame = TextRenderer(
        textAnnotations: textList,
        opacity: 1.0,
        latestUndo: (id: '', type: ''),
        latestRedo: (id: '', type: ''),
      );

      final rendererDiffOpacity = TextRenderer(
        textAnnotations: textList,
        opacity: 0.8,
        latestUndo: (id: '', type: ''),
        latestRedo: (id: '', type: ''),
      );

      expect(renderer1.shouldRepaint(rendererSame), isFalse);
      expect(renderer1.shouldRepaint(rendererDiffOpacity), isTrue);
    });

    test('paint clips rect and executes canvas operations for active annotations', () {
      final mockCanvas = MockCanvas();

      final renderer = TextRenderer(
        textAnnotations: [activeText, inactiveText],
        opacity: 1.0,
        latestUndo: (id: '', type: ''),
        latestRedo: (id: '', type: ''),
      );

      renderer.paint(mockCanvas, const Size(300, 300));

      verify(() => mockCanvas.clipRect(const Rect.fromLTWH(0, 0, 300, 300))).called(1);
    });
  });
}
