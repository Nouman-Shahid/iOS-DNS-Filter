// File: lib/modules/home/providers/dns_manager_provider.dart

import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../services/dns_service.dart';
import '../widgets/safari_instructions.dart';
import 'home_state_providers.dart';
// or wherever your DNSManagerService is located

/// DNS Configuration Types
enum DNSType {
  native, // Uses NEDNSSettingsManager
  vpn, // Uses Dummy VPN (NEVPNManager)
}

/// DNS Status
enum DNSStatus {
  disabled, // Red indicator - Disabled from app
  enabledInAppOnly, // Yellow indicator - Enabled in app but needs Settings activation
  fullyEnabled, // Green indicator - Enabled in both app and settings
  error,
}

/// DNS State Model
class DNSManagerState {
  final bool isEnabled; // Is toggle ON in app
  final bool isLoading;
  final DNSType? currentType;
  final DNSStatus currentStatus;
  final String? errorMessage;

  DNSManagerState({
    this.isEnabled = false,
    this.isLoading = false,
    this.currentType,
    this.currentStatus = DNSStatus.disabled,
    this.errorMessage,
  });

  DNSManagerState copyWith({
    bool? isEnabled,
    bool? isLoading,
    DNSType? currentType,
    DNSStatus? currentStatus,
    String? errorMessage,
  }) {
    return DNSManagerState(
      isEnabled: isEnabled ?? this.isEnabled,
      isLoading: isLoading ?? this.isLoading,
      currentType: currentType ?? this.currentType,
      currentStatus: currentStatus ?? this.currentStatus,
      errorMessage: errorMessage,
    );
  }

  static DNSManagerState initial() {
    return DNSManagerState(
      isEnabled: false,
      isLoading: false,
      currentType: null,
      currentStatus: DNSStatus.disabled,
      errorMessage: null,
    );
  }

  /// Get indicator color based on status
  /// Red = disabled from app
  /// Yellow = enabled in app but not in settings
  /// Green = enabled in both app and settings
  IndicatorStatus get indicatorStatus {
    // Not indicatorColor
    switch (currentStatus) {
      case DNSStatus.disabled:
        return IndicatorStatus.red;
      case DNSStatus.enabledInAppOnly:
        return IndicatorStatus.yellow;
      case DNSStatus.fullyEnabled:
        return IndicatorStatus.green;
      case DNSStatus.error:
        return IndicatorStatus.red;
    }
  }
}

enum IndicatorColor {
  red, // Disabled from app
  yellow, // Enabled in app but not settings
  green, // Enabled in both app and settings
}

class DNSManagerNotifier extends Notifier<DNSManagerState> {
  late final DNSManagerService _service;

  @override
  DNSManagerState build() {
    // Initialize the service
    _service = ref.read(dnsManagerServiceProvider);
    return DNSManagerState.initial();
  }

  void clearError() {
    state = state.copyWith(errorMessage: null);
  }

