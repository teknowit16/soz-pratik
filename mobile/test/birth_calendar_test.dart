import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soz_pratik/core/theme/soz_theme.dart';
import 'package:soz_pratik/features/profile/presentation/birth_date_field.dart';
import 'package:soz_pratik/l10n/generated/app_localizations.dart';

void main() {
  testWidgets('typing inserts dots and the popup is a calendar', (
    tester,
  ) async {
    final controller = TextEditingController();
    addTearDown(controller.dispose);
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('tr'),
        theme: sozTheme(),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: BirthDateField(
            controller: controller,
            onChanged: () {},
            calendarKey: const ValueKey('open-calendar'),
          ),
        ),
      ),
    );

    await tester.enterText(find.byType(TextField), '18121992');
    await tester.pump();
    expect(controller.text, '18.12.1992');

    await tester.tap(find.byKey(const ValueKey('open-calendar')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('birth-calendar')), findsOneWidget);
    expect(find.textContaining('1992'), findsWidgets);

    await tester.tap(find.byKey(const ValueKey('birth-calendar-day-15')));
    await tester.pumpAndSettle();
    expect(controller.text, '15.12.1992');
    expect(find.byKey(const ValueKey('birth-calendar')), findsNothing);
  });
}
