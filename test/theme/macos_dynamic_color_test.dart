import 'package:flutter/cupertino.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:macos_ui/macos_ui.dart';

// The light and dark variants differ in every channel, alpha included.
const _light = Color(0xfff6f6f9);
const _dark = Color.fromRGBO(255, 255, 255, 0.01);
const _dynamic = CupertinoDynamicColor.withBrightness(
  color: _light,
  darkColor: _dark,
);

Future<Color> _resolve(WidgetTester tester, Brightness brightness) async {
  late Color resolved;
  await tester.pumpWidget(
    MacosTheme(
      data: MacosThemeData(brightness: brightness),
      child: Builder(
        builder: (context) {
          resolved = MacosDynamicColor.resolve(_dynamic, context);
          return const SizedBox();
        },
      ),
    ),
  );
  return resolved;
}

void main() {
  group('MacosDynamicColor.resolve', () {
    testWidgets('gives the light color in light mode', (tester) async {
      final resolved = await _resolve(tester, Brightness.light);
      expect(resolved, isSameColorAs(_light));
      expect(resolved.toARGB32(), _light.toARGB32());
    });

    testWidgets('gives the dark color, alpha included, in dark mode', (
      tester,
    ) async {
      final resolved = await _resolve(tester, Brightness.dark);
      expect(resolved.a, _dark.a);
      expect(resolved, isSameColorAs(_dark));
      expect(resolved.toARGB32(), _dark.toARGB32());
    });

    testWidgets('derives new colors from the resolved color', (tester) async {
      final resolved = await _resolve(tester, Brightness.dark);
      expect(
        resolved.withValues(alpha: 0.5),
        isSameColorAs(_dark.withValues(alpha: 0.5)),
      );
      expect(resolved.withAlpha(128), isSameColorAs(_dark.withAlpha(128)));
      expect(resolved.computeLuminance(), _dark.computeLuminance());
    });

    testWidgets('keeps the variants of the dynamic color', (tester) async {
      final resolved = await _resolve(tester, Brightness.dark);
      expect(resolved, isA<CupertinoDynamicColor>());
      resolved as CupertinoDynamicColor;
      expect(resolved.color, _light);
      expect(resolved.darkColor, _dark);
    });

    testWidgets('light and dark resolutions are not equal', (tester) async {
      final light = await _resolve(tester, Brightness.light);
      final dark = await _resolve(tester, Brightness.dark);
      expect(light == dark, isFalse);
    });
  });
}
