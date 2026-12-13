import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../domain/take_store.dart';
import 'file_take_store.dart';

/// Takes live in the private app-support directory (kept until deleted);
/// drafts live in the cache directory, which the system may clear.
TakeStore createTakeStore({required bool drafts}) => FileTakeStore(
  () async => Directory(
    p.join(
      (await (drafts
              ? getTemporaryDirectory()
              : getApplicationSupportDirectory()))
          .path,
      drafts ? 'soz-drafts' : 'soz-recordings',
    ),
  ),
  keepsTakesAfterSession: !drafts,
);

Future<bool> microphoneApiAvailable() async => true;
