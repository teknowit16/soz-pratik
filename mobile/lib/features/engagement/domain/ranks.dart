import 'package:flutter/foundation.dart';

/// Space-themed ranks. Thresholds are total XP, inclusive.
enum ExplorerRank {
  stardust(0),
  observer(40),
  scout(120),
  wayfinder(250),
  pilot(450),
  captain(750),
  explorer(1200),
  voyager(1800),
  constellation(2600),
  lightyear(4000);

  const ExplorerRank(this.minXp);

  final int minXp;

  ExplorerRank? get next {
    final index = ExplorerRank.values.indexOf(this);
    final following = index + 1;
    if (following >= ExplorerRank.values.length) return null;
    return ExplorerRank.values[following];
  }

  static ExplorerRank forXp(int xp) {
    final safe = xp < 0 ? 0 : xp;
    var rank = ExplorerRank.stardust;
    for (final candidate in ExplorerRank.values) {
      if (safe >= candidate.minXp) rank = candidate;
    }
    return rank;
  }
}

/// Where [xp] sits between the current rank and the next one.
@immutable
final class RankProgress {
  RankProgress(int xp) : xp = xp < 0 ? 0 : xp, rank = ExplorerRank.forXp(xp);

  final int xp;
  final ExplorerRank rank;

  ExplorerRank? get next => rank.next;

  /// 1 when this is the highest rank.
  double get fraction {
    final span = _span;
    if (span == null) return 1;
    return ((xp - rank.minXp) / span).clamp(0.0, 1.0);
  }

  /// XP still needed for [next], or null at the highest rank.
  int? get xpRemaining {
    final following = next;
    if (following == null) return null;
    final remaining = following.minXp - xp;
    return remaining < 0 ? 0 : remaining;
  }

  int? get _span {
    final following = next;
    if (following == null) return null;
    final span = following.minXp - rank.minXp;
    return span <= 0 ? null : span;
  }
}
