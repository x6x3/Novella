import Jinx
import StoreKit

struct ObserverHook: Hook {
    typealias T = @convention(c) (AnyObject, Selector, SKPaymentTransactionObserver) -> Void

    let cls: AnyClass? = SKPaymentQueue.self
    let sel: Selector = sel_registerName("addTransactionObserver:")
    let replace: T = { obj, sel, observer in
        let tella: NovellaObserver = .shared
        tella.add(observer)
        orig(obj, sel, tella)
    }
}

struct RemoveObserverHook: Hook {
    typealias T = @convention(c) (AnyObject, Selector, SKPaymentTransactionObserver) -> Void

    let cls: AnyClass? = SKPaymentQueue.self
    let sel: Selector = sel_registerName("removeTransactionObserver:")
    let replace: T = { obj, sel, observer in
        NovellaObserver.shared.remove(observer)
        orig(obj, sel, observer)
    }
}
