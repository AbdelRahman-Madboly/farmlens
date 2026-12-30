import 'json_utils.dart';

class PredictionItem {
  final String className;
  final double prob;

  const PredictionItem({
    required this.className,
    required this.prob,
  });

  factory PredictionItem.fromJson(Map<String, dynamic> json) {
    return PredictionItem(
      className: (json['class'] ?? json['class_name'] ?? '').toString(),
      prob: asDouble(json['prob']),
    );
  }

  Map<String, dynamic> toJson() => {
        'class': className,
        'prob': prob,
      };
}
