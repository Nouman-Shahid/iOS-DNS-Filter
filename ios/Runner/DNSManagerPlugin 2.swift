// File: ios/Runner/DNSManagerPlugin.swift

import NetworkExtension
import Foundation

class DNSManagerPlugin: NSObject, FlutterPlugin {

    // MARK: - Plugin Registration
    static func register(with registrar: FlutterPluginRegistrar) {
        let channel = FlutterMethodChannel(
            name: "com.adblocker.adblocker/dns",
            binaryMessenger: registrar.messenger()
        )
        let instance = DNSManagerPlugin()
        registrar.addMethodCallDelegate(instance, channel: channel)
    }

    // MARK: - Method Handler
    func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
        switch call.method {
        // Native DNS Methods
        case "installNativeDNS":
            guard let args = call.arguments as? [String: Any] else {
                result(FlutterError(code: "INVALID_ARGS", message: "Invalid arguments", details: nil))
                return
            }
            installNativeDNS(args: args, result: result)

        case "removeNativeDNS":
            removeNativeDNS(result: result)

        case "isNativeDNSConfigured":
            isNativeDNSConfigured(result: result)

        case "isNativeDNSEnabled":
            isNativeDNSEnabled(result: result)

        // VPN DNS Methods
        case "enableVPNDNS":
            guard let args = call.arguments as? [String: Any] else {
                result(FlutterError(code: "INVALID_ARGS", message: "Invalid arguments", details: nil))
                return
            }
            enableVPNDNS(args: args, result: result)

        case "disableVPNDNS":
            disableVPNDNS(result: result)

        case "isVPNDNSConfigured":
            isVPNDNSConfigured(result: result)

        case "isVPNDNSEnabled":
            isVPNDNSEnabled(result: result)

        // General Methods
        case "getCurrentDNSType":
            getCurrentDNSType(result: result)

        case "openDNSSettings":
            openDNSSettings(result: result)

        default:
            result(FlutterMethodNotImplemented)
        }
    }

    // MARK: - Native DNS (NEDNSSettingsManager)

    private func installNativeDNS(args: [String: Any], result: @escaping FlutterResult) {
        guard let dnsServers = args["dnsServers"] as? [String] else {
            result(false)
            return
        }

        let dohServerUrl = args["dohServerUrl"] as? String
        let enableOnWiFi = args["enableOnWiFi"] as? Bool ?? true
        let enableOnCellular = args["enableOnCellular"] as? Bool ?? true

        NEDNSSettingsManager.shared().loadFromPreferences { loadError in
            if let error = loadError {
                print("❌ Native DNS Load Error: \(error.localizedDescription)")
                result(false)
                return
            }

            // Configure DNS Settings
            let dnsSettings: NEDNSSettings

            if let serverUrl = dohServerUrl, let url = URL(string: serverUrl) {
                // Use DNS over HTTPS
                let dohSettings = NEDNSOverHTTPSSettings(servers: dnsServers)
                dohSettings.serverURL = url
                dnsSettings = dohSettings
            } else {
                // Use regular DNS
                dnsSettings = NEDNSSettings(servers: dnsServers)
            }

            NEDNSSettingsManager.shared().dnsSettings = dnsSettings
            NEDNSSettingsManager.shared().localizedDescription = "Ad Blocker DNS"

            // Configure on-demand rules
            var rules: [NEOnDemandRule] = []

            if enableOnWiFi {
                let wifiRule = NEOnDemandRuleConnect()
                wifiRule.interfaceTypeMatch = .wiFi
                rules.append(wifiRule)
            }

            if enableOnCellular {
                let cellularRule = NEOnDemandRuleConnect()
                cellularRule.interfaceTypeMatch = .cellular
                rules.append(cellularRule)
            }

            NEDNSSettingsManager.shared().onDemandRules = rules

            // Save configuration
            NEDNSSettingsManager.shared().saveToPreferences { saveError in
                if let error = saveError {
                    print("❌ Native DNS Save Error: \(error.localizedDescription)")
                    result(false)
                } else {
                    print("✅ Native DNS configuration saved successfully")
                    result(true)
                }
            }
        }
    }

    private func removeNativeDNS(result: @escaping FlutterResult) {
        NEDNSSettingsManager.shared().loadFromPreferences { loadError in
            if let error = loadError {
                print("❌ Native DNS Load Error: \(error.localizedDescription)")
                result(false)
                return
            }

            NEDNSSettingsManager.shared().removeFromPreferences { removeError in
                if let error = removeError {
                    print("❌ Native DNS Remove Error: \(error.localizedDescription)")
                    result(false)
                } else {
                    print("✅ Native DNS removed successfully")
                    result(true)
                }
            }
        }
    }

    private func isNativeDNSConfigured(result: @escaping FlutterResult) {
        NEDNSSettingsManager.shared().loadFromPreferences { loadError in
            if let error = loadError {
                print("ℹ️ Native DNS not configured: \(error.localizedDescription)")
                result(false)
                return
            }

            // Check if DNS settings exist
            let isConfigured = NEDNSSettingsManager.shared().dnsSettings != nil
            result(isConfigured)
        }
    }

    private func isNativeDNSEnabled(result: @escaping FlutterResult) {
        NEDNSSettingsManager.shared().loadFromPreferences { loadError in
            if let error = loadError {
                print("❌ Native DNS Check Error: \(error.localizedDescription)")
                result(false)
                return
            }

            // Check if enabled by user in Settings
            let isEnabled = NEDNSSettingsManager.shared().isEnabled
            result(isEnabled)
        }
    }

    // MARK: - VPN DNS (Dummy VPN with NEVPNManager)

    private func enableVPNDNS(args: [String: Any], result: @escaping FlutterResult) {
        guard let dnsServers = args["dnsServers"] as? [String] else {
            result(false)
            return
        }

        let enableOnWiFi = args["enableOnWiFi"] as? Bool ?? true
        let enableOnCellular = args["enableOnCellular"] as? Bool ?? true

        // Load existing VPN configurations
        NETunnelProviderManager.loadAllFromPreferences { managers, error in
            if let error = error {
                print("❌ VPN Load Error: \(error.localizedDescription)")
                result(false)
                return
            }

            // Use existing manager or create new one
            let manager = managers?.first ?? NETunnelProviderManager()

            // Configure protocol
            let proto = NETunnelProviderProtocol()

            // IMPORTANT: This should match your Network Extension bundle ID
            proto.providerBundleIdentifier = "com.yourapp.dummy"
            proto.serverAddress = "localhost" // Dummy server address

            // Configure DNS servers
            let dnsSettings = NEDNSSettings(servers: dnsServers)
            dnsSettings.matchDomains = [""] // Empty string means match all domains

            proto.includeAllNetworks = true
            proto.excludeLocalNetworks = false

            // Set configuration
            manager.protocolConfiguration = proto
            manager.localizedDescription = "Ad Block VPN"
            manager.isEnabled = true

            // Configure on-demand rules
            var rules: [NEOnDemandRule] = []

            if enableOnWiFi {
                let wifiRule = NEOnDemandRuleConnect()
                wifiRule.interfaceTypeMatch = .wiFi
                rules.append(wifiRule)
            }

            if enableOnCellular {
                let cellularRule = NEOnDemandRuleConnect()
                cellularRule.interfaceTypeMatch = .cellular
                rules.append(cellularRule)
            }

            if !rules.isEmpty {
                manager.onDemandRules = rules
                manager.isOnDemandEnabled = true
            }

            // Save and connect
            manager.saveToPreferences { saveError in
                if let error = saveError {
                    print("❌ VPN Save Error: \(error.localizedDescription)")
                    result(false)
                    return
                }

                print("✅ VPN configuration saved")

                // Reload to get the saved manager
                manager.loadFromPreferences { loadError in
                    if let error = loadError {
                        print("❌ VPN Reload Error: \(error.localizedDescription)")
                        result(false)
                        return
                    }

                    // Start VPN connection
                    do {
                        try manager.connection.startVPNTunnel()
                        print("✅ VPN started successfully")
                        result(true)
                    } catch {
                        print("❌ VPN Start Error: \(error.localizedDescription)")
                        result(false)
                    }
                }
            }
        }
    }

    private func disableVPNDNS(result: @escaping FlutterResult) {
        NETunnelProviderManager.loadAllFromPreferences { managers, error in
            if let error = error {
                print("❌ VPN Load Error: \(error.localizedDescription)")
                result(false)
                return
            }

            guard let manager = managers?.first else {
                print("ℹ️ No VPN configuration found")
                result(true)
                return
            }

            // Stop connection
            manager.connection.stopVPNTunnel()

            // Disable and save
            manager.isEnabled = false
            manager.saveToPreferences { saveError in
                if let error = saveError {
                    print("❌ VPN Disable Error: \(error.localizedDescription)")
                    result(false)
                } else {
                    print("✅ VPN disabled successfully")
                    result(true)
                }
            }
        }
    }

    private func isVPNDNSConfigured(result: @escaping FlutterResult) {
        NETunnelProviderManager.loadAllFromPreferences { managers, error in
            if let error = error {
                print("ℹ️ VPN not configured: \(error.localizedDescription)")
                result(false)
                return
            }

            // Check if VPN configuration exists
            let isConfigured = managers?.first != nil && managers?.first?.isEnabled == true
            result(isConfigured)
        }
    }

    private func isVPNDNSEnabled(result: @escaping FlutterResult) {
        NETunnelProviderManager.loadAllFromPreferences { managers, error in
            if let error = error {
                print("❌ VPN Check Error: \(error.localizedDescription)")
                result(false)
                return
            }

            guard let manager = managers?.first else {
                result(false)
                return
            }

            // Check if VPN is enabled and connected
            let isEnabled = manager.isEnabled &&
                           manager.connection.status != .disconnected &&
                           manager.connection.status != .disconnecting
            result(isEnabled)
        }
    }

    // MARK: - General Methods

    private func getCurrentDNSType(result: @escaping FlutterResult) {
        // Check VPN first
        NETunnelProviderManager.loadAllFromPreferences { managers, _ in
            if let manager = managers?.first,
               manager.isEnabled && manager.connection.status != .disconnected {
                result("vpn")
                return
            }

            // Check Native DNS
            NEDNSSettingsManager.shared().loadFromPreferences { _ in
                if NEDNSSettingsManager.shared().dnsSettings != nil {
                    result("native")
                } else {
                    result(nil)
                }
            }
        }
    }

    private func openDNSSettings(result: @escaping FlutterResult) {
        // Open iOS Settings app
        if let url = URL(string: UIApplication.openSettingsURLString) {
            if UIApplication.shared.canOpenURL(url) {
                UIApplication.shared.open(url, options: [:]) { success in
                    result(success)
                }
            } else {
                result(false)
            }
        } else {
            result(false)
        }
    }
}

