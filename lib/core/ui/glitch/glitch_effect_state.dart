// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:math' as math;

class GlitchEffectConfig {
  const GlitchEffectConfig({
    this.maxAberration = 5,
    this.aberrationEasing = 0.2,
    this.danceAmplitude = 2,
    this.danceFrequencyMultiplier = 2,
    this.maxSlices = 40,
    this.maxSliceOffset = 120,
    this.sliceDurationMs = 400,
    this.sliceTriggerChance = 0.008,
    this.sliceCooldownMs = 100,
    this.minSliceHeight = 1,
    this.maxSliceHeight = 10,
    this.extraOffsetChance = 0.5,
    this.maxExtraOffset = 50,
    this.flickerChancePerSlice = 0.10,
    this.splitTriggerChance = 0.005,
    this.maxSplitOffset = 25,
    this.splitDurationMs = 300,
    this.splitRatio = 0.3,
    this.splitJerkiness = 0.4,
    this.splitReturnEasing = 0.04,
    this.glitchTriggerChance = 0.02,
    this.maxGlitchOffset = 5,
    this.glitchDurationMs = 2000,
    this.glitchEasing = 0.2,
  });

  final double maxAberration;
  final double aberrationEasing;
  final double danceAmplitude;
  final double danceFrequencyMultiplier;
  final int maxSlices;
  final double maxSliceOffset;
  final int sliceDurationMs;
  final double sliceTriggerChance;
  final int sliceCooldownMs;
  final int minSliceHeight;
  final int maxSliceHeight;
  final double extraOffsetChance;
  final double maxExtraOffset;
  final double flickerChancePerSlice;
  final double splitTriggerChance;
  final double maxSplitOffset;
  final int splitDurationMs;
  final double splitRatio;
  final double splitJerkiness;
  final double splitReturnEasing;
  final double glitchTriggerChance;
  final double maxGlitchOffset;
  final int glitchDurationMs;
  final double glitchEasing;

  static const mascot = GlitchEffectConfig();

  /// Slice heights are a fraction of the artwork height (`height / 400`), so a
  /// wordmark two dozen pixels tall needs larger numbers than the mascot to
  /// produce a band that is visible at all.
  /// Only the displacements are scaled down from [mascot]; the rates are not.
  /// A wordmark that merely glitches less often reads as stuttering, because
  /// between two rare bursts nothing moves at all.
  static const logo = GlitchEffectConfig(
    maxAberration: 2,
    aberrationEasing: 0.2,
    danceAmplitude: 1.2,
    danceFrequencyMultiplier: 2.5,
    maxSlices: 6,
    maxSliceOffset: 12,
    sliceDurationMs: 380,
    sliceTriggerChance: 0.008,
    sliceCooldownMs: 120,
    minSliceHeight: 16,
    maxSliceHeight: 48,
    extraOffsetChance: 0.35,
    maxExtraOffset: 6,
    flickerChancePerSlice: 0.1,
    splitTriggerChance: 0.004,
    maxSplitOffset: 6,
    splitDurationMs: 300,
    splitRatio: 0.3,
    splitJerkiness: 0.4,
    splitReturnEasing: 0.04,
    glitchTriggerChance: 0.02,
    maxGlitchOffset: 2,
    glitchDurationMs: 2000,
    glitchEasing: 0.2,
  );

