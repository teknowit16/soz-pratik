import 'dart:io';

import 'arb_merge.dart';

/// Usage: `dart run tool/merge_arb.dart [--check]`
///
/// Without flags, rewrites `lib/l10n/arb/app_<locale>.arb`. With `--check`,
/// exits non-zero when the merged files are stale or a part is invalid.
void main(List<String> args) {
  final check = args.contains('--check');
  final result = mergeArbParts(Directory(partsPath));
  if (!result.isValid) {
    stderr.writeln('ARB parts are invalid:');
    for (final error in result.errors) {
      stderr.writeln('  - $error');
    }
    exitCode = 1;
    return;
  }

  var stale = false;
  for (final MapEntry(key: name, value: content) in result.outputs.entries) {
    final file = File('$outputPath/$name');
    final current = file.existsSync() ? file.readAsStringSync() : null;
    if (current == content) continue;
    if (check) {
      stderr.writeln('$outputPath/$name is stale; run tool/merge_arb.dart');
      stale = true;
    } else {
      file
        ..createSync(recursive: true)
        ..writeAsStringSync(content);
      stdout.writeln('wrote $outputPath/$name');
    }
  }
  if (stale) exitCode = 1;
}
