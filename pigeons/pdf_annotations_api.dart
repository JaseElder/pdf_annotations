import 'package:pigeon/pigeon.dart';

@ConfigurePigeon(
  PigeonOptions(
    dartOut: 'lib/generated/pdf_annotations_api.dart',
    kotlinOut: 'android/src/main/kotlin/com/loucheindustries/pdf_annotations/PdfAnnotations.g.kt',
    kotlinOptions: KotlinOptions(
      package: 'com.loucheindustries.pdf_annotations',
      appDirectory: './example',
    ),
    swiftOut: 'ios/pdf_annotations/Sources/pdf_annotations/PdfAnnotations.g.swift',
    swiftOptions: SwiftOptions(errorClassName: 'AnnotationsError'),
    copyrightHeader: 'pigeons/copyright_header.txt',
  ),
)
class DrawingPathData {
  List<List<double>> path;
  List<double> colour;
  double width;

  DrawingPathData({
    required this.path,
    required this.colour,
    required this.width,
  });
}

class TextAnnotationData {
  String textString;
  String fontName;
  double fontSize;
  List<double> coordinate;
  List<double> colour;

  TextAnnotationData({
    required this.textString,
    required this.fontName,
    required this.fontSize,
    required this.coordinate,
    required this.colour,
  });
}

class AnnotationData {
  String fileName;
  List<DrawingPathData>? drawingPaths;
  List<TextAnnotationData>? textAnnotations;
  double pdfPageWidth;
  double pdfPageHeight;

  AnnotationData({
    required this.fileName,
    required this.drawingPaths,
    required this.textAnnotations,
    required this.pdfPageWidth,
    required this.pdfPageHeight,
  });
}

@HostApi()
abstract class PdfAnnotationsApi {
  @TaskQueue(type: TaskQueueType.serialBackgroundThread)
  bool registerFonts(List<String> fontList);

  @TaskQueue(type: TaskQueueType.serialBackgroundThread)
  bool addAnnotations(AnnotationData annotationData);

  @TaskQueue(type: TaskQueueType.serialBackgroundThread)
  bool undoAnnotation(String fileName, int pageNo);
}
