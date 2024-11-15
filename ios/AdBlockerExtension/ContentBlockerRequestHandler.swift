//
//  ContentBlockerRequestHandler.swift
//  AdBlockerExtension
//
//  Created by Numan Shahid on 18/11/2024.
//

import Foundation
import os.log

class ContentBlockerRequestHandler: NSObject, NSExtensionRequestHandling {

    private let log = OSLog(subsystem: "com.adblocker.adblocker.AdBlockerExtension", category: "ContentBlocker")

    func beginRequest(with context: NSExtensionContext) {
        os_log("Extension: beginRequest called", log: log, type: .info)

        guard let sharedDefaults = UserDefaults(suiteName: "group.com.adblocker.adblocker.shared") else {
            os_log(" Extension: Failed to access shared defaults", log: log, type: .error)
            NSLog("Extension: Failed to access shared defaults")
            self.returnEmptyRules(context: context, reason: "No shared defaults")
            return
        }


        let isEnabled = sharedDefaults.bool(forKey: "contentBlockerEnabled")
        os_log("Extension: Content blocker enabled status: %{public}@", log: log, type: .info, String(isEnabled))
        NSLog("Extension: Enabled status: \(isEnabled)")

        guard isEnabled else {
            os_log(" Extension: Disabled in app - returning empty rules (blocks nothing)", log: log, type: .info)
            NSLog("Extension: Disabled - returning empty rules")
            self.returnEmptyRules(context: context, reason: "Disabled by user in app")
            return
        }

        guard let rulesJson = sharedDefaults.string(forKey: "contentBlockerRules") else {
            os_log("Extension: No rules found in shared defaults", log: log, type: .error)
            self.returnEmptyRules(context: context, reason: "No rules")
            return
        }

        os_log("Extension: Rules JSON length: %{public}d", log: log, type: .info, rulesJson.count)
        os_log("Extension: Rules JSON (first 200 chars): %{public}@", log: log, type: .info, String(rulesJson.prefix(200)))

        guard let rulesData = rulesJson.data(using: .utf8) else {
            os_log("Extension: Failed to convert rules to data", log: log, type: .error)
            self.returnEmptyRules(context: context, reason: "Conversion failed")
            return
        }

        do {
            let jsonObject = try JSONSerialization.jsonObject(with: rulesData, options: [])

            if let rulesArray = jsonObject as? [[String: Any]] {
                os_log("Extension: Valid JSON array with %{public}d rules", log: log, type: .info, rulesArray.count)

                if let firstRule = rulesArray.first {
                    os_log("Extension: First rule: %{public}@", log: log, type: .info, String(describing: firstRule))
                }
            } else {
                os_log("Extension: JSON is not an array", log: log, type: .error)
                self.returnEmptyRules(context: context, reason: "Not an array")
                return
            }

            let attachment = NSItemProvider(item: rulesData as NSSecureCoding, typeIdentifier: "public.json")
            let item = NSExtensionItem()
            item.attachments = [attachment]

            os_log("Extension: Returning %{public}d bytes of rules to Safari", log: log, type: .info, rulesData.count)
            context.completeRequest(returningItems: [item], completionHandler: nil)

        } catch {
            os_log("Extension: Invalid JSON - %{public}@", log: log, type: .error, error.localizedDescription)
            self.returnEmptyRules(context: context, reason: "Invalid JSON: \(error.localizedDescription)")
        }
    }

    private func returnEmptyRules(context: NSExtensionContext, reason: String) {
        os_log("Extension: Returning empty rules - Reason: %{public}@", log: log, type: .info, reason)
        let emptyRules = "[]".data(using: .utf8)!
        let attachment = NSItemProvider(item: emptyRules as NSSecureCoding, typeIdentifier: "public.json")
        let item = NSExtensionItem()
        item.attachments = [attachment]
        context.completeRequest(returningItems: [item], completionHandler: nil)
    }
}