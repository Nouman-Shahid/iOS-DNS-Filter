import 'dart:convert';
import 'package:flutter/services.dart';

import '../modules/home/models/content_blocker_rules.dart';

/// Service to manage Safari Content Blocker functionality
/// This communicates with native iOS code via Method Channel
import 'dart:convert';
import 'package:flutter/services.dart';
import '../modules/home/models/content_blocker_rules.dart';

class SafariContentBlockerService {
  static const MethodChannel _channel =
      MethodChannel('com.adblocker.adblocker/safari');

  /// Enable Safari content blocker with default rules
  Future<bool> enableContentBlocker() async {
    try {
      print('🦁 Service: Preparing rules...');
      final rules = ContentBlockerRules.getDefaultRules();
      final rulesJson = rules.map((rule) => rule.toJson()).toList();
      final rulesString = jsonEncode(rulesJson);

      print('🦁 Service: Rules count: ${rules.length}');
      print(
          '🦁 Service: Rules JSON (first 200 chars): ${rulesString.substring(0, rulesString.length > 200 ? 200 : rulesString.length)}...');

      final result = await _channel.invokeMethod<bool>(
        'enableContentBlocker',
        {'rules': rulesString},
      );

      print('🦁 Service: Native returned: $result');
      return result ?? false;
    } on PlatformException catch (e) {
      print('❌ Service Error: ${e.code} - ${e.message}');
      print('❌ Service Details: ${e.details}');
      return false;
    } catch (e) {
      print('❌ Service Unexpected error: $e');
      return false;
    }
  }

  /// Disable Safari content blocker
  Future<bool> disableContentBlocker() async {
    try {
      print('🦁 Service: Calling disableContentBlocker...');
      final result = await _channel.invokeMethod<bool>('disableContentBlocker');
      print('🦁 Service: Disable returned: $result');
      return result ?? false;
    } on PlatformException catch (e) {
      print('❌ Service Error disabling: ${e.code} - ${e.message}');
      return false;
    } catch (e) {
      print('❌ Service Unexpected error: $e');
      return false;
    }
  }

  /// Check if content blocker is currently enabled
  Future<bool> isContentBlockerEnabled() async {
    try {
      print('🦁 Service: Checking if enabled...');
      final result =
          await _channel.invokeMethod<bool>('isContentBlockerEnabled');
      print('🦁 Service: isEnabled returned: $result');
      return result ?? false;
    } on PlatformException catch (e) {
      print('❌ Service Error checking status: ${e.code} - ${e.message}');
      return false;
    } catch (e) {
      print('❌ Service Unexpected error: $e');
      return false;
    }
  }

  /// Reload content blocker rules (useful after updating rules)
  Future<bool> reloadContentBlocker() async {
    try {
      print('🦁 Service: Reloading content blocker...');
      final result = await _channel.invokeMethod<bool>('reloadContentBlocker');
      print('🦁 Service: Reload returned: $result');
      return result ?? false;
    } on PlatformException catch (e) {
      print('❌ Service Error reloading: ${e.code} - ${e.message}');
      return false;
    } catch (e) {
      print('❌ Service Unexpected error: $e');
      return false;
    }
  }

  /// Update content blocker with custom rules
  Future<bool> updateRules(List<ContentBlockerRule> rules) async {
    try {
      print('🦁 Service: Updating with ${rules.length} custom rules...');
      final rulesJson = rules.map((rule) => rule.toJson()).toList();
      final rulesString = jsonEncode(rulesJson);

      print(
          '🦁 Service: Custom rules JSON (first 200 chars): ${rulesString.substring(0, rulesString.length > 200 ? 200 : rulesString.length)}...');

      final result = await _channel.invokeMethod<bool>(
        'updateRules',
        {'rules': rulesString},
      );

      print('🦁 Service: Update returned: $result');
      return result ?? false;
    } on PlatformException catch (e) {
      print('❌ Service Error updating rules: ${e.code} - ${e.message}');
      return false;
    } catch (e) {
      print('❌ Service Unexpected error: $e');
      return false;
    }
  }
}
