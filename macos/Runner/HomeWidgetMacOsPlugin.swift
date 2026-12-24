import Cocoa
import FlutterMacOS
import WidgetKit

public class HomeWidgetMacOsPlugin: NSObject {
    private var appGroupId: String?

    public static func register(with registrar: FlutterPluginRegistrar) {
        let channel = FlutterMethodChannel(name: "home_widget", binaryMessenger: registrar.messenger)
        let instance = HomeWidgetMacOsPlugin()
        registrar.addMethodCallDelegate(instance, channel: channel)
    }

    private func userDefaults() -> UserDefaults {
        let groupId = appGroupId ?? "group.portioncontrol.macos"
        if let defaults = UserDefaults(suiteName: groupId) {
            return defaults
        }
        if let defaults = UserDefaults(suiteName: "26QZ8BPZFL.\(groupId)") {
            return defaults
        }
        return UserDefaults.standard
    }
}

extension HomeWidgetMacOsPlugin: FlutterPlugin {
    public func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
        switch call.method {
        case "setAppGroupId":
            if let args = call.arguments as? [String: Any],
               let groupId = args["groupId"] as? String {
                self.appGroupId = groupId
                result(nil)
            } else if let args = call.arguments as? [Any],
                      let groupId = args.first as? String {
                self.appGroupId = groupId
                result(nil)
            } else {
                result(FlutterError(code: "INVALID_ARGUMENTS", message: "groupId is required", details: nil))
            }
        case "saveWidgetData":
            guard let args = call.arguments as? [String: Any],
                  let id = args["id"] as? String else {
                result(FlutterError(code: "INVALID_ARGUMENTS", message: "id is required", details: nil))
                return
            }
            let data = args["data"]
            let defaults = userDefaults()
            if let data = data {
                defaults.set(data, forKey: id)
            } else {
                defaults.removeObject(forKey: id)
            }
            defaults.synchronize()
            result(true)
        case "saveWidgetImage":
            guard let args = call.arguments as? [String: Any],
                  let key = args["key"] as? String,
                  let srcPath = args["path"] as? String else {
                result(FlutterError(code: "INVALID_ARGUMENTS", message: "key and path required", details: nil))
                return
            }
            let targetGroupId = self.appGroupId ?? "group.portioncontrol.macos"
            var savedPath: String? = nil

            var containerURL = FileManager.default.containerURL(forSecurityApplicationGroupIdentifier: targetGroupId)
            if containerURL == nil {
                containerURL = FileManager.default.containerURL(forSecurityApplicationGroupIdentifier: "26QZ8BPZFL.\(targetGroupId)")
            }

            if let container = containerURL {
                let dirURL = container.appendingPathComponent("home_widget")
                do {
                    try FileManager.default.createDirectory(at: dirURL, withIntermediateDirectories: true, attributes: nil)
                    let destURL = dirURL.appendingPathComponent("\(key).png")
                    if FileManager.default.fileExists(atPath: destURL.path) {
                        try FileManager.default.removeItem(at: destURL)
                    }
                    try FileManager.default.copyItem(at: URL(fileURLWithPath: srcPath), to: destURL)
                    savedPath = destURL.path
                    userDefaults().set(savedPath, forKey: key)
                    userDefaults().synchronize()
                } catch {
                    print("HomeWidgetMacOsPlugin error copying image: \(error)")
                }
            }
            result(savedPath ?? srcPath)
        case "getWidgetData":
            guard let args = call.arguments as? [String: Any],
                  let id = args["id"] as? String else {
                result(FlutterError(code: "INVALID_ARGUMENTS", message: "id is required", details: nil))
                return
            }
            let defaults = userDefaults()
            let value = defaults.object(forKey: id)
            result(value)
        case "getAppGroupPath":
            var targetGroupId = self.appGroupId
            if let args = call.arguments as? [String: Any],
               let groupId = args["groupId"] as? String {
                targetGroupId = groupId
            } else if let args = call.arguments as? [Any],
                      let groupId = args.first as? String {
                targetGroupId = groupId
            }
            let groupId = targetGroupId ?? "group.portioncontrol.macos"
            let containerURL = FileManager.default.containerURL(forSecurityApplicationGroupIdentifier: groupId)
                ?? FileManager.default.containerURL(forSecurityApplicationGroupIdentifier: "26QZ8BPZFL.\(groupId)")
            result(containerURL?.path)
        case "updateWidget":
            if #available(macOS 11.0, *) {
                WidgetCenter.shared.reloadAllTimelines()
            }
            result(true)
        case "requestPinWidget":
            result(nil)
        default:
            result(FlutterMethodNotImplemented)
        }
    }
}
