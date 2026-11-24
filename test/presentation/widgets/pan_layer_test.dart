import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pdf_annotations/src/presentation/widgets/pan_layer.dart';

void main() {
  testWidgets('PanLayer builds correctly and triggers onDragStart on drag', (WidgetTester tester) async {
    final testKey = GlobalKey();
    DragStartDetails? receivedDetails;

    await tester.pumpWidget(
      SizedBox(
        width: 200,
        height: 200,
        child: PanLayer(
          gDKey: testKey,
          onDragStart: (details) {
            receivedDetails = details;
          },
        ),
      ),
    );

    expect(find.byType(RawGestureDetector), findsOneWidget);
    expect(find.byKey(testKey), findsOneWidget);

    final gesture = await tester.startGesture(const Offset(50, 50));
    // simulate long press
    await tester.pump(const Duration(milliseconds: 600));
    await gesture.moveBy(const Offset(20, 20));
    await gesture.up();
    await tester.pump();

    expect(receivedDetails, isNotNull);
    expect(receivedDetails!.globalPosition, equals(const Offset(50, 50)));
  });
}
