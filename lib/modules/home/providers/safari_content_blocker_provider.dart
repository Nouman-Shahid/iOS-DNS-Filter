import 'package:flutter/foundation.dart';

import '../../../services/safari_content_blocker_service.dart';
import '../models/content_blocker_rules.dart';
import '../state/content_blocker_state.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'home_state_providers.dart';

class SafariContentBlockerNotifier extends Notifier<SafariContentBlockerState> {
  late final SafariContentBlockerService _service;

  @override
  SafariContentBlockerState build() {
    print('🦁 Safari: build() called');
    // Initialize the service
    _service = ref.read(safariContentBlockerServiceProvider);

    // Initialize state asynchronously WITHOUT accessing state
    Future.microtask(() => _initializeState());

    // Return initial state immediately
    return SafariContentBlockerState.initial();
  }

  /// Initialize state by checking current status
  Future<void> _initializeState() async {
    print('🦁 Safari: _initializeState() started');
    // Now we can safely use state since build() has completed
    state = state.copyWith(isLoading: true);

    try {
      print('🦁 Safari: Checking if content blocker is enabled...');
      final isEnabled = await _service.isContentBlockerEnabled();
      print('🦁 Safari: isContentBlockerEnabled() returned: $isEnabled');

      state = state.copyWith(
        isEnabled: isEnabled,
        isLoading: false,
        activeRules: isEnabled ? ContentBlockerRules.getDefaultRules() : [],
      );
      print('✅ Safari: Initialized. Enabled: $isEnabled');
    } catch (e, stackTrace) {
      print('❌❌❌ ERROR in Safari _initializeState ❌❌❌');
      print('❌ Error type: ${e.runtimeType}');
      print('❌ Error message: $e');
      print('❌ Stack trace:');
      print(stackTrace);
      print('❌❌❌ END ERROR ❌❌❌');

      state = state.copyWith(
        isLoading: false,
        errorMessage: 'Failed to check content blocker status: $e',
      );
    }
  }

  /// Toggle content blocker on/off
  Future<void> toggleContentBlocker() async {
    if (kDebugMode) {
      print(
          '🦁 Safari: toggleContentBlocker() called. Current state: ${state.isEnabled}');
    }
    if (state.isLoading) {
      if (kDebugMode) {
        print('🦁 Safari: Already loading, ignoring toggle');
      }
      return;
    }

    state = state.copyWith(isLoading: true, errorMessage: null);

    try {
      if (state.isEnabled) {
        if (kDebugMode) {
          print('🦁 Safari: Disabling content blocker...');
        }
        // Disable content blocker
        final success = await _service.disableContentBlocker();
        if (kDebugMode) {
          print('🦁 Safari: disableContentBlocker() returned: $success');
        }

        if (success) {
          state = state.copyWith(
            isEnabled: false,
            isLoading: false,
            activeRules: [],
            errorMessage: null,
            currentStatus: SafariStatus.disabled,
          );
          if (kDebugMode) {
            print('✅ Safari: Content blocker disabled');
          }

          // Sync with toggle provider - NO ref.read inside build dependencies
          try {
            ref.read(toggleSafariStateProvider.notifier).toggle(false);
            print('✅ Safari: Synced toggle state to false');
          } catch (e) {
            print('⚠️ Safari: Failed to sync toggle state: $e');
          }
        } else {
          print('🔴 Safari: Failed to disable content blocker');
          state = state.copyWith(
            isLoading: false,
            errorMessage: 'Failed to disable content blocker',
          );
          _clearErrorAfterDelay();
        }
      } else {
        print('🦁 Safari: Enabling content blocker...');
        // Enable content blocker
        final success = await _service.enableContentBlocker();
        print('🦁 Safari: enableContentBlocker() returned: $success');

        if (success) {
          state = state.copyWith(
            isEnabled: true,
            isLoading: false,
            activeRules: ContentBlockerRules.getDefaultRules(),
            errorMessage: null,
            currentStatus: SafariStatus.fullyEnabled,
          );
          print('✅ Safari: Content blocker enabled');

          // Sync with toggle provider
          try {
            ref.read(toggleSafariStateProvider.notifier).toggle(true);
            print('✅ Safari: Synced toggle state to true');
          } catch (e) {
            print('⚠️ Safari: Failed to sync toggle state: $e');
          }
        } else {
          print('🔴 Safari: Failed to enable content blocker');
          state = state.copyWith(
            isLoading: false,
            errorMessage: 'Failed to enable content blocker',
            currentStatus: SafariStatus.error,
          );
          _clearErrorAfterDelay();
        }
      }
    } catch (e, stackTrace) {
      print('❌❌❌ ERROR in Safari toggleContentBlocker ❌❌❌');
      print('❌ Error type: ${e.runtimeType}');
      print('❌ Error message: $e');
      print('❌ Stack trace:');
      print(stackTrace);
      print('❌❌❌ END ERROR ❌❌❌');

      state = state.copyWith(
        isLoading: false,
        errorMessage: 'An error occurred: ${e.toString()}',
      );
      _clearErrorAfterDelay();
    }
  }