  GlitchEffectConfig copyWith({
    double? maxAberration,
    double? aberrationEasing,
    double? danceAmplitude,
    double? danceFrequencyMultiplier,
    int? maxSlices,
    double? maxSliceOffset,
    int? sliceDurationMs,
    double? sliceTriggerChance,
    int? sliceCooldownMs,
    int? minSliceHeight,
    int? maxSliceHeight,
    double? extraOffsetChance,
    double? maxExtraOffset,
    double? flickerChancePerSlice,
    double? splitTriggerChance,
    double? maxSplitOffset,
    int? splitDurationMs,
    double? splitRatio,
    double? splitJerkiness,
    double? splitReturnEasing,
    double? glitchTriggerChance,
    double? maxGlitchOffset,
    int? glitchDurationMs,
    double? glitchEasing,
  }) => GlitchEffectConfig(
    maxAberration: maxAberration ?? this.maxAberration,
    aberrationEasing: aberrationEasing ?? this.aberrationEasing,
    danceAmplitude: danceAmplitude ?? this.danceAmplitude,
    danceFrequencyMultiplier:
        danceFrequencyMultiplier ?? this.danceFrequencyMultiplier,
    maxSlices: maxSlices ?? this.maxSlices,
    maxSliceOffset: maxSliceOffset ?? this.maxSliceOffset,
    sliceDurationMs: sliceDurationMs ?? this.sliceDurationMs,
    sliceTriggerChance: sliceTriggerChance ?? this.sliceTriggerChance,
    sliceCooldownMs: sliceCooldownMs ?? this.sliceCooldownMs,
    minSliceHeight: minSliceHeight ?? this.minSliceHeight,
    maxSliceHeight: maxSliceHeight ?? this.maxSliceHeight,
    extraOffsetChance: extraOffsetChance ?? this.extraOffsetChance,
    maxExtraOffset: maxExtraOffset ?? this.maxExtraOffset,
    flickerChancePerSlice: flickerChancePerSlice ?? this.flickerChancePerSlice,
    splitTriggerChance: splitTriggerChance ?? this.splitTriggerChance,
    maxSplitOffset: maxSplitOffset ?? this.maxSplitOffset,
    splitDurationMs: splitDurationMs ?? this.splitDurationMs,
    splitRatio: splitRatio ?? this.splitRatio,
    splitJerkiness: splitJerkiness ?? this.splitJerkiness,
    splitReturnEasing: splitReturnEasing ?? this.splitReturnEasing,
    glitchTriggerChance: glitchTriggerChance ?? this.glitchTriggerChance,
    maxGlitchOffset: maxGlitchOffset ?? this.maxGlitchOffset,
    glitchDurationMs: glitchDurationMs ?? this.glitchDurationMs,
    glitchEasing: glitchEasing ?? this.glitchEasing,
  );
}

class SliceData {
  SliceData({
    required this.y,
    required this.height,
    required this.offsetX,
    required this.shouldFlicker,
  });

  final double y;
  final double height;
  double offsetX;
  final bool shouldFlicker;
}

/// Trigger probabilities are normalised to a 60 fps reference frame so the
/// result looks the same on any refresh rate.
/// The phases and random state advance continuously without a loop boundary.
class GlitchEffectState {
  GlitchEffectState({required this.config, int? seed})
    : _random = math.Random(seed) {
    _dancePhaseX = _random.nextDouble() * math.pi * 2;
    _dancePhaseY = _random.nextDouble() * math.pi * 2;
    _aberrationPhaseX = _random.nextDouble() * math.pi * 2;
    _aberrationPhaseY = _random.nextDouble() * math.pi * 2;
  }

  static const _referenceFrameMs = 16.67;
  static const stepInterval = Duration(milliseconds: 50);

  final GlitchEffectConfig config;
  final math.Random _random;

  double _dancePhaseX = 0;
  double _dancePhaseY = 0;
  double _aberrationPhaseX = 0;
  double _aberrationPhaseY = 0;

  double aberrationX = 0;
  double aberrationY = 0;
  double danceX = 0;
  double danceY = 0;

  List<SliceData> activeSlices = const [];
  double _sliceRemainingMs = 0;
  double _sliceCooldownMs = 0;

  double splitRed = 0;
  double splitGreen = 0;
  double splitBlue = 0;
  bool _splitActive = false;
  double _splitElapsedMs = 0;

  double glitchOffsetX = 0;
  double glitchOffsetY = 0;
  double _targetGlitchX = 0;
  double _targetGlitchY = 0;
  double _glitchRemainingMs = 0;

  // Sample every third reference step so the random events and their easing
  // follow the same sequence at the lower paint rate.
  void step() => _advanceReferenceFrames(3);

  void settleForCapture({int frames = 90}) => _advanceReferenceFrames(frames);

  void _advanceReferenceFrames(int frames) {
    for (var i = 0; i < frames; i++) {
      update(_referenceFrameMs);
    }
  }

  void update(double dtMs) {
    if (dtMs <= 0 || dtMs > 200) return;

    final dtSec = dtMs / 1000.0;
    final freq = config.danceFrequencyMultiplier;
    final frameScale = dtMs / _referenceFrameMs;

    _dancePhaseX += dtSec * (0.5 + 0.5 * freq);
    _dancePhaseY += dtSec * (0.5 + 0.5 * freq);
    danceX = math.sin(_dancePhaseX) * config.danceAmplitude;
    danceY = math.cos(_dancePhaseY) * config.danceAmplitude;

    _aberrationPhaseX += dtSec * 1.4 * freq;
    _aberrationPhaseY += dtSec * 1.1 * freq;
    aberrationX = math.sin(_aberrationPhaseX + 0.5) * config.maxAberration;
    aberrationY = math.sin(_aberrationPhaseY - 0.2) * config.maxAberration;

    _updateSlicing(dtMs, frameScale);
    _updateChannelSplit(dtMs, frameScale);
    _updateGlitch(dtMs, frameScale);
  }

