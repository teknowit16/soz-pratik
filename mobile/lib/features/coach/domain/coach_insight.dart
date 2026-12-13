import 'package:flutter/foundation.dart';

import 'speaking_situation.dart';

/// One practice note kept on the device after a coach reply.
///
/// It names the situation and where the chat happened. It deliberately has
/// no message text.
@immutable
final class CoachInsight {
  const CoachInsight({
    required this.situation,
    required this.place,
    required this.at,
    this.focus,
  });

  final SpeakingSituation situation;

  /// `freeChat` or a role-play scenario name.
  final String place;

  /// The technique chip the user had selected, already in their language.
  final String? focus;
  final DateTime at;

  CoachInsight copyWith({DateTime? at, String? Function()? focus}) =>
      CoachInsight(
        situation: situation,
        place: place,
        at: at ?? this.at,
        focus: focus == null ? this.focus : focus(),
      );
}
