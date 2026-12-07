import 'package:flutter_test/flutter_test.dart';
import 'package:string_cache/string_cache.dart';
import 'package:flutter/material.dart';
import 'package:junkfood/l10n/app_localizations.dart';
import 'package:junkfood/ui/widgets/no_dish_widget.dart';

void main() {
  testWidgets('no_dish_component_displays_no_dish_text_when_no_dishes',
      (WidgetTester tester) async {
    // Arrange
    await tester.pumpWidget(
      const MaterialApp(
        localizationsDelegates: [
          SupabaseLocalizations.delegate,
          AppLocalizations.delegate,
        ],
        locale: Locale('en'),
        home: NoDishWidget(),
      ),
    );

    // Act
    final textFinder = find.text('Today\'s menu will be available at 13:00');

    // Assert
    expect(textFinder, findsOneWidget);
  });
}
