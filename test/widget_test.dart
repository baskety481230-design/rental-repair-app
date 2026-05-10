import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rental_repair_app/shared/widgets/app_widgets.dart';

void main() {
  testWidgets('EmptyState renders title and subtitle', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: EmptyState(
            icon: Icons.search_off,
            title: 'タイトル',
            subtitle: 'サブタイトル',
          ),
        ),
      ),
    );

    expect(find.text('タイトル'), findsOneWidget);
    expect(find.text('サブタイトル'), findsOneWidget);
    expect(find.byIcon(Icons.search_off), findsOneWidget);
  });
}