  void _updateSlicing(double dtMs, double frameScale) {
    if (_sliceCooldownMs > 0) _sliceCooldownMs -= dtMs;

    if (_sliceRemainingMs > 0) {
      _sliceRemainingMs -= dtMs;
      for (final slice in activeSlices) {
        if (slice.shouldFlicker) {
          final base = config.flickerChancePerSlice + _random.nextDouble();
          slice.offsetX *= math.pow(base, frameScale);
        }
      }
      if (_sliceRemainingMs <= 0) {
        activeSlices = const [];
        _sliceCooldownMs = config.sliceCooldownMs.toDouble();
      }
      return;
    }

    if (_sliceCooldownMs > 0) return;
    if (_random.nextDouble() < config.sliceTriggerChance * frameScale) {
      _triggerSlicing();
    }
  }

  void _triggerSlicing() {
    final slices = <SliceData>[];
    final occupied = <(double, double)>[];

    for (var i = 0; i < config.maxSlices; i++) {
      final h =
          (config.minSliceHeight +
                  _random.nextInt(
                    config.maxSliceHeight - config.minSliceHeight + 1,
                  ))
              .toDouble();
      final normalizedH = h / 400.0;
      final normalizedY = _random.nextDouble() * (1.0 - normalizedH);
      final endY = normalizedY + normalizedH;

      if (occupied.any((r) => normalizedY < r.$2 && endY > r.$1)) continue;

      var offsetX = (_random.nextDouble() - 0.5) * config.maxSliceOffset;
      if (_random.nextDouble() < config.extraOffsetChance) {
        offsetX += (_random.nextDouble() - 0.5) * config.maxExtraOffset * 2;
      }

      slices.add(
        SliceData(
          y: normalizedY,
          height: normalizedH,
          offsetX: offsetX,
          shouldFlicker: _random.nextDouble() < config.flickerChancePerSlice,
        ),
      );
      occupied.add((normalizedY, endY));
    }

    activeSlices = slices;
    _sliceRemainingMs = config.sliceDurationMs.toDouble();
  }

  void _updateChannelSplit(double dtMs, double frameScale) {
    if (_splitActive) {
      _splitElapsedMs += dtMs;
      final splitPhaseEnd = config.splitDurationMs * config.splitRatio;

      if (_splitElapsedMs < splitPhaseEnd) {
        final base = config.maxSplitOffset;
        final jerk = config.splitJerkiness * base;
        splitRed = -base + (_random.nextDouble() - 0.5) * 2 * jerk;
        splitGreen = base + (_random.nextDouble() - 0.5) * 2 * jerk * 0.9;
        splitBlue = base + (_random.nextDouble() - 0.5) * 2 * jerk * 1.1;
      } else if (_splitElapsedMs < config.splitDurationMs) {
        final factor =
            1.0 - math.pow(1.0 - config.splitReturnEasing, frameScale);
        splitRed += (0 - splitRed) * factor;
        splitGreen += (0 - splitGreen) * factor;
        splitBlue += (0 - splitBlue) * factor;
      } else {
        _splitActive = false;
        splitRed = 0;
        splitGreen = 0;
        splitBlue = 0;
      }
      return;
    }

    if (_random.nextDouble() < config.splitTriggerChance * frameScale) {
      _splitActive = true;
      _splitElapsedMs = 0;
    }
  }

  void _updateGlitch(double dtMs, double frameScale) {
    if (_glitchRemainingMs > 0) {
      _glitchRemainingMs -= dtMs;
      final factor = 1.0 - math.pow(1.0 - config.glitchEasing, frameScale);
      glitchOffsetX += (_targetGlitchX - glitchOffsetX) * factor;
      glitchOffsetY += (_targetGlitchY - glitchOffsetY) * factor;

      if (_glitchRemainingMs <= 0) {
        _targetGlitchX = 0;
        _targetGlitchY = 0;
      }
      return;
    }

    if (glitchOffsetX.abs() > 0.01 || glitchOffsetY.abs() > 0.01) {
      final decay = math.pow(0.9, frameScale);
      glitchOffsetX *= decay;
      glitchOffsetY *= decay;
    } else {
      glitchOffsetX = 0;
      glitchOffsetY = 0;
    }

    if (_random.nextDouble() < config.glitchTriggerChance * frameScale) {
      _targetGlitchX =
          (_random.nextDouble() - 0.5) * config.maxGlitchOffset * 2;
      _targetGlitchY =
          (_random.nextDouble() - 0.5) * config.maxGlitchOffset * 2;
      _glitchRemainingMs = config.glitchDurationMs.toDouble();
    }
  }
}
