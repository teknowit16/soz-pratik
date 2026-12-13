import 'dart:math' as math;
import 'dart:ui' show lerpDouble;

import 'package:flutter/foundation.dart';
import 'package:soz_pratik/features/journey/journey.dart';

import 'video_timeline.dart';

/// The animated speaker's body state for one frame. All values are 0–1
/// unless noted; the painter only draws what the pose says, so the motion of
/// each technique is defined (and unit-tested) here.
@immutable
final class VideoPose {
  const VideoPose({
    this.breath = 0.35,
    this.mouthOpen = 0.05,
    this.lipContact = 0,
    this.lipPressure = 0,
    this.tension = 0,
    this.voice = 0,
    this.choppiness = 0,
    this.airflow = 0,
    this.smile = 0.2,
    this.gazeX = 0,
    this.browRaise = 0,
    this.jitter = 0,
    this.frozen = 0,
    this.pauseMark = 0,
    this.eyeContact = 0,
    this.wavePhase = 0,
  });

  static const neutral = VideoPose();

  /// How full the chest and belly are.
  final double breath;
  final double mouthOpen;

  /// Lips touching (hum, light contact).
  final double lipContact;

  /// How hard the lips press together; high values read as a block.
  final double lipPressure;

  /// Throat and jaw tension.
  final double tension;

  /// Loudness of the voice ribbon.
  final double voice;

  /// 0 for smooth, continuous voicing, 1 for broken bursts.
  final double choppiness;

  /// Air movement: negative breathing in, positive breathing out (−1–1).
  final double airflow;
  final double smile;

  /// Horizontal gaze, −1 (left) to 1 (right); 0 looks at the viewer.
  final double gazeX;
  final double browRaise;

  /// Small tremor amplitude shown with effortful tension.
  final double jitter;

  /// The "freeze" hold: everything stops while the speaker feels the block.
  final double frozen;

  /// A visible pause marker between phrases.
  final double pauseMark;

  /// Highlight of steady eye contact with the viewer.
  final double eyeContact;

  /// Phase of the sound ribbon in radians; louder voicing moves it faster.
  final double wavePhase;

  VideoPose copyWith({double? wavePhase, double? jitter}) => VideoPose(
    breath: breath,
    mouthOpen: mouthOpen,
    lipContact: lipContact,
    lipPressure: lipPressure,
    tension: tension,
    voice: voice,
    choppiness: choppiness,
    airflow: airflow,
    smile: smile,
    gazeX: gazeX,
    browRaise: browRaise,
    jitter: jitter ?? this.jitter,
    frozen: frozen,
    pauseMark: pauseMark,
    eyeContact: eyeContact,
    wavePhase: wavePhase ?? this.wavePhase,
  );

  static VideoPose lerp(VideoPose a, VideoPose b, double t) {
    double l(double x, double y) => lerpDouble(x, y, t)!;
    return VideoPose(
      breath: l(a.breath, b.breath),
      mouthOpen: l(a.mouthOpen, b.mouthOpen),
      lipContact: l(a.lipContact, b.lipContact),
      lipPressure: l(a.lipPressure, b.lipPressure),
      tension: l(a.tension, b.tension),
      voice: l(a.voice, b.voice),
      choppiness: l(a.choppiness, b.choppiness),
      airflow: l(a.airflow, b.airflow),
      smile: l(a.smile, b.smile),
      gazeX: l(a.gazeX, b.gazeX),
      browRaise: l(a.browRaise, b.browRaise),
      jitter: l(a.jitter, b.jitter),
      frozen: l(a.frozen, b.frozen),
      pauseMark: l(a.pauseMark, b.pauseMark),
      eyeContact: l(a.eyeContact, b.eyeContact),
      wavePhase: b.wavePhase,
    );
  }
}

double _smooth(double t) {
  final c = t.clamp(0.0, 1.0);
  return c * c * (3 - 2 * c);
}

/// Ramps 0 → 1 between [from] and [to] (fractions of the segment).
double _ramp(double t, double from, double to) =>
    _smooth((t - from) / (to - from));

