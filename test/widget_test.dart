import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:my_app/main.dart';

void main() {
  testWidgets('Retries the request, shows ten photos and opens details', (
    tester,
  ) async {
    var calls = 0;
    final client = MockClient((request) async {
      expect(request.method, 'GET');
      expect(request.url.host, 'api.thecatapi.com');
      expect(request.url.path, '/v1/images/search');
      expect(request.url.queryParameters['limit'], '10');

      if (++calls == 1) return http.Response('', 503);

      return http.Response(
        jsonEncode([
          for (var i = 0; i < 10; i++)
            {
              'id': 'cat-$i',
              'url': 'https://cdn2.thecatapi.com/images/cat-$i.jpg',
              'width': 500 + i,
              'height': 400,
            },
        ]),
        200,
      );
    });

    await tester.pumpWidget(MyApp(client: client));
    await tester.pumpAndSettle();
    expect(find.text('Не удалось загрузить фотографии'), findsOneWidget);

    await tester.tap(find.text('Повторить'));
    await tester.pumpAndSettle();
    expect(find.text('10 фото · The Cat API'), findsOneWidget);
    expect(
      tester
          .widget<SliverGrid>(find.byType(SliverGrid))
          .delegate
          .estimatedChildCount,
      10,
    );

    await tester.tap(find.text('500 × 400 px'));
    await tester.pumpAndSettle();
    expect(find.text('О фотографии'), findsOneWidget);
    expect(find.text('ID: cat-0'), findsOneWidget);

    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Обновить фотографии'));
    await tester.pumpAndSettle();
    expect(calls, 3);
    expect(find.text('10 фото · The Cat API'), findsOneWidget);
  });
}