  Future<void> checkCurrentStatus() async {
    print('DNS: checkCurrentStatus() started');
    try {
      state = state.copyWith(isLoading: true);
      print('DNS: Set loading to true');

      final currentType = await _service.getCurrentDNSType();
      print('DNS: getCurrentDNSType() returned: $currentType');

      if (currentType == null) {
        print('DNS: No DNS configured, setting to disabled');
        state = DNSManagerState(
          isEnabled: false,
          isLoading: false,
          currentType: null,
          currentStatus: DNSStatus.disabled,
        );
        return;
      }

      bool isEnabledInApp = false;
      bool isEnabledInSettings = false;
      DNSStatus status;

      if (currentType == DNSType.native) {
        print(' DNS: Checking Native DNS configuration');
        // Native DNS: Check if config exists (app) and if it's active (settings)
        isEnabledInApp = await _service.isNativeDNSConfigured();
        print('DNS: isNativeDNSConfigured = $isEnabledInApp');

        isEnabledInSettings = await _service.isNativeDNSEnabled();
        print(' DNS: isNativeDNSEnabled = $isEnabledInSettings');

        if (!isEnabledInApp) {
          status = DNSStatus.disabled; // Red
        } else if (isEnabledInApp && !isEnabledInSettings) {
          status =
              DNSStatus.enabledInAppOnly; // Yellow - needs manual activation
        } else {
          status = DNSStatus.fullyEnabled; // Green
        }
      } else {
        print(' DNS: Checking VPN DNS configuration');
        // VPN DNS: Check if VPN is configured and connected
        isEnabledInApp = await _service.isVPNDNSConfigured();
        print('DNS: isVPNDNSConfigured = $isEnabledInApp');

        isEnabledInSettings = await _service.isVPNDNSEnabled();
        print('DNS: isVPNDNSEnabled = $isEnabledInSettings');

        if (!isEnabledInApp) {
          status = DNSStatus.disabled; // Red
        } else if (isEnabledInApp && !isEnabledInSettings) {
          status = DNSStatus.enabledInAppOnly; // Yellow - VPN not connected
        } else {
          status = DNSStatus.fullyEnabled; // Green
        }
      }

      state = DNSManagerState(
        isEnabled: isEnabledInApp,
        isLoading: false,
        currentType: currentType,
        currentStatus: status,
      );

      print(
          '✅ DNS Status: Type=$currentType, App=$isEnabledInApp, Settings=$isEnabledInSettings, Status=$status');
    } catch (e, stackTrace) {
      print('❌❌❌ ERROR in checkCurrentStatus ❌❌❌');
      print('❌ Error type: ${e.runtimeType}');
      print('❌ Error message: $e');
      print('❌ Stack trace:');
      print(stackTrace);
      print('❌❌❌ END ERROR ❌❌❌');

      state = state.copyWith(
        isLoading: false,
        errorMessage: 'Failed to check DNS status: $e',
      );
    }
  }

  /// Toggle DNS on/off
  Future<void> toggleDNS(bool enable) async {
    if (enable) {
      await _enableDNS();
    } else {
      await _disableDNS();
    }
  }

  /// Enable DNS based on current type
  Future<void> _enableDNS() async {
    print('🟢 DNS: _enableDNS() started');
    try {
      state = state.copyWith(isLoading: true, errorMessage: null);

      // If no type selected, default to Native
      final type = state.currentType ?? DNSType.native;
      print('🟢 DNS: Enabling DNS of type: $type');

      if (type == DNSType.native) {
        print('🟢 DNS: Installing Native DNS...');
        // Install Native DNS
        final success = await _service.installNativeDNS();
        print('🟢 DNS: installNativeDNS() returned: $success');

        if (success) {
          // Check if already enabled in settings
          final enabledInSettings = await _service.isNativeDNSEnabled();
          print('🟢 DNS: isNativeDNSEnabled() returned: $enabledInSettings');

          final status = enabledInSettings
              ? DNSStatus.fullyEnabled // Green - enabled in both
              : DNSStatus.enabledInAppOnly; // Yellow - needs manual activation

          state = DNSManagerState(
            isEnabled: true,
            isLoading: false,
            currentType: DNSType.native,
            currentStatus: status,
          );
          try {
            ref.read(toggleDNSStateProvider.notifier).toggle(true);
            print('✅ DNS: Synced toggle state to true');
          } catch (e) {
            print('⚠️ DNS: Failed to sync toggle state: $e');
          }
          print('✅ Native DNS installed. Status: $status');
        } else {
          print('🔴 DNS: Failed to install Native DNS');
          state = state.copyWith(
            isLoading: false,
            currentStatus: DNSStatus.error,
            errorMessage: 'Failed to install Native DNS',
          );
        }
      } else {
        print('🟢 DNS: Enabling VPN DNS...');
        // Enable VPN DNS
        final success = await _service.enableVPNDNS();
        print('🟢 DNS: enableVPNDNS() returned: $success');

        if (success) {
          // VPN DNS is automatically enabled when installed
          state = DNSManagerState(
            isEnabled: true,
            isLoading: false,
            currentType: DNSType.vpn,
            currentStatus: DNSStatus.fullyEnabled, // Green - VPN auto-enables
          );
          try {
            ref.read(toggleDNSStateProvider.notifier).toggle(true);
            print('✅ DNS: Synced toggle state to true');
          } catch (e) {
            print('⚠️ DNS: Failed to sync toggle state: $e');
          }

          print('✅ VPN DNS enabled. Status: fullyEnabled');
        } else {
          print('🔴 DNS: Failed to enable VPN DNS');
          state = state.copyWith(
            isLoading: false,
            currentStatus: DNSStatus.error,
            errorMessage: 'Failed to enable VPN DNS',
          );
        }
      }
    } catch (e, stackTrace) {
      print('❌❌❌ ERROR in _enableDNS ❌❌❌');
      print('❌ Error type: ${e.runtimeType}');
      print('❌ Error message: $e');
      print('❌ Stack trace:');
      print(stackTrace);
      print('❌❌❌ END ERROR ❌❌❌');

      state = state.copyWith(
        isLoading: false,
        currentStatus: DNSStatus.error,
        errorMessage: 'Error: $e',
      );
    }
  }