/// The pose for [action] at progress [t] (0–1) through its segment.
/// [clock] is seconds since the lesson started and drives natural
/// oscillations (syllable rhythm, repetitions); pass 0 for a still frame.
VideoPose poseFor(VideoAction action, double t, {double clock = 0}) {
  final p = t.clamp(0.0, 1.0);
  final wobble = math.sin(clock * math.pi * 2 * 2.2);
  switch (action) {
    case VideoAction.inhale:
      return VideoPose(
        breath: 0.2 + 0.8 * _smooth(p),
        mouthOpen: 0.12,
        airflow: -(1 - p * 0.6),
        smile: 0.15,
      );
    case VideoAction.exhale:
      return VideoPose(
        breath: 1 - 0.8 * _smooth(p),
        mouthOpen: 0.18,
        airflow: 0.9 - p * 0.4,
        smile: 0.15,
      );
    case VideoAction.hum:
      return VideoPose(
        breath: 0.95 - 0.55 * p,
        mouthOpen: 0,
        lipContact: 1,
        lipPressure: 0.1,
        voice: 0.45 * _ramp(p, 0, 0.15),
        airflow: 0.2,
        smile: 0.25,
      );
    case VideoAction.voiceOn:
      return VideoPose(
        breath: 0.9 - 0.5 * p,
        mouthOpen: 0.5 + 0.06 * wobble,
        voice: 0.7 * _ramp(p, 0, 0.1),
        airflow: 0.4,
        smile: 0.2,
      );
    case VideoAction.softStart:
      final voiced = _ramp(p, 0.15, 0.75);
      return VideoPose(
        breath: 0.95 - 0.45 * p,
        mouthOpen: 0.2 + 0.35 * voiced,
        voice: 0.7 * voiced,
        airflow: 0.7 * (1 - voiced) + 0.3,
        smile: 0.2,
      );
    case VideoAction.lightTouch:
      final touch = p < 0.35 ? _ramp(p, 0, 0.2) : 1 - _ramp(p, 0.35, 0.55);
      return VideoPose(
        breath: 0.9 - 0.4 * p,
        mouthOpen: 0.45 * _ramp(p, 0.4, 0.7),
        lipContact: touch,
        lipPressure: 0.15 * touch,
        voice: 0.65 * _ramp(p, 0.35, 0.8),
        airflow: 0.35,
        smile: 0.2,
      );
    case VideoAction.stretch:
      return VideoPose(
        breath: 0.9 - 0.6 * p,
        mouthOpen: 0.45,
        voice: 0.62,
        airflow: 0.35,
        smile: 0.2,
      );
    case VideoAction.link:
      return VideoPose(
        breath: 0.9 - 0.55 * p,
        mouthOpen: 0.42 + 0.14 * wobble,
        voice: 0.6 + 0.05 * wobble,
        airflow: 0.35,
        smile: 0.2,
      );
    case VideoAction.pause:
      return VideoPose(
        breath: 0.45 + 0.25 * _smooth(p),
        mouthOpen: 0.04,
        airflow: -0.3,
        smile: 0.35,
        pauseMark: 1,
      );
    case VideoAction.tense:
      final effort = _ramp(p, 0, 0.4);
      return VideoPose(
        breath: 0.8,
        mouthOpen: 0,
        lipContact: 1,
        lipPressure: 0.95 * effort,
        tension: effort,
        browRaise: 0.8 * effort,
        jitter: 0.8 * effort,
        smile: 0,
      );
    case VideoAction.freeze:
      return const VideoPose(
        breath: 0.8,
        mouthOpen: 0,
        lipContact: 1,
        lipPressure: 0.7,
        tension: 0.8,
        browRaise: 0.55,
        frozen: 1,
        smile: 0,
      );
    case VideoAction.release:
      final let = _smooth(p);
      return VideoPose(
        breath: 0.8 - 0.35 * let,
        mouthOpen: 0.25 * let,
        lipContact: 1 - let,
        lipPressure: 0.7 * (1 - let),
        tension: 0.8 * (1 - let),
        browRaise: 0.55 * (1 - let),
        airflow: 0.5 * let,
        voice: 0.25 * _ramp(p, 0.5, 1),
        smile: 0.25 * let,
      );
    case VideoAction.slide:
      final glide = _smooth(p);
      return VideoPose(
        breath: 0.85 - 0.45 * p,
        mouthOpen: 0.15 + 0.3 * glide,
        lipContact: 0.6 * (1 - glide),
        lipPressure: 0.35 * (1 - glide),
        tension: 0.5 * (1 - glide),
        voice: 0.3 + 0.35 * glide,
        airflow: 0.35,
        smile: 0.15,
      );
    case VideoAction.repeat:
      final burst = math.max(0, math.sin(clock * math.pi * 2 * 2.5));
      return VideoPose(
        breath: 0.85 - 0.4 * p,
        mouthOpen: 0.1 + 0.35 * burst,
        voice: 0.55 * burst,
        choppiness: 1,
        tension: 0.1,
        airflow: 0.3,
        smile: 0.25,
      );
    case VideoAction.speak:
      final syllable = (math.sin(clock * math.pi * 2 * 3.1) + 1) / 2;
      return VideoPose(
        breath: 0.85 - 0.45 * p,
        mouthOpen: 0.2 + 0.3 * syllable,
        voice: 0.45 + 0.15 * syllable,
        choppiness: 0.15,
        airflow: 0.3,
        smile: 0.3,
      );
    case VideoAction.smile:
      return VideoPose(breath: 0.5, mouthOpen: 0.08, smile: _ramp(p, 0, 0.3));
    case VideoAction.look:
      return VideoPose(
        breath: 0.5,
        mouthOpen: 0.05,
        smile: 0.45,
        eyeContact: _ramp(p, 0, 0.25),
      );
  }
}

