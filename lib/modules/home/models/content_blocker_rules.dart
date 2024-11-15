// content_blocker_rules.dart

class ContentBlockerRule {
  final Map<String, dynamic> trigger;
  final Map<String, dynamic> action;

  ContentBlockerRule({
    required this.trigger,
    required this.action,
  });

  Map<String, dynamic> toJson() {
    return {
      'trigger': trigger,
      'action': action,
    };
  }

  factory ContentBlockerRule.fromJson(Map<String, dynamic> json) {
    return ContentBlockerRule(
      trigger: json['trigger'] as Map<String, dynamic>,
      action: json['action'] as Map<String, dynamic>,
    );
  }
}

/// Predefined ad blocking rules with CORRECT Safari format
class ContentBlockerRules {
  static List<ContentBlockerRule> getDefaultRules() {
    return [
      // Block Google Ads
      ContentBlockerRule(
        trigger: {
          'url-filter': 'googleadservices\\.com',
          'resource-type': ['script', 'image', 'style-sheet'],
        },
        action: {'type': 'block'},
      ),
      ContentBlockerRule(
        trigger: {
          'url-filter': 'googlesyndication\\.com',
          'resource-type': ['script', 'image'],
        },
        action: {'type': 'block'},
      ),
      ContentBlockerRule(
        trigger: {
          'url-filter': 'doubleclick\\.net',
          'resource-type': ['script', 'image'],
        },
        action: {'type': 'block'},
      ),

      // Block Facebook tracking
      ContentBlockerRule(
        trigger: {
          'url-filter': 'facebook\\.com/plugins',
          'resource-type': ['script'],
        },
        action: {'type': 'block'},
      ),
      ContentBlockerRule(
        trigger: {
          'url-filter': 'facebook\\.com/tr',
          'resource-type': ['script', 'image'],
        },
        action: {'type': 'block'},
      ),

      // Block Google Analytics
      ContentBlockerRule(
        trigger: {
          'url-filter': 'google-analytics\\.com',
          'resource-type': ['script'],
        },
        action: {'type': 'block'},
      ),
      ContentBlockerRule(
        trigger: {
          'url-filter': 'googletagmanager\\.com',
          'resource-type': ['script'],
        },
        action: {'type': 'block'},
      ),

      // Block common ad servers
      ContentBlockerRule(
        trigger: {
          'url-filter': 'adservice',
          'resource-type': ['script', 'image'],
        },
        action: {'type': 'block'},
      ),
      ContentBlockerRule(
        trigger: {
          'url-filter': '/ads/',
          'resource-type': ['script', 'image'],
        },
        action: {'type': 'block'},
      ),

      // Block tracking pixels
      ContentBlockerRule(
        trigger: {
          'url-filter': 'pixel',
          'resource-type': ['image'],
        },
        action: {'type': 'block'},
      ),

      // Block ad networks
      ContentBlockerRule(
        trigger: {
          'url-filter': 'adnxs\\.com',
          'resource-type': ['script', 'image'],
        },
        action: {'type': 'block'},
      ),
      ContentBlockerRule(
        trigger: {
          'url-filter': 'advertising\\.com',
          'resource-type': ['script', 'image'],
        },
        action: {'type': 'block'},
      ),
    ];
  }

  // Aggressive blocking - use this for testing
  static List<ContentBlockerRule> getAggressiveRules() {
    return [
      // Block ALL images from ad domains (for testing)
      ContentBlockerRule(
        trigger: {
          'url-filter': '.*',
          'if-domain': [
            '*doubleclick.net',
            '*googlesyndication.com',
            '*googleadservices.com',
            '*google-analytics.com',
          ],
        },
        action: {'type': 'block'},
      ),

      // Block common patterns
      ContentBlockerRule(
        trigger: {
          'url-filter': '(ad|ads|advert|banner|sponsor|track)',
          'resource-type': ['script', 'image', 'style-sheet'],
        },
        action: {'type': 'block'},
      ),
    ];
  }
}
