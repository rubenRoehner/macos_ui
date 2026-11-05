import 'package:flutter_test/flutter_test.dart';
import 'package:macos_ui/macos_ui.dart';
import 'package:macos_ui/src/library.dart';

void main() {
  testWidgets('Entered text matches', (tester) async {
    const input = 'GroovinChip';
    final controller = TextEditingController();
    await tester.pumpWidget(
      MacosApp(
        home: MacosWindow(
          child: MacosScaffold(
            children: [
              ContentArea(
                builder: (context, _) {
                  return Center(child: MacosTextField(controller: controller));
                },
              ),
            ],
          ),
        ),
      ),
    );

    final textField = find.byType(MacosTextField);
    await tester.enterText(textField, input);
    expect(controller.text, input);
  });

  testWidgets('A disabled field in dark mode keeps the dark fill\'s alpha', (
    tester,
  ) async {
    await tester.pumpWidget(
      MacosApp(
        themeMode: ThemeMode.dark,
        darkTheme: MacosThemeData.dark(),
        home: const MacosWindow(
          child: Center(child: MacosTextField(enabled: false)),
        ),
      ),
    );

    // The field's own decoration is the one with the drop shadow.
    final fill = tester
        .widgetList<DecoratedBox>(
          find.descendant(
            of: find.byType(MacosTextField),
            matching: find.byType(DecoratedBox),
          ),
        )
        .map((box) => box.decoration as BoxDecoration)
        .singleWhere((decoration) => decoration.boxShadow != null)
        .color!;
    expect(fill, isSameColorAs(const Color.fromRGBO(255, 255, 255, 0.01)));
  });
}
