import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soz_pratik/core/theme/soz_theme.dart';
import 'package:soz_pratik/features/curriculum/curriculum.dart';
import 'package:soz_pratik/features/curriculum/data/curriculum_repository.dart';
import 'package:soz_pratik/features/exercises/exercises.dart';
import 'package:soz_pratik/features/progress/progress.dart';

void main() {
  testWidgets(
    'breathing pauses, completes, saves, and unlocks the next lesson',
    (tester) async {
      final progress = _FakeProgressNotifier(failFirstWrite: true);
      await _pumpApp(tester, progress, const LearningPathScreen());

      expect(find.text('1 / 4 ders'), findsOneWidget);
      expect(find.text('Önceki dersi tamamla'), findsNWidgets(2));
      await tester.tap(find.text('Yumuşak ses başlangıcı'));
      await tester.pumpAndSettle();
      expect(find.byType(LessonDetailScreen), findsNothing);

      await tester.tap(find.text('Nefesle başla'));
      await tester.pumpAndSettle();
      expect(find.text('DERS 02 / 04'), findsOneWidget);
      await tester.tap(find.text('Egzersize başla'));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      expect(find.text('1. TUR / 3'), findsOneWidget);
      expect(find.text('Mikrofon kapalı · Kayıt yapılmıyor'), findsOneWidget);

      await tester.tap(find.text('Duraklat'));
      await tester.pump();
      await tester.pump(const Duration(seconds: 40));
      expect(find.text('Devam et'), findsOneWidget);
      expect(find.text('1. TUR / 3'), findsOneWidget);
      expect(progress.writes, isEmpty);

      await tester.tap(find.text('Devam et'));
      await tester.pump();
      await tester.pump(const Duration(seconds: 36));
      await tester.pumpAndSettle();
      expect(find.text('Egzersiz özeti'), findsOneWidget);
      expect(find.text('3 / 3 tur tamamlandı'), findsOneWidget);
      expect(find.text('Yeniden kaydet'), findsOneWidget);
      expect(find.text('Sonraki derse geç'), findsNothing);

      await tester.tap(find.text('Yeniden kaydet'));
      await tester.pumpAndSettle();
      expect(progress.writes.single.lessonId, 'nefesle-basla');
      expect(progress.writes.single.minutes, 3);
      expect(find.text('Sıradaki ders açıldı'), findsOneWidget);
      await tester.tap(find.text('Sonraki derse geç'));
      await tester.pumpAndSettle();
      expect(find.text('Yumuşak ses başlangıcı'), findsOneWidget);
      expect(find.text('DERS 03 / 04'), findsOneWidget);
    },
  );

  testWidgets(
    'catalog filters reading and shows the actual text before recording',
    (tester) async {
      final progress = _FakeProgressNotifier();
      await _pumpApp(tester, progress, const ExerciseCatalogScreen());

      await tester.tap(find.text('Okuma'));
      await tester.pumpAndSettle();
      expect(find.text('4–4–4 nefes döngüsü'), findsNothing);
      await tester.tap(find.text('İlk kelimem'));
      await tester.pumpAndSettle();
      expect(find.text('Okuma metni'), findsOneWidget);
      expect(find.textContaining('Bugün nasılsın?'), findsOneWidget);
      expect(find.text('Kayıt ekranına geç'), findsOneWidget);
      expect(progress.writes, isEmpty);
    },
  );
}

Future<void> _pumpApp(
  WidgetTester tester,
  _FakeProgressNotifier progress,
  Widget home,
) async {
  tester.view.physicalSize = const Size(390, 844);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  final tracks = await tester.runAsync(
    () => CurriculumRepository(rootBundle).load(),
  );
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        curriculumProvider.overrideWithBuild((_, _) async => tracks!),
        progressProvider.overrideWith(() => progress),
      ],
      child: MaterialApp(theme: sozTheme(), home: home),
    ),
  );
  await tester.pumpAndSettle();
}

class _FakeProgressNotifier extends ProgressNotifier {
  _FakeProgressNotifier({this.failFirstWrite = false});

  final bool failFirstWrite;
  final List<PracticeEntry> writes = [];
  int _attempts = 0;

  @override
  Future<PracticeProgress> build() async => const PracticeProgress();

  @override
  Future<void> completeLesson(
    String lessonId, {
    required String title,
    required int minutes,
  }) async {
    if (++_attempts == 1 && failFirstWrite) {
      throw StateError('Test write failure');
    }
    writes.add(
      PracticeEntry(
        lessonId: lessonId,
        title: title,
        minutes: minutes,
        completedAt: DateTime(2026, 12, 12),
      ),
    );
    state = AsyncData(PracticeProgress(entries: List.unmodifiable(writes)));
  }
}
