
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../modules/home/providers/dns_provider.dart';

/// DNS Manager Service - Handles all platform channel communication
class DNSManagerService {
  static const platform = MethodChannel('com.adblocker.adblocker/dns');

  static const List<String> adBlockDNS = ['1.1.1.2', '1.0.0.2'];
  static const String dohUrl = 'https://security.cloudflare-dns.com/dns-query';

  // ==========================================
  // NATIVE DNS Methods (NEDNSSettingsManager)
  // ==========================================

  /// Install Native DNS configuration
  Future<bool> installNativeDNS({
    List<String>? dnsServers,
    String? dohServerUrl,
    bool enableOnWiFi = true,
    bool enableOnCellular = true,
  }) async {
    try {
      final result = await platform.invokeMethod('installNativeDNS', {
        'dnsServers': dnsServers ?? adBlockDNS,
        'dohServerUrl': dohServerUrl ?? dohUrl,
        'enableOnWiFi': enableOnWiFi,
        'enableOnCellular': enableOnCellular,
      });
      return result == true;
    } catch (e) {
      print('❌ Error installing native DNS: $e');
      return false;
    }
  }

  /// Remove Native DNS configuration
  Future<bool> removeNativeDNS() async {
    try {
      final result = await platform.invokeMethod('removeNativeDNS');
      return result == true;
    } catch (e) {
      print('❌ Error removing native DNS: $e');
      return false;
    }
  }

  /// Check if Native DNS configuration exists (installed in app)
  Future<bool> isNativeDNSConfigured() async {
    try {
      final result = await platform.invokeMethod('isNativeDNSConfigured');
      return result == true;
    } catch (e) {
      print('❌ Error checking native DNS configuration: $e');
      return false;
    }
  }

  /// Check if Native DNS is actually enabled by user in Settings
  Future<bool> isNativeDNSEnabled() async {
    try {
      final result = await platform.invokeMethod('isNativeDNSEnabled');
      return result == true;
    } catch (e) {
      return false;
    }
  }

  // ==========================================
  // VPN DNS Methods (Dummy VPN)
  // ==========================================

  /// Enable VPN DNS
  Future<bool> enableVPNDNS({
    List<String>? dnsServers,
    bool enableOnWiFi = true,
    bool enableOnCellular = true,
  }) async {
    try {
      final result = await platform.invokeMethod('enableVPNDNS', {
        'dnsServers': dnsServers ?? adBlockDNS,
        'enableOnWiFi': enableOnWiFi,
        'enableOnCellular': enableOnCellular,
      });
      return result == true;
    } catch (e) {
      print('❌ Error enabling VPN DNS: $e');
      return false;
    }
  }

  /// Disable VPN DNS
  Future<bool> disableVPNDNS() async {
    try {
      final result = await platform.invokeMethod('disableVPNDNS');
      return result == true;
    } catch (e) {
      print('❌ Error disabling VPN DNS: $e');
      return false;
    }
  }

  /// Check if VPN DNS is configured
  Future<bool> isVPNDNSConfigured() async {
    try {
      final result = await platform.invokeMethod('isVPNDNSConfigured');
      return result == true;
    } catch (e) {
      return false;
    }
  }

  /// Check if VPN DNS is enabled and connected
  Future<bool> isVPNDNSEnabled() async {
    try {
      final result = await platform.invokeMethod('isVPNDNSEnabled');
      return result == true;
    } catch (e) {
      return false;
    }
  }

  // ==========================================
  // General Methods
  // ==========================================

  /// Get current DNS type being used
  Future<DNSType?> getCurrentDNSType() async {
    try {
      final result = await platform.invokeMethod('getCurrentDNSType');
      if (result == 'native') return DNSType.native;
      if (result == 'vpn') return DNSType.vpn;
      return null;
    } catch (e) {
      print('❌ Error getting current DNS type: $e');
      return null;
    }
  }

  /// Open iOS Settings app to DNS settings page
  Future<void> openDNSSettings() async {
    try {
      await platform.invokeMethod('openDNSSettings');
    } catch (e) {
      print('❌ Error opening settings: $e');
    }
  }
}

/// DNS Manager Service Provider
final dnsManagerServiceProvider = Provider<DNSManagerService>((ref) {
  return DNSManagerService();
});