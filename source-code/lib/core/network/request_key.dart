import 'dart:math';

String generateRequestKey() {
  final random = Random.secure();

  return List.generate(16, (_) => random.nextInt(256))
      .map((n) => n.toRadixString(16).padLeft(2, '0'))
      .join();
}