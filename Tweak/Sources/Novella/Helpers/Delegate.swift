import StoreKit

final class NovellaDelegate: NSObject, SKProductsRequestDelegate {
    static let shared: NovellaDelegate = .init()
    
    var products: [SKProduct] {
        lock.lock()
        defer { lock.unlock() }
        return _products
    }
    
    func add(_ delegate: SKProductsRequestDelegate) {
        lock.lock()
        if !delegates.contains(where: { $0 === delegate }) { delegates.append(delegate) }
        lock.unlock()
    }
    
    func productsRequest(
        _ request: SKProductsRequest,
        didReceive response: SKProductsResponse
    ) {
        lock.lock()
        let snapshot: [SKProductsRequestDelegate] = delegates
        lock.unlock()
        
        // If the app is not sideloaded, pass orig values
        
        guard response.products.isEmpty else {
            _ = snapshot.map { $0.productsRequest(request, didReceive: response) }
            return
        }
        
        // We only need to set the products list once
        
        lock.lock()
        if _products.isEmpty {
            let _request: AnyObject? = request.value(forKey: "_productsRequestInternal") as? AnyObject
            let _identifiers: Set<String>? = _request?.value(forKey: "_productIdentifiers") as? Set<String>
            let identifiers: [String] = .init(_identifiers ?? [])
            
            _products = identifiers.map {
                let product: SKProduct = .init()
                
                product.setValuesForKeys([
                    "price": 0.01 as NSDecimalNumber,
                    "priceLocale": Locale(identifier: "da_DK"),
                    "productIdentifier": $0,
                    "localizedDescription": $0,
                    "localizedTitle": $0
                ])
                
                return product
            }
        }
        let fakeProducts: [SKProduct] = _products
        lock.unlock()
        
        // Send a fake response so the app recognises products without App Store connection
        
        let fakeResponse: SKProductsResponse = .init()
        fakeResponse.setValue(fakeProducts, forKey: "products")
        
        _ = snapshot.map { $0.productsRequest(request, didReceive: fakeResponse) }
    }
    
    private let lock: NSLock = .init()
    private var delegates: [SKProductsRequestDelegate] = []
    private var _products: [SKProduct] = []
}
