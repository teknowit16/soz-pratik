import '../../domain/journey_models.dart';
import '../../domain/journey_progress.dart';

enum OffscreenDirection { above, below }

/// Decides which planet the map centres on and whether it is in view.
abstract final class JourneyFocus {
  /// The open, unfinished level; once the whole journey is complete, the last
  /// level. `null` only for an empty catalog.
  static JourneyLevel? target(JourneyProgress progress) {
    final current = progress.currentLevel;
    if (current != null) return current;
    final levels = progress.catalog.levels;
    return levels.isEmpty ? null : levels.last;
  }

  /// Where an item spanning [itemTop]–[itemBottom] (viewport coordinates)
  /// lies relative to a viewport of [viewportHeight]; `null` while at least
  /// [minVisible] pixels of it are on screen.
  static OffscreenDirection? offscreen({
    required double itemTop,
    required double itemBottom,
    required double viewportHeight,
    double minVisible = 24,
  }) {
    assert(itemBottom >= itemTop);
    if (itemBottom < minVisible) return OffscreenDirection.above;
    if (itemTop > viewportHeight - minVisible) return OffscreenDirection.below;
    return null;
  }

  /// 0-based index of [level] across the journey, used to keep the winding
  /// path continuous from one galaxy to the next.
  static int journeyIndexOf(JourneyCatalog catalog, JourneyLevel level) =>
      level.number - 1;

  /// Index of the first level of [galaxy] across the journey.
  static int firstJourneyIndexOf(JourneyGalaxy galaxy) =>
      galaxy.levels.isEmpty ? 0 : galaxy.levels.first.number - 1;

  /// The level whose completion unlocks [level], or `null` for the first.
  static JourneyLevel? previousLevel(
    JourneyCatalog catalog,
    JourneyLevel level,
  ) {
    final index = catalog.levels.indexWhere((l) => l.id == level.id);
    return index <= 0 ? null : catalog.levels[index - 1];
  }
}
