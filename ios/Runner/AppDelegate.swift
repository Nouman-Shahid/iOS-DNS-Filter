import UIKit
import Flutter
import SafariServices

@main
@objc class AppDelegate: FlutterAppDelegate {
    private let SAFARI_CHANNEL = "com.adblocker.adblocker/safari"

    override func application(
        _ application: UIApplication,
        didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
    ) -> Bool {
        print("APP STARTING")

        GeneratedPluginRegistrant.register(with: self)
        print("Plugins registered")

        if let registrar = self.registrar(forPlugin: "SafariPlugin") {
            let safariChannel = FlutterMethodChannel(
                name: SAFARI_CHANNEL,
                binaryMessenger: registrar.messenger()
            )

            safariChannel.setMethodCallHandler { [weak self] (call, result) in
                print("Safari channel received method: \(call.method)")
                self?.handleSafariMethodCall(call: call, result: result)
            }
            print(" Safari channel registered")
        } else {
            print("Failed to register Safari channel")
        }

        if let registrar = self.registrar(forPlugin: "DNSManagerPlugin") {
            DNSManagerPlugin.register(with: registrar)
            print("DNS Manager registered")
        }

        return super.application(application, didFinishLaunchingWithOptions: launchOptions)
    }

    private func handleSafariMethodCall(call: FlutterMethodCall, result: @escaping FlutterResult) {
        print("Handling Safari method: \(call.method)")

        switch call.method {
        case "enableContentBlocker":
            enableContentBlocker(call: call, result: result)
        case "disableContentBlocker":
            disableContentBlocker(result: result)
        case "isContentBlockerEnabled":
            checkContentBlockerStatus(result: result)
        case "reloadContentBlocker":
            reloadContentBlocker(result: result)
        case "updateRules":
            updateRules(call: call, result: result)
        default:
            print("Method not implemented: \(call.method)")
            result(FlutterMethodNotImplemented)
        }
    }

    private func enableContentBlocker(call: FlutterMethodCall, result: @escaping FlutterResult) {
        print("enableContentBlocker called")

        guard let args = call.arguments as? [String: Any] else {
            print("No arguments provided")
            result(false)
            return
        }

        print("Arguments: \(args.keys)")

        guard let rulesJson = args["rules"] as? String else {
            print("Invalid arguments - no 'rules' key or wrong type")
            print("Available keys: \(args.keys)")
            if let rulesValue = args["rules"] {
                print(" Rules value type: \(type(of: rulesValue))")
            }
            result(false)
            return
        }

        print("Rules JSON received - Length: \(rulesJson.count)")
        print("Rules JSON (first 500 chars): \(rulesJson.prefix(500))")

        guard let rulesData = rulesJson.data(using: .utf8) else {
            print("Failed to convert rules string to data")
            result(false)
            return
        }

        do {
            let jsonObject = try JSONSerialization.jsonObject(with: rulesData, options: [])
            if let rulesArray = jsonObject as? [[String: Any]] {
                print("Valid JSON array with \(rulesArray.count) rules")
                if let firstRule = rulesArray.first {
                    print("First rule: \(firstRule)")
                }
            } else {
                print("JSON is not an array")
                result(false)
                return
            }
        } catch {
            print("Invalid JSON: \(error.localizedDescription)")
            result(false)
            return
        }

        let groupIdentifier = "group.com.adblocker.adblocker.shared"
        print(" Attempting to access shared defaults: \(groupIdentifier)")

        guard let sharedDefaults = UserDefaults(suiteName: groupIdentifier) else {
            print(" Failed to access shared defaults - check App Groups in capabilities")
            result(false)
            return
        }

        print(" Accessed shared defaults successfully")

        sharedDefaults.set(rulesJson, forKey: "contentBlockerRules")
        sharedDefaults.set(true, forKey: "contentBlockerEnabled")
        sharedDefaults.synchronize()
        print("Rules saved to shared defaults")

        if let savedRules = sharedDefaults.string(forKey: "contentBlockerRules") {
            print("Verified - Saved rules length: \(savedRules.count)")
        } else {
            print("Failed to verify saved rules")
        }

        let isEnabled = sharedDefaults.bool(forKey: "contentBlockerEnabled")
        print(" Verified - Enabled flag: \(isEnabled)")

        let extensionIdentifier = "com.adblocker.adblocker.AdBlockerExtension"
        print(" Reloading extension: \(extensionIdentifier)")

        SFContentBlockerManager.reloadContentBlocker(
            withIdentifier: extensionIdentifier
        ) { error in
            if let error = error {
                print(" RELOAD FAILED")
                print(" Error: \(error.localizedDescription)")
                print(" Code: \((error as NSError).code)")
                print(" Domain: \((error as NSError).domain)")
                print(" User Info: \((error as NSError).userInfo)")
                result(false)
            } else {
                print("Content blocker reloaded successfully")

                SFContentBlockerManager.getStateOfContentBlocker(withIdentifier: extensionIdentifier) { state, stateError in
                    if let stateError = stateError {
                        print("Failed to get state: \(stateError.localizedDescription)")
                    } else if let state = state {
                        print("Extension state - Enabled: \(state.isEnabled)")
                    } else {
                        print("No state returned")
                    }
                }

                result(true)
            }
        }
    }

