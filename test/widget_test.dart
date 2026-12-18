import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:my_app/main.dart';

void main() {
  testWidgets('Six icon tiles reflow with the screen width', (tester) async {
    await tester.binding.setSurfaceSize(const Size(390, 700));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(const MyApp());

    expect(
      find.descendant(
        of: find.byType(AppBar),
        matching: find.text(studentName),
      ),
      findsOneWidget,
    );

    final wrap = find.byType(Wrap);
    expect(wrap, findsOneWidget);

    final tiles = find.descendant(of: wrap, matching: find.byType(Container));
    expect(tiles, findsNWidgets(6));
    expect(
      find.descendant(of: wrap, matching: find.byType(Icon)),
      findsNWidgets(6),
    );

    final containers = tester.widgetList<Container>(tiles);
    expect(containers.map((tile) => tile.margin).toSet(), {
      const EdgeInsets.all(6),
    });
    expect(
      containers
          .map((tile) => (tile.decoration as BoxDecoration).color)
          .toSet(),
      hasLength(6),
    );

    expect(
      tester.getTopLeft(tiles.last).dy,
      greaterThan(tester.getTopLeft(tiles.first).dy),
    );

    await tester.binding.setSurfaceSize(const Size(760, 700));
    await tester.pumpAndSettle();

    expect(tester.getTopLeft(tiles.last).dy, tester.getTopLeft(tiles.first).dy);
  });
}
