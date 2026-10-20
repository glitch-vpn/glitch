// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

/// A subscription's allowance against its cap. A null [total] is an unmetered
/// plan, which the design draws with no bar and no figures.
class SubscriptionUsage {
  const SubscriptionUsage({required this.used, this.total});

  /// From here up the design draws the refill date and the traffic in gold.
  static const nearlySpentFraction = 0.7;

  final int used;
  final int? total;

  bool get metered => (total ?? 0) > 0;

  bool get exhausted => metered && used >= total!;

  bool get nearlySpent => metered && fraction >= nearlySpentFraction;

  double get fraction => metered ? (used / total!).clamp(0.0, 1.0) : 0;
}

/// Which of the three rungs an allowance is on. The colours are the widget's,
/// because the design binds the calm one differently per surface, while spent
/// and nearly spent agree everywhere.
enum UsageTone { calm, nearlySpent, spent }

UsageTone usageToneOf(SubscriptionUsage usage) {
  if (usage.exhausted) return UsageTone.spent;
  if (usage.nearlySpent) return UsageTone.nearlySpent;
  return UsageTone.calm;
}
