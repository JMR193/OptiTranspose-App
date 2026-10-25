// ignore_for_file: avoid_print
import 'package:optitranspose/domain/entities/prescription.dart';
import 'package:optitranspose/domain/entities/transposition_result.dart';

void main() {
  print('--- Running OptiTranspose Verification ---');

  // Test 1: Simple Transposition (minus to plus cyl)
  const rx1 = Prescription(sphere: 2.00, cylinder: -1.50, axis: 75);
  final res1 = TranspositionCalculator.simple(rx1);
  assert(res1.transposed != null, 'Transposed prescription should not be null');
  assert(res1.transposed!.sphere == 0.50, 'Expected sphere 0.50, got ${res1.transposed!.sphere}');
  assert(res1.transposed!.cylinder == 1.50, 'Expected cylinder 1.50, got ${res1.transposed!.cylinder}');
  assert(res1.transposed!.axis == 165, 'Expected axis 165, got ${res1.transposed!.axis}');
  print('✅ Test 1 Passed: ${rx1.formatted} -> ${res1.transposed!.formatted}');

  // Test 2: Simple Transposition (plus to minus cyl with axis > 90)
  const rx2 = Prescription(sphere: 1.00, cylinder: 2.00, axis: 135);
  final res2 = TranspositionCalculator.simple(rx2);
  assert(res2.transposed!.sphere == 3.00, 'Expected sphere 3.00, got ${res2.transposed!.sphere}');
  assert(res2.transposed!.cylinder == -2.00, 'Expected cylinder -2.00, got ${res2.transposed!.cylinder}');
  assert(res2.transposed!.axis == 45, 'Expected axis 45, got ${res2.transposed!.axis}');
  print('✅ Test 2 Passed: ${rx2.formatted} -> ${res2.transposed!.formatted}');

  // Test 3: Spherical Equivalent
  const rx3 = Prescription(sphere: -3.00, cylinder: -2.00, axis: 180);
  final res3 = TranspositionCalculator.sphericalEquivalent(rx3);
  assert(res3.scalarResult == -4.00, 'Expected SE -4.00, got ${res3.scalarResult}');
  print('✅ Test 3 Passed: ${rx3.formatted} -> SE = ${res3.scalarResult} DS');

  // Test 4: Prescription Formatting
  const rx4 = Prescription(sphere: 2.50, cylinder: -1.25, axis: 90);
  assert(rx4.formatted == '+2.50 / -1.25 × 90°', 'Formatting mismatch: ${rx4.formatted}');
  print('✅ Test 4 Passed: Formatted = ${rx4.formatted}');

  print('🎉 ALL VERIFICATION TESTS PASSED SUCCESSFULLY! 🎉');
}