  /// Manually enable content blocker
  Future<void> enableContentBlocker() async {
    print('🦁 Safari: enableContentBlocker() called');
    if (state.isEnabled || state.isLoading) {
      print('🦁 Safari: Already enabled or loading, ignoring');
      return;
    }

    state = state.copyWith(isLoading: true, errorMessage: null);

    try {
      print('🦁 Safari: Calling service.enableContentBlocker()...');
      final success = await _service.enableContentBlocker();
      print('🦁 Safari: enableContentBlocker() returned: $success');

      if (success) {
        state = state.copyWith(
          isEnabled: true,
          isLoading: false,
          activeRules: ContentBlockerRules.getDefaultRules(),
        );
        print('✅ Safari: Content blocker enabled successfully');
      } else {
        print('🔴 Safari: Failed to enable content blocker');
        state = state.copyWith(
          isLoading: false,
          errorMessage: 'Failed to enable content blocker',
        );
      }
    } catch (e, stackTrace) {
      print('❌❌❌ ERROR in Safari enableContentBlocker ❌❌❌');
      print('❌ Error type: ${e.runtimeType}');
      print('❌ Error message: $e');
      print('❌ Stack trace:');
      print(stackTrace);
      print('❌❌❌ END ERROR ❌❌❌');

      state = state.copyWith(
        isLoading: false,
        errorMessage: 'An error occurred: ${e.toString()}',
      );
    }
  }

  /// Manually disable content blocker
  Future<void> disableContentBlocker() async {
    print('🦁 Safari: disableContentBlocker() called');
    if (!state.isEnabled || state.isLoading) {
      print('🦁 Safari: Already disabled or loading, ignoring');
      return;
    }

    state = state.copyWith(isLoading: true, errorMessage: null);

    try {
      print('🦁 Safari: Calling service.disableContentBlocker()...');
      final success = await _service.disableContentBlocker();
      print('🦁 Safari: disableContentBlocker() returned: $success');

      if (success) {
        state = state.copyWith(
          isEnabled: false,
          isLoading: false,
          activeRules: [],
        );
        print('✅ Safari: Content blocker disabled successfully');
      } else {
        print('🔴 Safari: Failed to disable content blocker');
        state = state.copyWith(
          isLoading: false,
          errorMessage: 'Failed to disable content blocker',
        );
      }
    } catch (e, stackTrace) {
      print('❌❌❌ ERROR in Safari disableContentBlocker ❌❌❌');
      print('❌ Error type: ${e.runtimeType}');
      print('❌ Error message: $e');
      print('❌ Stack trace:');
      print(stackTrace);
      print('❌❌❌ END ERROR ❌❌❌');

      state = state.copyWith(
        isLoading: false,
        errorMessage: 'An error occurred: ${e.toString()}',
      );
    }
  }

  /// Reload content blocker (useful after app updates)
  Future<void> reloadContentBlocker() async {
    print('🦁 Safari: reloadContentBlocker() called');
    state = state.copyWith(isLoading: true, errorMessage: null);

    try {
      print('🦁 Safari: Calling service.reloadContentBlocker()...');
      final success = await _service.reloadContentBlocker();
      print('🦁 Safari: reloadContentBlocker() returned: $success');

      if (success) {
        state = state.copyWith(isLoading: false);
        print('✅ Safari: Content blocker reloaded successfully');
      } else {
        print('🔴 Safari: Failed to reload content blocker');
        state = state.copyWith(
          isLoading: false,
          errorMessage: 'Failed to reload content blocker',
        );
      }
    } catch (e, stackTrace) {
      print('❌❌❌ ERROR in Safari reloadContentBlocker ❌❌❌');
      print('❌ Error type: ${e.runtimeType}');
      print('❌ Error message: $e');
      print('❌ Stack trace:');
      print(stackTrace);
      print('❌❌❌ END ERROR ❌❌❌');

      state = state.copyWith(
        isLoading: false,
        errorMessage: 'An error occurred: ${e.toString()}',
      );
    }
  }

  /// Update rules with custom list
  Future<void> updateRules(List<ContentBlockerRule> newRules) async {
    print('🦁 Safari: updateRules() called with ${newRules.length} rules');
    state = state.copyWith(isLoading: true, errorMessage: null);

    try {
      print('🦁 Safari: Calling service.updateRules()...');
      final success = await _service.updateRules(newRules);
      print('🦁 Safari: updateRules() returned: $success');

      if (success) {
        state = state.copyWith(
          isLoading: false,
          activeRules: newRules,
        );
        print('✅ Safari: Rules updated successfully');
      } else {
        print('🔴 Safari: Failed to update rules');
        state = state.copyWith(
          isLoading: false,
          errorMessage: 'Failed to update rules',
        );
      }
    } catch (e, stackTrace) {
      print('❌❌❌ ERROR in Safari updateRules ❌❌❌');
      print('❌ Error type: ${e.runtimeType}');
      print('❌ Error message: $e');
      print('❌ Stack trace:');
      print(stackTrace);
      print('❌❌❌ END ERROR ❌❌❌');

      state = state.copyWith(
        isLoading: false,
        errorMessage: 'An error occurred: ${e.toString()}',
      );
    }
  }

  /// Clear any error messages
  void clearError() {
    print('🦁 Safari: clearError() called');
    state = state.copyWith(errorMessage: null);
  }

  /// Helper to clear error after delay
  void _clearErrorAfterDelay() {
    final currentError = state.errorMessage;
    Future.delayed(const Duration(seconds: 2), () {
      if (state.errorMessage == currentError) {
        state = state.copyWith(errorMessage: null);
        print('🦁 Safari: Error cleared after delay');
      }
    });
  }
}

/// Provider for Safari Content Blocker Service
final safariContentBlockerServiceProvider =
    Provider<SafariContentBlockerService>((ref) {
  return SafariContentBlockerService();
});

/// Provider for Safari Content Blocker using the new Notifier API
final safariContentBlockerProvider =
    NotifierProvider<SafariContentBlockerNotifier, SafariContentBlockerState>(
  SafariContentBlockerNotifier.new,
  // Add dependency to match toggleSafariStateProvider's scope
  //dependencies: [toggleSafariStateProvider],
);
