import SwiftUI
import UIKit

@available(iOS 15, *)
final class NovellaController: UIViewController {
    static let shared: NovellaController = .init()
    
    var model: NovellaModel = .shared
    var host: UIView = .init()
    var windows: [UIWindow] = []
    
    override func loadView() {
        view = PassthroughView()
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        let size: CGSize = UIScreen.main.bounds.size
        let geoX: Double = size.width * 0.85
        let geoY: Double = size.height * 0.5
        
        view.frame = CGRect(origin: .zero, size: size)
        view.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        
        let novellaVC: UIHostingController = .init(rootView: NovellaView())
        let tapGest: UITapGestureRecognizer = .init(target: self, action: #selector(handleTap))
        let panGest: UIPanGestureRecognizer = .init(target: self, action: #selector(handlePan))
        
        host = UIView(frame: CGRect(x: geoX, y: geoY, width: 33, height: 33))
        
        novellaVC.view.frame = CGRect(origin: .zero, size: CGSize(width: 33, height: 33))
        novellaVC.view.backgroundColor = .clear
        host.backgroundColor = .clear
        
        host.addGestureRecognizer(tapGest)
        host.addGestureRecognizer(panGest)
        
        addChild(novellaVC)
        host.addSubview(novellaVC.view)
        novellaVC.didMove(toParent: self)
        view.addSubview(host)
    }
    
    @objc func handleTap() {
        model.isShowing.toggle()
    }
    
    @objc func handlePan(gesture: UIPanGestureRecognizer) {
        host.center = gesture.location(in: view)
    }
    
    /// Attach the overlay to the current key window, re-adding the floating button if it was hidden
    @discardableResult
    func attach() -> Bool {
        guard let root: UIViewController = Self.keyRootViewController() else {
            return false
        }
        
        loadViewIfNeeded()
        
        if parent !== root {
            if parent != nil { remove() }
            root.addChild(self)
            root.view.addSubview(view)
            didMove(toParent: root)
        }
        
        view.frame = root.view.bounds
        
        if host.superview == nil { view.addSubview(host) }
        root.view.bringSubviewToFront(view)
        
        return true
    }
    
    /// Called by the 3-finger gesture
    func toggleFromGesture() {
        guard !Preferences.isHidden, attach() else {
            return
        }
        
        model.isShowing.toggle()
    }
    
    /// Called on launch; the key window may not exist yet, so retry for a while
    static func autoShow(attempt: Int = 0) {
        DispatchQueue.main.asyncAfter(deadline: .now() + (attempt == 0 ? 1.5 : 1.0)) {
            if shared.attach() {
                novellaLog("Overlay attached")
            } else if attempt < 30 {
                autoShow(attempt: attempt + 1)
            }
        }
    }
    
    static func keyRootViewController() -> UIViewController? {
        let scenes: [UIWindowScene] = UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }
        let windows: [UIWindow] = scenes.flatMap { $0.windows } + UIApplication.shared.windows
        
        return windows.first(where: { $0.isKeyWindow })?.rootViewController
    }
}
