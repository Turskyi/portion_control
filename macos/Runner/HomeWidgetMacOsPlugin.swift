import Cocoa
import FlutterMacOS
import WidgetKit

public class HomeWidgetMacOsPlugin: NSObject {
    private var appGroupId: String? = "group.portioncontrol.macos"

    public static func register(with registrar: FlutterPluginRegistrar) {
        let channel = FlutterMethodChannel(name: "home_widget", binaryMessenger: registrar.messenger)
        let instance = HomeWidgetMacOsPlugin()
        registrar.addMethodCallDelegate(instance, channel: channel)
    }

    private func saveToAllDefaults(key: String, value: Any?) {
        let suites = [
            appGroupId ?? "group.portioncontrol.macos",
            "group.portioncontrol.macos",
            "group.dmytrowidget",
            "26QZ8BPZFL.group.portioncontrol.macos"
        ]
        for suite in suites {
            if let defaults = UserDefaults(suiteName: suite) {
                if let val = value {
                    defaults.set(val, forKey: key)
                } else {
                    defaults.removeObject(forKey: key)
                }
                defaults.synchronize()
            }
        }
        if let val = value {
            UserDefaults.standard.set(val, forKey: key)
        } else {
            UserDefaults.standard.removeObject(forKey: key)
        }
        UserDefaults.standard.synchronize()
    }
}

extension HomeWidgetMacOsPlugin: FlutterPlugin {
    public func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
        print("[HomeWidgetMacOsPlugin] handle method call: \(call.method)")
        switch call.method {
        case "setAppGroupId":
            if let args = call.arguments as? [String: Any],
               let groupId = args["groupId"] as? String {
                self.appGroupId = groupId
                print("[HomeWidgetMacOsPlugin] setAppGroupId set to \(groupId)")
                result(nil)
            } else if let args = call.arguments as? [Any],
                      let groupId = args.first as? String {
                self.appGroupId = groupId
                print("[HomeWidgetMacOsPlugin] setAppGroupId set to \(groupId)")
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
            saveToAllDefaults(key: id, value: data)
            print("[HomeWidgetMacOsPlugin] saveWidgetData: \(id) = \(data ?? "nil")")
            result(true)
        case "saveWidgetImage":
            guard let args = call.arguments as? [String: Any],
                  let key = args["key"] as? String,
                  let srcPath = args["path"] as? String else {
                result(FlutterError(code: "INVALID_ARGUMENTS", message: "key and path required", details: nil))
                return
            }
            do {
                let imageData = try Data(contentsOf: URL(fileURLWithPath: srcPath))
                saveToAllDefaults(key: key, value: imageData)
                print("[HomeWidgetMacOsPlugin] saveWidgetImage stored \(key) image data (\(imageData.count) bytes)")
                result(srcPath)
            } catch {
                print("[HomeWidgetMacOsPlugin] saveWidgetImage error reading image at \(srcPath): \(error)")
                result(srcPath)
            }
        case "getWidgetData":
            guard let args = call.arguments as? [String: Any],
                  let id = args["id"] as? String else {
                result(FlutterError(code: "INVALID_ARGUMENTS", message: "id is required", details: nil))
                return
            }
            let defaults = UserDefaults(suiteName: appGroupId ?? "group.portioncontrol.macos") ?? UserDefaults.standard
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
            result(containerURL?.path)
        case "updateWidget":
            print("[HomeWidgetMacOsPlugin] updateWidget calling WidgetCenter.shared.reloadAllTimelines()")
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
