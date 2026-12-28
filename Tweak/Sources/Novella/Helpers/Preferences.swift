import CoreFoundation
import Foundation
import Jinx

/// App list comes from Settings.app (system-wide plist); every toggle lives in the in-app overlay (per-app UserDefaults).
private let prefs: JinxPreferences = .init(for: "com.x6x3.novella")

private func appDefault<T>(_ key: String, _ val: T) -> T {
    UserDefaults.standard.object(forKey: key) as? T ?? val
}

struct Preferences {
    static let apps: [String]     = prefs.get(for: "apps", default: [String]())
    
    static let isEnabled: Bool    = appDefault("novella_isEnabled",    true)
    static let isGesture: Bool    = appDefault("novella_isGesture",    true)
    static let isHidden: Bool     = appDefault("novella_isHidden",     false)
    static let isExtras: Bool     = appDefault("novella_isExtras",     true)
    static let isObserver: Bool   = appDefault("novella_isObserver",   false)
    static let isPriceZero: Bool  = appDefault("novella_isPriceZero",  false)
    static let isReceipt: Bool    = appDefault("novella_isReceipt",    false)
    static let isSideloaded: Bool = appDefault("novella_isSideloaded", false)
    static let isStealth: Bool    = appDefault("novella_isStealth",    false)
    
    /// True when this app was picked in Settings > Novella
    static func isSelected() -> Bool {
        guard let bundle: CFBundle = CFBundleGetMainBundle(),
              let bundleID: String = CFBundleGetIdentifier(bundle) as? String,
              !bundleID.hasPrefix("com.apple.")
        else {
            return false
        }
        
        return apps.contains(bundleID)
    }
}
