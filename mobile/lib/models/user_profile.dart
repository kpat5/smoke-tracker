import 'dart:math' as math;

import '../core/constants/currency.dart';
import '../core/constants/personality.dart';
import '../core/constants/roast_intensity.dart';

/// The user's profile.
class UserProfile {
  const UserProfile({
    required this.currencyCode,
    required this.currencySymbol,
    required this.packPrice,
    required this.cigarettesPerPack,
    required this.pricedPerPack,
    required this.personality,
    required this.roastIntensity,
    required this.timezone,
    required this.createdAt,
    required this.onboarded,
  });

  final String currencyCode;
  final String currencySymbol;
  final double packPrice;
  final int cigarettesPerPack;

  /// Whether Settings asks for the price of a pack and its size, or just the
  /// price of one cigarette. Either way the price is kept as [packPrice].
  final bool pricedPerPack;
  final Personality personality;
  final RoastIntensity roastIntensity;
  final String timezone;
  final DateTime createdAt;

  /// Whether the first-launch intro has been finished or skipped.
  final bool onboarded;

  /// Current price of a single cigarette, used to snapshot cost at log time.
  double get costPerCigarette =>
      cigarettesPerPack == 0 ? 0 : packPrice / cigarettesPerPack;

  Currency get currency => Currency.fromCode(currencyCode);

  /// A copy where one cigarette costs [price], with the pack price to match.
  UserProfile withCostPerCigarette(double price) {
    final perPack = math.max(1, cigarettesPerPack);
    return copyWith(packPrice: price * perPack, cigarettesPerPack: perPack);
  }

  /// A copy with any of the settings the user can change replaced.
  UserProfile copyWith({
    Currency? currency,
    double? packPrice,
    int? cigarettesPerPack,
    bool? pricedPerPack,
    Personality? personality,
    RoastIntensity? roastIntensity,
    bool? onboarded,
  }) => UserProfile(
    currencyCode: currency?.code ?? currencyCode,
    currencySymbol: currency?.symbol ?? currencySymbol,
    packPrice: packPrice ?? this.packPrice,
    cigarettesPerPack: cigarettesPerPack ?? this.cigarettesPerPack,
    pricedPerPack: pricedPerPack ?? this.pricedPerPack,
    personality: personality ?? this.personality,
    roastIntensity: roastIntensity ?? this.roastIntensity,
    timezone: timezone,
    createdAt: createdAt,
    onboarded: onboarded ?? this.onboarded,
  );
}
