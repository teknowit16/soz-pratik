import 'dart:convert';

import 'package:soz_pratik/core/data/local_database.dart';

import '../domain/session_review.dart';

/// Stores session reviews as `coach.insights.v1`, newest first.
abstract interface class SessionReviewRepository {
  Future<List<SessionReview>> load();

  Future<List<SessionReview>> save(List<SessionReview> reviews);
}

class LocalSessionReviewRepository implements SessionReviewRepository {
  const LocalSessionReviewRepository(this.database);

  static const key = 'coach.insights.v1';
  static const maxReviews = 50;

  final LocalDatabase database;

  @override
  Future<List<SessionReview>> load() async {
    final stored = await database.read(key);
    if (stored == null) return const [];
    final Object? json;
    try {
      json = jsonDecode(stored);
    } on FormatException {
      return const [];
    }
    if (json is! Map) return const [];
    final raw = json['reviews'];
    if (raw is! List) return const [];
    return [
      for (final item in raw)
        if (item is Map) ?SessionReview.decode(item),
    ].take(maxReviews).toList();
  }

  @override
  Future<List<SessionReview>> save(List<SessionReview> reviews) async {
    final kept = reviews.take(maxReviews).toList();
    await database.write(
      key,
      jsonEncode({
        'version': 1,
        'reviews': [for (final review in kept) review.toJson()],
      }),
    );
    return kept;
  }
}
