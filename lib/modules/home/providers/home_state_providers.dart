import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../main.dart';

class ToggleSafariNotifier extends Notifier<bool> {
  @override
  bool build() {
    final prefs = ref.read(sharedPrefsProvider).prefs;
    final value = prefs.getBool('isSafariToggled') ?? true;
    print('ToggleSafariNotifier.build() - initialized with: $value');
    return value;
  }

  Future<void> toggle(bool value) async {
    print('ToggleSafariNotifier.toggle($value) - BEFORE state: $state');
    final prefs = ref.read(sharedPrefsProvider).prefs;
    final success = await prefs.setBool('isSafariToggled', value);
    if (success) {
      await prefs.reload();
      state = value;
      final savedValue = prefs.getBool('isSafariToggled');
      print('Safari toggle - Saved: $savedValue, State: $state');
    } else {
      print('Failed to save Safari toggle');
    }
  }

  void forceRefresh() {
    final prefs = ref.read(sharedPrefsProvider).prefs;
    final value = prefs.getBool('isSafariToggled') ?? true;
    print('Force refreshing Safari state: current=$state, fromPrefs=$value');
    state = value;
  }
}

class ToggleDNSNotifier extends Notifier<bool> {
  @override
  bool build() {
    final prefs = ref.read(sharedPrefsProvider).prefs;
    final value = prefs.getBool('isDNSToggled') ?? true;
    print('ToggleDNSNotifier.build() - initialized with: $value');
    return value;
  }

  Future<void> toggle(bool value) async {
    print('ToggleDNSNotifier.toggle($value) - BEFORE state: $state');
    final prefs = ref.read(sharedPrefsProvider).prefs;
    final success = await prefs.setBool('isDNSToggled', value);
    if (success) {
      await prefs.reload();
      state = value;
      final savedValue = prefs.getBool('isDNSToggled');
      print('DNS toggle - Saved: $savedValue, State: $state');
    } else {
      print('Failed to save DNS toggle');
    }
  }

  void forceRefresh() {
    final prefs = ref.read(sharedPrefsProvider).prefs;
    final value = prefs.getBool('isDNSToggled') ?? true;
    print('Force refreshing DNS state: current=$state, fromPrefs=$value');
    state = value;
  }
}

final toggleSafariStateProvider = NotifierProvider<ToggleSafariNotifier, bool>(
  ToggleSafariNotifier.new,
);

final toggleDNSStateProvider = NotifierProvider<ToggleDNSNotifier, bool>(
  ToggleDNSNotifier.new,
);

class NavigationIndexNotifier extends Notifier<int> {
  @override
  int build() => 0;

  void setIndex(int index) {
    state = index;
  }
}

class HasSeenSafariInstructionsNotifier extends Notifier<bool> {
  @override
  bool build() {
    final prefs = ref.read(sharedPrefsProvider);
    return prefs.getBool('hasSeenSafariInstructions') ?? false;
  }

  Future<void> setSeen(bool value) async {
    state = value;
    final prefs = ref.read(sharedPrefsProvider);
    await prefs.setBool('hasSeenSafariInstructions', value);
  }
}

class HasSeenDnsSettingsNotifier extends Notifier<bool> {
  @override
  bool build() {
    final prefs = ref.read(sharedPrefsProvider);
    return prefs.getBool('hasSeenDnsSettings') ?? false;
  }

  Future<void> setSeen(bool value) async {
    state = value;
    final prefs = ref.read(sharedPrefsProvider);
    await prefs.setBool('hasSeenDnsSettings', value);
  }
}

class DnsSelectionIndexNotifier extends Notifier<int> {
  @override
  int build() => 0;

  void setIndex(int index) {
    state = index;
  }
}

// Providers
final navigationIndexProvider =
    NotifierProvider<NavigationIndexNotifier, int>(NavigationIndexNotifier.new);
final hasSeenSafariInstructionsProvider =
    NotifierProvider<HasSeenSafariInstructionsNotifier, bool>(
        HasSeenSafariInstructionsNotifier.new);
final hasSeenDnsSettingsProvider =
    NotifierProvider<HasSeenDnsSettingsNotifier, bool>(
        HasSeenDnsSettingsNotifier.new);
final dnsSelectionIndexProvider =
    NotifierProvider<DnsSelectionIndexNotifier, int>(
        DnsSelectionIndexNotifier.new);
