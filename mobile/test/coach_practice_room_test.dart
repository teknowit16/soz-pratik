import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soz_pratik/core/theme/soz_theme.dart';
import 'package:soz_pratik/features/coach/coach.dart';
import 'package:soz_pratik/features/profile/profile.dart';
import 'package:soz_pratik/features/progress/progress.dart';

void main() {
  testWidgets('dar ekranda demo, gönderme, devam ve ilerleme kaydı', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 680);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final progress = _FakeProgress();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          adultProfileProvider.overrideWithValue(false),
          progressRepositoryProvider.overrideWithValue(progress),
        ],
        child: MaterialApp(theme: sozTheme(), home: const PracticeRoomScreen()),
      ),
    );
    expect(find.text('Telefon görüşmesi'), findsOneWidget);
    expect(find.text('Çevrimdışı demo'), findsOneWidget);
    expect(find.textContaining('canlı yapay zekâ'), findsOneWidget);
    expect(find.text('Çevrimiçi yanıt seçimi'), findsNothing);

    await tester.enterText(
      find.byType(TextField),
      'Merhaba, randevu almak için arıyorum.',
    );
    await tester.pump();
    await tester.tap(find.byTooltip('Gönder'));
    await tester.pump();
    expect(find.text('Yanıt hazırlanıyor…'), findsOneWidget);
    await tester.pumpAndSettle();
    expect(find.text('Tabii, randevu için yardımcı olayım.'), findsOneWidget);
    expect(find.text('Devam et'), findsOneWidget);
    expect(find.byType(TextField), findsNothing);

    await tester.tap(find.text('Devam et'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Bu adımı atla'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Bu adımı atla'));
    await tester.pumpAndSettle();

    expect(find.textContaining('1/3 adıma yanıt verdin'), findsOneWidget);
    expect(find.textContaining('İlerlemen kaydedildi'), findsOneWidget);
    expect(progress.entries.single.kind, PracticeKind.coach);
    expect(progress.entries.single.activityId, 'phone');
    expect(progress.entries.single.minutes, 1);
    await tester.tap(find.text('Yeniden pratik yap'));
    await tester.pumpAndSettle();
    expect(find.text('Adım 1 / 3'), findsOneWidget);
    expect(progress.entries, hasLength(1));
  });

  testWidgets('kafe rotası ve oturumluk çevrimiçi onay', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          adultProfileProvider.overrideWithValue(true),
          coachEndpointProvider.overrideWith(
            (ref) async => Uri.parse('https://coach.example.com/replies'),
          ),
        ],
        child: MaterialApp(
          theme: sozTheme(),
          home: const PracticeRoomScreen(cafe: true),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Kafede sipariş'), findsOneWidget);
    expect(find.text('Hoş geldiniz! Ne içmek istersiniz?'), findsOneWidget);
    expect(
      tester.widget<SwitchListTile>(find.byType(SwitchListTile)).value,
      false,
    );

    await tester.tap(find.text('Çevrimiçi yanıt seçimi'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Yazdığın mesaj gönderilmez'), findsOneWidget);
    await tester.tap(find.text('Vazgeç'));
    await tester.pumpAndSettle();
    expect(
      tester.widget<SwitchListTile>(find.byType(SwitchListTile)).value,
      false,
    );

    await tester.tap(find.text('Çevrimiçi yanıt seçimi'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('İzin ver'));
    await tester.pumpAndSettle();
    expect(
      tester.widget<SwitchListTile>(find.byType(SwitchListTile)).value,
      true,
    );
    expect(find.text('Çevrimiçi yanıt seçimi açık'), findsOneWidget);
  });
}

class _FakeProgress implements ProgressRepository {
  final entries = <PracticeEntry>[];

  @override
  Future<PracticeProgress> load() async => PracticeProgress(entries: entries);

  @override
  Future<PracticeProgress> add(PracticeEntry entry) async {
    entries.add(entry);
    return load();
  }

  @override
  Future<PracticeProgress> setWeeklyTarget(int minutes) async =>
      PracticeProgress(entries: entries, weeklyTarget: minutes);
}
