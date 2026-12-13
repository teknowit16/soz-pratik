import 'dart:math' as math;
import 'dart:ui' show Offset, Rect;

import 'package:flutter/foundation.dart';

/// Vertical layout of one planet node: speech-bubble zone, planet, star row
/// and a two-line title label.
@immutable
final class NodeMetrics {
  const NodeMetrics({
    this.width = 164,
    this.bubbleZone = 44,
    this.planetSize = 88,
    this.starsHeight = 26,
    this.labelHeight = 40,
    this.rowGap = 20,
  }) : assert(width >= planetSize),
       assert(planetSize >= 48);

  /// Sizes the speech bubble and the two-line label for text whose font size
  /// is [scaledFontSize] after the platform text scaler has been applied.
  factory NodeMetrics.forText({
    required double scaledFontSize,
    double lineHeight = 1.25,
  }) {
    final line = scaledFontSize * lineHeight;
    return NodeMetrics(
      bubbleZone: math.max(44, (line + 28).ceilToDouble()),
      labelHeight: (line * 2).ceilToDouble() + 4,
    );
  }

  final double width;
  final double bubbleZone;
  final double planetSize;
  final double starsHeight;
  final double labelHeight;
  final double rowGap;

  double get planetTop => bubbleZone;
  double get planetRadius => planetSize / 2;

  /// Height of the node box itself.
  double get height => bubbleZone + planetSize + starsHeight + labelHeight;

  /// Distance between consecutive nodes.
  double get rowHeight => height + rowGap;
}

/// Horizontal swing of the winding path, as a share of the amplitude. One
/// entry per level, repeating, so the path keeps flowing across galaxies.
const List<double> pathSwing = [0, 0.55, 1, 0.55, 0, -0.55, -1, -0.55];

/// Places planets on a winding vertical path inside a column of [width].
@immutable
final class MapGeometry {
  const MapGeometry({
    required this.width,
    this.node = const NodeMetrics(),
    this.maxAmplitude = 120,
    this.edgeInset = 8,
    this.sectionPadding = 12,
  });

  final double width;
  final NodeMetrics node;
  final double maxAmplitude;
  final double edgeInset;

  /// Space above the first and below the last node of a galaxy section.
  final double sectionPadding;

  /// How far a node may swing from the centre line without its box leaving
  /// the column.
  double get amplitude => ((width - node.width) / 2 - edgeInset)
      .clamp(0.0, maxAmplitude)
      .toDouble();

  /// Centre x of the planet for the level at [journeyIndex] (0-based across
  /// the whole journey).
  double centerX(int journeyIndex) =>
      width / 2 + amplitude * pathSwing[journeyIndex % pathSwing.length];

  double sectionHeight(int levelCount) =>
      sectionPadding * 2 + node.rowHeight * levelCount - node.rowGap;

  GalaxySectionLayout section({
    required int firstJourneyIndex,
    required int levelCount,
  }) => GalaxySectionLayout._(this, firstJourneyIndex, levelCount);
}

/// Positions for the planets of one galaxy and the dotted orbit trail that
/// links them. All coordinates are local to the section box.
final class GalaxySectionLayout {
  GalaxySectionLayout._(this.geometry, this.firstJourneyIndex, this.levelCount)
    : assert(levelCount >= 0);

  final MapGeometry geometry;
  final int firstJourneyIndex;
  final int levelCount;

  NodeMetrics get _node => geometry.node;

  double get height => geometry.sectionHeight(levelCount);

  /// Top-left corner of the node box for the [index]-th level of the galaxy.
  Offset nodeOrigin(int index) => Offset(
    geometry.centerX(firstJourneyIndex + index) - _node.width / 2,
    geometry.sectionPadding + _node.rowHeight * index,
  );

  Offset planetCenter(int index) =>
      nodeOrigin(index) +
      Offset(_node.width / 2, _node.planetTop + _node.planetRadius);

  /// `levelCount + 1` dotted segments: entry → planet 0, planet i → i+1, and
  /// last planet → exit. Dots inside a planet's halo or under a planet's star
  /// row and title are left out, so the trail docks at each planet and never
  /// runs through text.
  List<List<Offset>> trail({double spacing = 14}) {
    if (levelCount == 0) return const [];
    final entry = Offset(geometry.width / 2, 0);
    final exit = Offset(geometry.width / 2, height);
    final stops = [
      entry,
      for (var i = 0; i < levelCount; i++) planetCenter(i),
      exit,
    ];
    final clearance = _node.planetRadius + 10;
    return [
      for (var i = 0; i < stops.length - 1; i++)
        [
          for (final dot in dotsAlongCurve(stops[i], stops[i + 1], spacing))
            if (_clearOfNodes(dot, clearance)) dot,
        ],
    ];
  }

  bool _clearOfNodes(Offset dot, double clearance) {
    for (var i = 0; i < levelCount; i++) {
      if ((dot - planetCenter(i)).distance < clearance) return false;
      if (labelRect(i).inflate(4).contains(dot)) return false;
    }
    return true;
  }

  /// Area under the planet taken by its stars and title.
  Rect labelRect(int index) {
    final origin = nodeOrigin(index);
    return Rect.fromLTWH(
      origin.dx,
      origin.dy + _node.planetTop + _node.planetSize,
      _node.width,
      _node.starsHeight + _node.labelHeight,
    );
  }
}

/// Evenly spaced points along the S-curve from [from] to [to]: a cubic
/// Bézier whose control points leave and enter vertically.
List<Offset> dotsAlongCurve(Offset from, Offset to, double spacing) {
  assert(spacing > 0);
  final dy = (to.dy - from.dy) / 2;
  final c1 = Offset(from.dx, from.dy + dy);
  final c2 = Offset(to.dx, to.dy - dy);
  Offset at(double t) {
    final u = 1 - t;
    return from * (u * u * u) +
        c1 * (3 * u * u * t) +
        c2 * (3 * u * t * t) +
        to * (t * t * t);
  }

  const samples = 96;
  final points = [for (var i = 0; i <= samples; i++) at(i / samples)];
  var length = 0.0;
  for (var i = 1; i < points.length; i++) {
    length += (points[i] - points[i - 1]).distance;
  }
  if (length < 1e-6) return [from];
  final count = math.max(1, (length / spacing).round());
  final step = length / count;
  final dots = <Offset>[from];
  var travelled = 0.0;
  var next = step;
  for (var i = 1; i < points.length && dots.length <= count; i++) {
    final a = points[i - 1];
    final b = points[i];
    final piece = (b - a).distance;
    while (piece > 0 &&
        travelled + piece >= next - 1e-9 &&
        dots.length <= count) {
      dots.add(Offset.lerp(a, b, (next - travelled) / piece)!);
      next += step;
    }
    travelled += piece;
  }
  return dots;
}
