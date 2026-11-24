import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pdf_annotations/src/domain/entities/line_annotation.dart';
import 'package:pdf_annotations/src/domain/entities/text_annotation.dart';
import 'package:pdf_annotations/src/presentation/utilities/drawing_renderer.dart';
import 'package:pdf_annotations/src/presentation/utilities/text_renderer.dart';
import 'package:pdf_annotations/src/utilities/enums.dart';

void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();

    final fontLoader = FontLoader('WorkSans');
    final fontFile = File('example/fonts/WorkSans-Regular.ttf');
    final fontBytes = await fontFile.readAsBytes();
    fontLoader.addFont(Future.value(ByteData.view(fontBytes.buffer)));
    await fontLoader.load();
  });

  group('Golden Rendering Tests', () {
    testWidgets('DrawingRenderer paints smooth high quality curved line', (WidgetTester tester) async {
      final lineAnnotation = LineAnnotation(
        [
          const Offset(20, 20),
          const Offset(100, 80),
          const Offset(180, 20),
          const Offset(250, 100),
        ],
        Colors.blue,
        5.0,
        true,
        'golden-line-1',
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Center(
              child: SizedBox(
                width: 300,
                height: 200,
                child: CustomPaint(
                  key: const Key('drawing_canvas'),
                  painter: DrawingRenderer(
                    lineAnnotations: [lineAnnotation],
                    annotationQuality: QualityValue.high,
                  ),
                ),
              ),
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();
      await expectLater(
        find.byKey(const Key('drawing_canvas')),
        matchesGoldenFile('goldens/drawing_renderer_curved_line.png'),
      );
    });

    testWidgets('TextRenderer paints text annotation accurately on canvas', (WidgetTester tester) async {
      final textAnnotation = TextAnnotation(
        'Golden Sample Text',
        'WorkSans',
        16.0,
        20.0,
        const Offset(20, 40),
        Colors.purple,
        true,
        'golden-text-1',
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Center(
              child: SizedBox(
                width: 300,
                height: 100,
                child: CustomPaint(
                  key: const Key('text_canvas'),
                  painter: TextRenderer(
                    textAnnotations: [textAnnotation],
                    opacity: 1.0,
                    latestUndo: (id: '', type: ''),
                    latestRedo: (id: '', type: ''),
                  ),
                ),
              ),
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();
      await expectLater(
        find.byKey(const Key('text_canvas')),
        matchesGoldenFile('goldens/text_renderer_accurate.png'),
      );
    });
  });
}
