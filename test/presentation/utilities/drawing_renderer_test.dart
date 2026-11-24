import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:pdf_annotations/src/domain/entities/line_annotation.dart';
import 'package:pdf_annotations/src/presentation/utilities/drawing_renderer.dart';
import 'package:pdf_annotations/src/utilities/enums.dart';

class MockCanvas extends Mock implements Canvas {}

void main() {
  group('DrawingRenderer', () {
    late LineAnnotation line1;
    late LineAnnotation line2;

    setUpAll(() {
      registerFallbackValue(Rect.zero);
      registerFallbackValue(Path());
      registerFallbackValue(Paint());
    });

    setUp(() {
      line1 = LineAnnotation(
        [const Offset(10, 10), const Offset(50, 50), const Offset(100, 50)],
        Colors.red,
        2.0,
        true,
        'line-1',
      );
      line2 = LineAnnotation(
        [const Offset(0, 0), const Offset(20, 20)],
        Colors.blue,
        3.0,
        false,
        'line-2',
      );
    });

    test('shouldRepaint returns true when properties change', () {
      final lineList = [line1];

      final renderer1 = DrawingRenderer(
        lineAnnotations: lineList,
        annotationQuality: QualityValue.low,
        opacity: 1.0,
      );

      final rendererSame = DrawingRenderer(
        lineAnnotations: lineList,
        annotationQuality: QualityValue.low,
        opacity: 1.0,
      );

      final rendererDiffOpacity = DrawingRenderer(
        lineAnnotations: lineList,
        annotationQuality: QualityValue.low,
        opacity: 0.5,
      );

      final rendererDiffQuality = DrawingRenderer(
        lineAnnotations: lineList,
        annotationQuality: QualityValue.high,
        opacity: 1.0,
      );

      final rendererDiffLines = DrawingRenderer(
        lineAnnotations: [line1, line2],
        annotationQuality: QualityValue.low,
        opacity: 1.0,
      );

      expect(renderer1.shouldRepaint(rendererSame), isFalse);
      expect(renderer1.shouldRepaint(rendererDiffOpacity), isTrue);
      expect(renderer1.shouldRepaint(rendererDiffQuality), isTrue);
      expect(renderer1.shouldRepaint(rendererDiffLines), isTrue);
    });

    test('paint clips rect and draws path with expected paint attributes on canvas', () {
      final mockCanvas = MockCanvas();

      final renderer = DrawingRenderer(
        lineAnnotations: [line1],
        annotationQuality: QualityValue.high,
      );

      renderer.paint(mockCanvas, const Size(200, 200));

      verify(() => mockCanvas.clipRect(const Rect.fromLTWH(0, 0, 200, 200))).called(1);
      final captured = verify(() => mockCanvas.drawPath(any(), captureAny())).captured;
      final paint = captured.single as Paint;

      expect(paint.strokeWidth, equals(2.0));
      expect(paint.style, equals(PaintingStyle.stroke));
    });
  });
}