    private func disableContentBlocker(result: @escaping FlutterResult) {
        print("disableContentBlocker called")

        let groupIdentifier = "group.com.adblocker.adblocker.shared"

        guard let sharedDefaults = UserDefaults(suiteName: groupIdentifier) else {
            print("Failed to access shared defaults")
            result(false)
            return
        }

        sharedDefaults.set(false, forKey: "contentBlockerEnabled")
        sharedDefaults.removeObject(forKey: "contentBlockerRules")
        sharedDefaults.synchronize()
        print("Disabled flag set, rules removed")

        SFContentBlockerManager.reloadContentBlocker(
            withIdentifier: "com.adblocker.adblocker.AdBlockerExtension"
        ) { error in
            if let error = error {
                print("Reload returned error (expected): \(error.localizedDescription)")
                result(true)
            } else {
                print("Extension reloaded - will now block nothing")
                result(true)
            }
        }

    }

    private func checkContentBlockerStatus(result: @escaping FlutterResult) {
        print("checkContentBlockerStatus called")

        let groupIdentifier = "group.com.adblocker.adblocker.shared"

        guard let sharedDefaults = UserDefaults(suiteName: groupIdentifier) else {
            print("Failed to access shared defaults")
            result(false)
            return
        }

        let isEnabled = sharedDefaults.bool(forKey: "contentBlockerEnabled")
        print("Content blocker status from UserDefaults: \(isEnabled)")
        SFContentBlockerManager.getStateOfContentBlocker(
            withIdentifier: "com.adblocker.adblocker.AdBlockerExtension"
        ) { state, error in
            if let error = error {
                print("Failed to get Safari state: \(error.localizedDescription)")
            } else if let state = state {
                print("Safari extension state - Enabled: \(state.isEnabled)")
            }
        }

        result(isEnabled)
    }

    private func reloadContentBlocker(result: @escaping FlutterResult) {
        print("reloadContentBlocker called")

        SFContentBlockerManager.reloadContentBlocker(
            withIdentifier: "com.adblocker.adblocker.AdBlockerExtension"
        ) { error in
            if let error = error {
                print("Reload failed: \(error.localizedDescription)")
                result(false)
            } else {
                print("Content blocker reloaded successfully")
                result(true)
            }
        }
    }

    private func updateRules(call: FlutterMethodCall, result: @escaping FlutterResult) {
        print("updateRules called")

        guard let args = call.arguments as? [String: Any],
              let rulesJson = args["rules"] as? String else {
            print("Invalid arguments")
            result(false)
            return
        }

        let groupIdentifier = "group.com.adblocker.adblocker.shared"

        guard let sharedDefaults = UserDefaults(suiteName: groupIdentifier) else {
            print("Failed to access shared defaults")
            result(false)
            return
        }

        sharedDefaults.set(rulesJson, forKey: "contentBlockerRules")
        sharedDefaults.synchronize()
        print("Rules updated in shared defaults")

        SFContentBlockerManager.reloadContentBlocker(
            withIdentifier: "com.adblocker.adblocker.AdBlockerExtension"
        ) { error in
            if let error = error {
                print("Update failed: \(error.localizedDescription)")
                result(false)
            } else {
                print("Rules updated successfully")
                result(true)
            }
        }
    }
}