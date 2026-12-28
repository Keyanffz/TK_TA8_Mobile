import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

/// Meniru HP yang animasinya dimatikan.
void matikanAnimasi(WidgetTester tester) {
  tester.platformDispatcher.accessibilityFeaturesTestValue =
      const FakeAccessibilityFeatures(disableAnimations: true);
  addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
}

/// Getar yang diminta app, terisi terus selama test berjalan.
List<Object?> catatGetar(WidgetTester tester) {
  final getar = <Object?>[];
  final kurir = tester.binding.defaultBinaryMessenger;
  kurir.setMockMethodCallHandler(SystemChannels.platform, (panggilan) async {
    if (panggilan.method == 'HapticFeedback.vibrate') {
      getar.add(panggilan.arguments);
    }
    return null;
  });
  addTearDown(
    () => kurir.setMockMethodCallHandler(SystemChannels.platform, null),
  );
  return getar;
}

const getarPilihan = 'HapticFeedbackType.selectionClick';
const getarGalat = 'HapticFeedbackType.mediumImpact';