/// Samples the speaker's pose along a lesson, blending into each segment so
/// actions flow rather than jump.
final class VideoPoseSampler {
  VideoPoseSampler(this.timeline);

  static const blend = Duration(milliseconds: 280);

  final VideoTimeline timeline;

  VideoPose sample(Duration position, {bool still = false}) {
    if (timeline.length == 0) return VideoPose.neutral;
    final index = timeline.indexAt(position);
    final action = timeline.segments[index].action;
    if (still) return poseFor(action, 0.6);
    final clock = position.inMicroseconds / Duration.microsecondsPerSecond;
    final t = timeline.progressIn(index, position);
    var pose = poseFor(action, t, clock: clock);
    final into = position - timeline.startOf(index);
    if (index > 0 && into < blend) {
      final previous = poseFor(
        timeline.segments[index - 1].action,
        1,
        clock: clock,
      );
      pose = VideoPose.lerp(
        previous,
        pose,
        _smooth(into.inMicroseconds / blend.inMicroseconds),
      );
    }
    final voicedClock = clock * (0.6 + pose.voice);
    return pose.copyWith(
      wavePhase: voicedClock * math.pi * 2,
      jitter: pose.frozen > 0.5 ? 0 : pose.jitter,
    );
  }
}

/// Families of actions; the player colours the action chip by family.
enum VideoActionGroup { breath, voice, contact, pause, tension, release, face }

VideoActionGroup groupOf(VideoAction action) => switch (action) {
  VideoAction.inhale || VideoAction.exhale => VideoActionGroup.breath,
  VideoAction.hum ||
  VideoAction.voiceOn ||
  VideoAction.softStart ||
  VideoAction.stretch ||
  VideoAction.link ||
  VideoAction.repeat ||
  VideoAction.speak => VideoActionGroup.voice,
  VideoAction.lightTouch => VideoActionGroup.contact,
  VideoAction.pause => VideoActionGroup.pause,
  VideoAction.tense || VideoAction.freeze => VideoActionGroup.tension,
  VideoAction.release || VideoAction.slide => VideoActionGroup.release,
  VideoAction.smile || VideoAction.look => VideoActionGroup.face,
};
