import Foundation
import ObjectiveC

/// Hooks for third-party purchase SDKs (OpenIAP, Unity IAP, RevenueCat, Qonversion, Adapty, Superwall, Glassfy, Purchasely, AppsFlyer).
/// Each hook is a no-op if the SDK is not present in the host app.
enum SDKHooks {
    typealias Done1 = @convention(block) (Any?, Any?, Any?) -> Void
    
    static func install() {
        openIAP()
        unity()
        appsFlyer()
        revenueCat()
        qonversion()
        adapty()
        superwall()
        glassfy()
        purchasely()
    }
    
    // MARK: Helpers
    
    private static func uuid() -> String { UUID().uuidString }
    private static func nowMs() -> NSNumber { NSNumber(value: Int64(Date().timeIntervalSince1970 * 1000)) }
    
    /// Replace an instance (or, failing that, class) method with a block. Returns false if nothing matched.
    @discardableResult
    private static func patch(_ className: String, _ selector: String, classMethod: Bool = false, _ block: Any) -> Bool {
        guard let cls: AnyClass = NSClassFromString(className) else { return false }
        let sel: Selector = sel_registerName(selector)
        let method: Method? = classMethod ? class_getClassMethod(cls, sel) : class_getInstanceMethod(cls, sel)
        
        guard let method else { return false }
        
        method_setImplementation(method, imp_implementationWithBlock(block))
        return true
    }
    
    private static func exists(_ names: String...) -> String? {
        names.first { NSClassFromString($0) != nil }
    }
    
    // MARK: OpenIAP
    
    private static func openIAP() {
        guard NSClassFromString("OpenIapModule") != nil else { return }
        
        func purchase(_ sku: String?) -> [String: Any] {
            ["transactionId": uuid(), "productId": sku ?? "", "purchaseToken": uuid(), "transactionDate": nowMs()]
        }
        
        let cn: String = "OpenIapModule"
        
        patch(cn, "requestPurchaseWithSku:quantity:type:completion:", { _, sku, _, _, cb  in
            novellaLog("openiap: buy \(sku ?? "?")")
            cb?(purchase(sku), nil, nil)
        } as @convention(block) (AnyObject, String?, Any?, Any?, ((Any?, Any?, Any?) -> Void)?) -> Void)
        
        patch(cn, "requestSubscriptionWithSku:offer:completion:", { _, sku, _, cb  in
            cb?(purchase(sku), nil, nil)
        } as @convention(block) (AnyObject, String?, Any?, ((Any?, Any?, Any?) -> Void)?) -> Void)
        
        for sel in ["hasActiveSubscriptionsWithCompletion:"] {
            patch(cn, sel, { _, cb  in
                cb?(true, nil, nil)
            } as @convention(block) (AnyObject, ((Any?, Any?, Any?) -> Void)?) -> Void)
        }
        
        for sel in ["getAvailablePurchasesWithCompletion:", "restorePurchasesWithCompletion:"] {
            patch(cn, sel, { _, cb  in
                cb?([Any](), nil, nil)
            } as @convention(block) (AnyObject, ((Any?, Any?, Any?) -> Void)?) -> Void)
        }
        
        for sel in ["verifyPurchaseWithSku:completion:", "isTransactionVerifiedIOSWithSku:completion:"] {
            patch(cn, sel, { _, _, cb  in
                cb?(true, nil, nil)
            } as @convention(block) (AnyObject, String?, ((Any?, Any?, Any?) -> Void)?) -> Void)
        }
        
        for sel in ["currentEntitlementIOSWithSku:completion:", "latestTransactionIOSWithSku:completion:"] {
            patch(cn, sel, { _, sku, cb  in
                cb?(purchase(sku), nil, nil)
            } as @convention(block) (AnyObject, String?, ((Any?, Any?, Any?) -> Void)?) -> Void)
        }
        
        novellaLog("openiap: ok")
    }
    
    // MARK: Unity IAP
    
    private static func unity() {
        var hooked: Bool = false
        
        hooked = patch("SKProductBridge", "price", { _ in
            NSDecimalNumber.zero
        } as @convention(block) (AnyObject) -> NSDecimalNumber) || hooked
        
        for cn in ["UnityPurchasing", "StoreKitStore", "AppleStoreImpl"] {
            guard let cls: AnyClass = NSClassFromString(cn) else { continue }
            let sel: Selector = sel_registerName("finishTransaction:")
            guard let method: Method = class_getInstanceMethod(cls, sel) else { continue }
            
            let orig: IMP = method_getImplementation(method)
            typealias F = @convention(c) (AnyObject, Selector, AnyObject?) -> Void
            let origFn: F = unsafeBitCast(orig, to: F.self)
            
            method_setImplementation(method, imp_implementationWithBlock({ obj, tx  in
                novellaLog("unity: finish \(cn)")
                origFn(obj, sel, tx)
            } as @convention(block) (AnyObject, AnyObject?) -> Void))
            hooked = true
        }
        
        if hooked { novellaLog("unity: ok") }
    }
    
    // MARK: AppsFlyer
    
