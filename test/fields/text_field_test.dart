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

  group('focus decoration', () {
    const fill = Color(0xffeeeeee);
    const borderColor = Color(0xff888888);
    const decoration = BoxDecoration(
      color: fill,
      border: Border.fromBorderSide(BorderSide(color: borderColor)),
      borderRadius: BorderRadius.all(Radius.circular(7.0)),
    );
    // A focused decoration with a fill of its own, as apps give it to keep
    // the field's box while focused.
    final focusedDecoration = kDefaultFocusedBorderDecoration.copyWith(
      color: fill,
    );

    Future<FocusNode> pumpField(
      WidgetTester tester, {
      bool enabled = true,
    }) async {
      final focusNode = FocusNode();
      addTearDown(focusNode.dispose);
      await tester.pumpWidget(
        MacosApp(
          home: MacosWindow(
            child: Center(
              child: SizedBox(
                width: 200,
                child: MacosTextField(
                  focusNode: focusNode,
                  enabled: enabled,
                  decoration: decoration,
                  focusedDecoration: focusedDecoration,
                ),
              ),
            ),
          ),
        ),
      );
      return focusNode;
    }

    Finder boxes() => find.descendant(
      of: find.byType(AnimatedContainer),
      matching: find.byType(DecoratedBox),
    );

    // The outer box holds the focus halo, the inner box the field.
    BoxDecoration outer(WidgetTester tester) =>
        tester.widget<DecoratedBox>(boxes().at(0)).decoration as BoxDecoration;
    BoxDecoration? inner(WidgetTester tester) =>
        tester.widget<DecoratedBox>(boxes().at(1)).decoration as BoxDecoration?;

    void expectPaintsNothing(BoxDecoration decoration) {
      expect(decoration.color?.a ?? 0, 0);
      expect(decoration.boxShadow, isNull);
      expect(decoration.gradient, isNull);
      final border = decoration.border! as Border;
      for (final side in [
        border.top,
        border.right,
        border.bottom,
        border.left,
      ]) {
        expect(side.color.a, 0);
      }
    }

    void expectFieldDecoration(BoxDecoration? decoration, Color expectedFill) {
      expect(decoration, isNotNull);
      expect(decoration!.color, isSameColorAs(expectedFill));
      final border = decoration.border! as Border;
      expect(border.top.color, isSameColorAs(borderColor));
      expect(border.top.width, 1.0);
    }

    testWidgets('unfocused, the outer box paints nothing', (tester) async {
      await pumpField(tester);
      expectPaintsNothing(outer(tester));
      expectFieldDecoration(inner(tester), fill);
    });

    testWidgets('focused, the field keeps its decoration inside the halo', (
      tester,
    ) async {
      final focusNode = await pumpField(tester);
      focusNode.requestFocus();
      await tester.pumpAndSettle();

      expectFieldDecoration(inner(tester), fill);
      final halo = outer(tester).border! as Border;
      expect(halo.top.width, 3.0);
      expect(halo.top.color.a, greaterThan(0));
    });

    testWidgets('the field has the same size and layout in both states', (
      tester,
    ) async {
      final focusNode = await pumpField(tester);
      final fieldSize = tester.getSize(find.byType(MacosTextField));
      final textRect = tester.getRect(find.byType(EditableText));

      focusNode.requestFocus();
      await tester.pumpAndSettle();

      expect(tester.getSize(find.byType(MacosTextField)), fieldSize);
      expect(tester.getRect(find.byType(EditableText)), textRect);
    });

    testWidgets('a disabled field shows the disabled fill and no rim', (
      tester,
    ) async {
      await pumpField(tester, enabled: false);
      expectPaintsNothing(outer(tester));
      expectFieldDecoration(inner(tester), const Color(0xfff6f6f9));
    });
  });
}
