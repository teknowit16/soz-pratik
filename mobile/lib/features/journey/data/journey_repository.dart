import 'dart:convert';

import 'package:flutter/services.dart';

import '../domain/journey_models.dart';
import 'journey_parser.dart';

/// Loads the curriculum from `assets/journey/`.
final class JourneyRepository {
  const JourneyRepository(this.bundle);

  static const directory = 'assets/journey';
  static const indexFile = 'journey.json';

  final AssetBundle bundle;

  Future<JourneyCatalog> load() async {
    final index = await bundle.loadString('$directory/$indexFile');
    final decoded = jsonDecode(index);
    final names = <String>{
      if (decoded case {'sources': final String sources}) sources,
      if (decoded case {'galaxies': final List<Object?> galaxies})
        ...galaxies.whereType<String>(),
    };
    final files = <String, String>{
      for (final name in names)
        name: await bundle.loadString('$directory/$name'),
    };
    return JourneyParser.parse(index: index, files: files);
  }
}
