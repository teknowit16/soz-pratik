import 'dart:io';
import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:soz_pratik/core/l10n/l10n.dart';

import '../tool/arb_merge.dart';

void main() {
  test('ARB parts are valid and the merged files are up to date', () {
    final result = mergeArbParts(Directory(partsPath));
    expect(result.errors, isEmpty);
    for (final MapEntry(key: name, value: content) in result.outputs.entries) {
      expect(
        File('$outputPath/$name').readAsStringSync(),
        content,
        reason: '$name is stale; run `dart run tool/merge_arb.dart`',
      );
    }
  });

  test('merge reports missing translations and placeholder drift', () {
    final dir = Directory.systemTemp.createTempSync('arb');
    addTearDown(() => dir.deleteSync(recursive: true));
    File('${dir.path}/demo_tr.arb').writeAsStringSync('''
{
  "demoHello": "Merhaba {name}",
  "@demoHello": {"description": "x", "placeholders": {"name": {}}},
  "demoBye": "Hoşça kal",
  "@demoBye": {"description": "y"},
  "wrongPrefix": "x",
  "@wrongPrefix": {"description": "z"}
}''');
    File('${dir.path}/demo_en.arb').writeAsStringSync('''
{"demoHello": "Hello {who}", "wrongPrefix": "x"}''');

    final errors = mergeArbParts(dir).errors.join('\n');
    expect(errors, contains('wrongPrefix'));
    expect(errors, contains('missing [demoBye]'));
    expect(errors, contains('"demoHello" uses [who]'));
  });

  test('plural branches are not mistaken for placeholders', () {
    final dir = Directory.systemTemp.createTempSync('arb');
    addTearDown(() => dir.deleteSync(recursive: true));
    File('${dir.path}/demo_tr.arb').writeAsStringSync('''
{
  "demoCount": "{count} dk",
  "@demoCount": {"description": "x", "placeholders": {"count": {"type": "int"}}}
}''');
    File('${dir.path}/demo_en.arb').writeAsStringSync('''
{"demoCount": "{count, plural, =1{minute} other{{count} minutes}}"}''');
    expect(mergeArbParts(dir).errors, isEmpty);
  });

  test(
    'device locales resolve to Turkish, English or the English fallback',
    () {
      expect(resolveAppLocale(const [Locale('tr', 'TR')]), const Locale('tr'));
      expect(
        resolveAppLocale(const [Locale('de'), Locale('en')]),
        const Locale('en'),
      );
      expect(resolveAppLocale(const [Locale('fr')]), const Locale('en'));
      expect(resolveAppLocale(null), const Locale('en'));
    },
  );

  test('both locales ship translations for every message', () async {
    final tr = await AppLocalizations.delegate.load(const Locale('tr'));
    final en = await AppLocalizations.delegate.load(const Locale('en'));
    expect(tr.commonMinutes(5), '5 dk');
    expect(en.commonMinutes(1), '1 min');
    expect(en.commonMinutes(5), '5 min');
    expect(tr.commonLevelNumber(3), 'Seviye 3');
    expect(en.commonLevelNumber(3), 'Level 3');
  });
}
