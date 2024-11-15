import 'package:flutter_riverpod/flutter_riverpod.dart';

// Enum for subscription types
enum SubscriptionType {
  month,
  year,
  lifetime,
}


extension SubscriptionTypeExtension on SubscriptionType {
  String get title {
    switch (this) {
      case SubscriptionType.month:
        return 'MONTHLY';
      case SubscriptionType.year:
        return 'YEARLY';
      case SubscriptionType.lifetime:
        return 'LIFETIME';
    }
  }

  double get originalPriceValue {
    switch (this) {
      case SubscriptionType.month:
        return 7.99;
      case SubscriptionType.year:
        return 49.99;
      case SubscriptionType.lifetime:
        return 88.99;
    }
  }

  // Original price string
  String get price => '\$${originalPriceValue.toStringAsFixed(2)}';

  // 50% Discounted price value
  double get discountedPriceValue => (originalPriceValue * 0.5 * 100).floor() / 100;

  // Discounted price string
  String get discountedPrice => '\$${discountedPriceValue.toStringAsFixed(2)}';

  // Original display text
  String get displayText {
    switch (this) {
      case SubscriptionType.month:
        return 'Start with 3 days free, then $price/month.';
      case SubscriptionType.year:
        return 'Start with 3 days free, then $price/year.';
      case SubscriptionType.lifetime:
        return 'One-time payment of $price for lifetime access.';
    }
  }

  // Discounted display text
  String get discountedDisplayText {
    switch (this) {
      case SubscriptionType.month:
        return 'Start with 3 days free, then $discountedPrice/month.';
      case SubscriptionType.year:
        return 'Start with 3 days free, then $discountedPrice/year.';
      case SubscriptionType.lifetime:
        return 'One-time payment of $discountedPrice for lifetime access .';
    }
  }
}


// Notifier for selected subscription
class SubscriptionNotifier extends Notifier<SubscriptionType> {
  @override
  SubscriptionType build() {
    return SubscriptionType.year; // Default to yearly
  }

  void selectSubscription(SubscriptionType type) {
    state = type;
  }
}

// Provider for the subscription notifier
final subscriptionProvider =
NotifierProvider<SubscriptionNotifier, SubscriptionType>(
  SubscriptionNotifier.new,
);