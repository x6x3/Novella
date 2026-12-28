import Foundation
import Jinx
import UIKit

struct Tweak {
    static func ctor() {
        guard CommandLine.arguments[0].hasPrefix("/var/containers/Bundle/Application"),
              Preferences.isSelected()
        else {
            return
        }
        
        novellaLog("Novella loaded")
        
        // Overlay first, so the user can always re-enable things
        
        if #available(iOS 15, *) {
            if Preferences.isGesture { WindowHook().hook() }
            if !Preferences.isHidden { NovellaController.autoShow() }
        }
        
        guard Preferences.isEnabled else {
            return
        }
        
        CanPayHook().hook()
        TransactionHook().hook()
        
        if Preferences.isPriceZero { ProductHook().hook() }
        if Preferences.isObserver {
            ObserverHook().hook()
            RemoveObserverHook().hook()
        }
        if Preferences.isSideloaded { DelegateHook().hook() }
        if Preferences.isStealth {
            DyldHook().hook()
            DladdrHook().hook()
            SysctlHook().hook()
        }
        
        if Preferences.isExtras { SDKHooks.install() }
        
        if Preferences.isReceipt {
            ReceiptHook().hook()
            URLHook().hook()
            URLProtocol.registerClass(NovellaURLProtocol.self)
        }
    }
}

@_cdecl("jinx_entry")
func jinxEntry() {
    Tweak.ctor()
}
