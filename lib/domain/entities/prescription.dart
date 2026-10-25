import 'package:equatable/equatable.dart';

/// Represents a spectacle prescription (one eye)
class Prescription extends Equatable {
  final double sphere;
  final double cylinder;
  final int axis;

  const Prescription({
    required this.sphere,
    required this.cylinder,
    required this.axis,
  });

  /// Returns formatted string: e.g. "+2.50 / -1.25 × 90"
  String get formatted {
    final s = sphere >= 0 ? '+${sphere.toStringAsFixed(2)}' : sphere.toStringAsFixed(2);
    final c = cylinder >= 0 ? '+${cylinder.toStringAsFixed(2)}' : cylinder.toStringAsFixed(2);
    return '$s / $c × $axis°';
  }

  String get sphereFormatted => sphere >= 0 ? '+${sphere.toStringAsFixed(2)} D' : '${sphere.toStringAsFixed(2)} D';
  String get cylinderFormatted => cylinder >= 0 ? '+${cylinder.toStringAsFixed(2)} D' : '${cylinder.toStringAsFixed(2)} D';

  /// Returns "Plano" for zero sphere
  String get sphereLabel => sphere == 0 ? 'Plano' : (sphere > 0 ? '+${sphere.toStringAsFixed(2)}' : sphere.toStringAsFixed(2));

  bool get isPlusCylinder => cylinder > 0;
  bool get isMinusCylinder => cylinder < 0;

  Prescription copyWith({double? sphere, double? cylinder, int? axis}) {
    return Prescription(
      sphere: sphere ?? this.sphere,
      cylinder: cylinder ?? this.cylinder,
      axis: axis ?? this.axis,
    );
  }

  factory Prescription.fromJson(Map<String, dynamic> json) => Prescription(
        sphere: (json['sphere'] as num).toDouble(),
        cylinder: (json['cylinder'] as num).toDouble(),
        axis: json['axis'] as int,
      );

  Map<String, dynamic> toJson() => {
        'sphere': sphere,
        'cylinder': cylinder,
        'axis': axis,
      };

  @override
  List<Object?> get props => [sphere, cylinder, axis];
}
