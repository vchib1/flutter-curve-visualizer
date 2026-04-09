import 'package:flutter_curve_visualizer/model/curve_model.dart';

class GraphSettings {
  final String selectedCategory;
  final CurveModel selectedCurve;
  final bool enableAxisLines;
  final bool enableCurveOutline;
  final bool enableValueVerticalLine;
  final int animationTime;

  const GraphSettings({
    required this.selectedCategory,
    required this.selectedCurve,
    required this.enableAxisLines,
    required this.enableCurveOutline,
    required this.enableValueVerticalLine,
    required this.animationTime,
  });

  factory GraphSettings.init() {
    return GraphSettings(
      selectedCategory: CurveModel.list.keys.first,
      selectedCurve: CurveModel.list.values.first.first,
      enableAxisLines: true,
      enableCurveOutline: true,
      enableValueVerticalLine: true,
      animationTime: 2,
    );
  }

  GraphSettings copyWith({
    String? selectedCategory,
    CurveModel? selectedCurve,
    bool? enableAxisLines,
    bool? enableCurveOutline,
    bool? enableValueVerticalLine,
    int? animationTime,
  }) {
    return GraphSettings(
      selectedCategory: selectedCategory ?? this.selectedCategory,
      selectedCurve: selectedCurve ?? this.selectedCurve,
      enableAxisLines: enableAxisLines ?? this.enableAxisLines,
      enableCurveOutline: enableCurveOutline ?? this.enableCurveOutline,
      enableValueVerticalLine:
          enableValueVerticalLine ?? this.enableValueVerticalLine,
      animationTime: animationTime ?? this.animationTime,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'selectedCategory': selectedCategory,
      'selectedCurve': selectedCurve.toMap(),
      'enableAxisLines': enableAxisLines,
      'enableCurveOutline': enableCurveOutline,
      'enableValueVerticalLine': enableValueVerticalLine,
      'animationTime': animationTime,
    };
  }

  factory GraphSettings.fromMap(Map<String, dynamic> map) {
    return GraphSettings(
      selectedCategory: map['selectedCategory'] as String,
      selectedCurve: CurveModel.fromMap(
        map['selectedCurve'] as Map<String, dynamic>,
      ),
      enableAxisLines: map['enableAxisLines'],
      enableCurveOutline: map['enableCurveOutline'],
      enableValueVerticalLine: map['enableValueVerticalLine'],
      animationTime: map['animationTime'] as int,
    );
  }
}
