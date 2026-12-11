// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:text_pagination/text_pagination.dart';

import 'package:example/main.dart';

class _FakeAssetBundle extends CachingAssetBundle {
  @override
  Future<ByteData> load(String key) async => ByteData(0);

  @override
  Future<String> loadString(String key, {bool cache = true}) async {
    return List<String>.filled(40, 'Lorem ipsum dolor sit amet. ').join();
  }
}

void main() {
  testWidgets('Loads text and paginates on action tap', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      DefaultAssetBundle(
        bundle: _FakeAssetBundle(),
        child: const MyApp(),
      ),
    );

    expect(find.text('Flutter Demo Home Page'), findsOneWidget);
    expect(find.text('Loading...'), findsOneWidget);

    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();

    expect(find.text('Loading...'), findsNothing);
    expect(Pagination.pageLength(), greaterThan(0));
    expect(find.text(Pagination.pageText(0)), findsOneWidget);
  });
}
