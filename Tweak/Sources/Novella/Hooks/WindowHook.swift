import Jinx
import UIKit

@available(iOS 15, *)
struct WindowHook: Hook {
    typealias T = @convention(c) (UIWindow, Selector) -> Void
    
    let cls: AnyClass? = UIWindow.self
    let sel: Selector = #selector(UIWindow.becomeKey)
    let replace: T = { obj, sel in
        orig(obj, sel)
        
        guard !NovellaController.shared.windows.contains(obj) else {
            return
        }
        
        let gesture = BindableGesture {
            NovellaController.shared.toggleFromGesture()
        }
        
        gesture.numberOfTouchesRequired = 3
        obj.addGestureRecognizer(gesture)
        
        NovellaController.shared.windows.append(obj)
    }
}
