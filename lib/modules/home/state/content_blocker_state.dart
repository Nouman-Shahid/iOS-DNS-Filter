import '../models/content_blocker_rules.dart';
import '../widgets/safari_instructions.dart';

enum SafariStatus {
  disabled,
  enabledInAppOnly,
  fullyEnabled,
  error,
}

class SafariContentBlockerState {
  final bool isEnabled;
  final bool isLoading;
  final String? errorMessage;
  final List<ContentBlockerRule> activeRules;
  final SafariStatus currentStatus;

  SafariContentBlockerState({
    required this.isEnabled,
    required this.isLoading,
    this.errorMessage,
    required this.activeRules,
    this.currentStatus = SafariStatus.disabled,
  });

  IndicatorStatus get indicatorStatus {
    switch (currentStatus) {
      case SafariStatus.disabled:
        return IndicatorStatus.red;
      case SafariStatus.enabledInAppOnly:
        return IndicatorStatus.yellow;
      case SafariStatus.fullyEnabled:
        return IndicatorStatus.green;
      case SafariStatus.error:
        return IndicatorStatus.red;
    }
  }

  /// Create initial state
  factory SafariContentBlockerState.initial() {
    return SafariContentBlockerState(
      isEnabled: false,
      isLoading: false,
      errorMessage: null,
      currentStatus: SafariStatus.disabled,
      activeRules: [],
    );
  }

  SafariContentBlockerState copyWith({
    bool? isEnabled,
    bool? isLoading,
    String? errorMessage,
    List<ContentBlockerRule>? activeRules,
    SafariStatus? currentStatus,
  }) {
    return SafariContentBlockerState(
      isEnabled: isEnabled ?? this.isEnabled,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: errorMessage,
      activeRules: activeRules ?? this.activeRules,
      currentStatus: currentStatus ?? this.currentStatus,
    );
  }
}