    private static func appsFlyer() {
        var hooked: Bool = false
        
        hooked = patch("AFSDKPaymentObserver", "paymentQueue:updatedTransactions:", { _, _, _  in
        } as @convention(block) (AnyObject, AnyObject?, AnyObject?) -> Void) || hooked
        
        hooked = patch("AFSDKStoreKit", "validateAndSendInAppPurchase:", { _, _  in
        } as @convention(block) (AnyObject, AnyObject?) -> Void) || hooked
        
        hooked = patch("AFSDKStoreKit", "start", { _  in
        } as @convention(block) (AnyObject) -> Void) || hooked
        
        if hooked { novellaLog("appsflyer: ok") }
    }
    
    // MARK: RevenueCat
    
    private static func revenueCat() {
        guard let cn: String = exists("RCPurchases", "Purchases") else { return }
        
        let info: [String: Any] = [
            "allPurchasedProductIdentifiers": Set<String>(),
            "activeSubscriptions": Set<String>(),
            "entitlements": ["all": [String: Any]()]
        ]
        
        for sel in ["restorePurchasesWithCompletion:", "restoreTransactionsWithCompletion:", "syncPurchasesWithCompletion:", "getCustomerInfoWithCompletion:", "customerInfoWithCompletion:"] {
            patch(cn, sel, { _, cb  in
                cb?(info, nil)
            } as @convention(block) (AnyObject, ((Any?, Any?) -> Void)?) -> Void)
        }
        
        novellaLog("revenuecat: ok")
    }
    
    // MARK: Qonversion
    
    private static func qonversion() {
        guard let cn: String = exists("Qonversion", "QNPurchasesService") else { return }
        
        for sel in ["purchaseProduct:completion:", "purchase:completion:"] {
            patch(cn, sel, { _, _, cb  in
                novellaLog("qonversion: buy")
                cb?([String: Any](), nil, nil)
            } as @convention(block) (AnyObject, Any?, ((Any?, Any?, Any?) -> Void)?) -> Void)
        }
        
        for sel in ["checkEntitlements:", "checkPermissions:", "restore:"] {
            patch(cn, sel, { _, cb  in
                cb?([String: Any](), nil)
            } as @convention(block) (AnyObject, ((Any?, Any?) -> Void)?) -> Void)
        }
        
        novellaLog("qonversion: ok")
    }
    
    // MARK: Adapty
    
    private static func adapty() {
        guard NSClassFromString("Adapty") != nil else { return }
        
        let profile: [String: Any] = ["accessLevels": [String: Any](), "subscriptions": [String: Any](), "nonSubscriptions": [String: Any]()]
        
        for sel in ["restorePurchasesWithCompletion:", "getProfileWithCompletion:", "getProfile:"] {
            patch("Adapty", sel, classMethod: true, { _, cb  in
                cb?(profile, nil)
            } as @convention(block) (AnyObject, ((Any?, Any?) -> Void)?) -> Void)
        }
        
        novellaLog("adapty: ok")
    }
    
    // MARK: Superwall
    
    private static func superwall() {
        guard NSClassFromString("Superwall") != nil else { return }
        
        patch("Superwall", "handleDeepLink:", { _, _ in
            true
        } as @convention(block) (AnyObject, Any?) -> Bool)
        
        novellaLog("superwall: ok")
    }
    
    // MARK: Glassfy
    
    private static func glassfy() {
        guard NSClassFromString("Glassfy") != nil else { return }
        
        let permissions: [String: Any] = ["all": ["isValid": true]]
        
        patch("Glassfy", "purchaseSku:completion:", classMethod: true, { _, _, cb  in
            novellaLog("glassfy: buy")
            cb?(["permissions": permissions], nil)
        } as @convention(block) (AnyObject, Any?, ((Any?, Any?) -> Void)?) -> Void)
        
        patch("Glassfy", "restorePurchasesWithCompletion:", classMethod: true, { _, cb  in
            cb?(["permissions": permissions], nil)
        } as @convention(block) (AnyObject, ((Any?, Any?) -> Void)?) -> Void)
        
        patch("Glassfy", "permissionsWithCompletion:", classMethod: true, { _, cb  in
            cb?(permissions, nil)
        } as @convention(block) (AnyObject, ((Any?, Any?) -> Void)?) -> Void)
        
        novellaLog("glassfy: ok")
    }
    
    // MARK: Purchasely
    
    private static func purchasely() {
        guard NSClassFromString("Purchasely") != nil else { return }
        
        patch("Purchasely", "purchaseWithPlanVendorId:success:failure:", classMethod: true, { _, id, ok, _  in
            novellaLog("purchasely: buy \(id ?? "?")")
            ok?()
        } as @convention(block) (AnyObject, String?, (() -> Void)?, Any?) -> Void)
        
        patch("Purchasely", "restoreAllProductsWithSuccess:failure:", classMethod: true, { _, ok, _  in
            ok?()
        } as @convention(block) (AnyObject, (() -> Void)?, Any?) -> Void)
        
        novellaLog("purchasely: ok")
    }
}