  /// Disable DNS
  Future<void> _disableDNS() async {
    print('🔴 DNS: _disableDNS() started');
    try {
      state = state.copyWith(isLoading: true, errorMessage: null);

      bool success = false;

      if (state.currentType == DNSType.native) {
        print('🔴 DNS: Removing Native DNS...');
        success = await _service.removeNativeDNS();
        print('🔴 DNS: removeNativeDNS() returned: $success');
      } else if (state.currentType == DNSType.vpn) {
        print('🔴 DNS: Disabling VPN DNS...');
        success = await _service.disableVPNDNS();
        print('🔴 DNS: disableVPNDNS() returned: $success');
      } else {
        // No type set, nothing to disable
        print('🔴 DNS: No DNS type set, nothing to disable');
        state = state.copyWith(isLoading: false);
        return;
      }

      if (success) {
        state = DNSManagerState(
          isEnabled: false,
          isLoading: false,
          currentType: null,
          currentStatus: DNSStatus.disabled, // Red - disabled from app
        );
        try {
          ref.read(toggleDNSStateProvider.notifier).toggle(false);
          print('DNS: Synced toggle state to false');
        } catch (e) {
          print('⚠DNS: Failed to sync toggle state: $e');
        }

        print('DNS disabled. Status: disabled');
      } else {
        print('DNS: Failed to disable DNS');
        state = state.copyWith(
          isLoading: false,
          errorMessage: 'Failed to disable DNS',
        );
      }
    } catch (e, stackTrace) {
      print(' ERROR in _disableDNS ');
      print(' Error type: ${e.runtimeType}');
      print(' Error message: $e');
      print(' Stack trace:');
      print(stackTrace);

      state = state.copyWith(
        isLoading: false,
        errorMessage: 'Error: $e',
      );
    }
  }

  /// Switch DNS type (Native <-> VPN)
  Future<void> switchDNSType(DNSType newType) async {
    print('DNS: switchDNSType() to $newType started');
    try {
      state = state.copyWith(isLoading: true);

      // If currently enabled, disable first
      if (state.isEnabled) {
        print(' DNS: Current DNS is enabled, disabling first...');
        await _disableDNS();
      }

      // Update type
      print(' DNS: Setting new type to $newType');
      state = state.copyWith(currentType: newType, isLoading: true);

      // Enable new type
      print(' DNS: Enabling new type...');
      await _enableDNS();

      print('Switched to ${newType == DNSType.native ? "Native" : "VPN"} DNS');
    } catch (e, stackTrace) {
      print(' ERROR in switchDNSType ');
      print('Error type: ${e.runtimeType}');
      print('Error message: $e');
      print('Stack trace:');
      print(stackTrace);
      print(' END ERROR ');

      state = state.copyWith(
        isLoading: false,
        errorMessage: 'Failed to switch DNS type: $e',
      );
    }
  }

  /// Refresh status (useful after user comes back from Settings)
  Future<void> refreshStatus() async {
    print(' DNS: refreshStatus() called');
    await checkCurrentStatus();
  }

  /// Open iOS Settings app
  Future<void> openDNSSettings() async {
    print('DNS: openDNSSettings() called');
    try {
      await _service.openDNSSettings();
      print(' DNS: Settings opened successfully');
    } catch (e, stackTrace) {
      print(' ERROR in openDNSSettings ');
      print(' Error type: ${e.runtimeType}');
      print(' Error message: $e');
      print(' Stack trace:');
      print(stackTrace);
    }
  }
}

/// DNS Manager Provider
final dnsManagerProvider =
    NotifierProvider<DNSManagerNotifier, DNSManagerState>(() {
  return DNSManagerNotifier();
});
