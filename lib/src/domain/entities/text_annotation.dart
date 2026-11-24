import 'package:equatable/equatable.dart';
import 'package:material_ui/material_ui.dart';

import '../../utilities/id_generator.dart';
import 'annotation_base.dart';

class TextAnnotation extends Equatable implements AnnotationBase {
  @override
  final String id;
  final String text;
  final String fontFamily;
  final double pdfFontSize;
  final double renderedFontSize;
  final Offset coordinate;
  final Offset originalCoordinate;
  final Color colour;
  @override
  final bool isActive;

  TextAnnotation(
    this.text,
    this.fontFamily,
    this.pdfFontSize,
    this.renderedFontSize,
    this.coordinate,
    this.colour, [
    this.isActive = true,
    String? id,
  ]) : id = id ?? generateId(),
       originalCoordinate = coordinate;

  TextAnnotation copyWith({
    String? id,
    String? text,
    String? fontFamily,
    double? pdfFontSize,
    double? renderedFontSize,
    Offset? coordinate,
    Color? colour,
    bool? isActive,
  }) {
    return TextAnnotation(
      text ?? this.text,
      fontFamily ?? this.fontFamily,
      pdfFontSize ?? this.pdfFontSize,
      renderedFontSize ?? this.renderedFontSize,
      coordinate ?? this.coordinate,
      colour ?? this.colour,
      isActive ?? this.isActive,
      id ?? this.id,
    );
  }

  @override
  Offset get primaryCoordinate => coordinate;

  Map<String, dynamic> toJson() => {
    'id': id,
    'text': text,
    'font_family': fontFamily,
    'pdf_font_size': pdfFontSize,
    'rendered_font_size': renderedFontSize,
    'coordinate': [coordinate.dx, coordinate.dy],
    'colour': colour.toARGB32(),
    'is_active': isActive,
  };

  Map<String, dynamic> toJsonWithTransform(Offset transform) {
    final transformedText = copyWith(coordinate: coordinate - transform);
    return transformedText.toJson();
  }

  factory TextAnnotation.fromJson(Map<String, dynamic> json) {
    final coordinatePoints = json['coordinate'] as List<dynamic>;
    return TextAnnotation(
      json['text'] as String,
      json['font_family'] as String? ?? json['font_name'] as String,
      json['pdf_font_size'] as double,
      json['rendered_font_size'] as double,
      Offset(coordinatePoints[0] as double, coordinatePoints[1] as double),
      Color(json['colour'] as int),
      json['is_active'] as bool,
      json['id'] as String,
    );
  }

  @override
  String toString() {
    return 'TextAnnotation{id: $id, text: $text, fontFamily: $fontFamily, pdfFontSize: $pdfFontSize, '
        'renderedFontSize $renderedFontSize, coordinate: $coordinate, colour: $colour, isActive: $isActive}';
  }

  @override
  List<Object?> get props => [
    id,
    text,
    fontFamily,
    pdfFontSize,
    renderedFontSize,
    coordinate,
    colour,
    isActive,
  ];
}
