import StoreKit

final class NovellaObserver: NSObject, SKPaymentTransactionObserver {
    static let shared: NovellaObserver = .init()
    
    func add(_ observer: SKPaymentTransactionObserver) {
        lock.lock()
        if !observers.contains(where: { $0 === observer }) { observers.append(observer) }
        lock.unlock()
    }
    
    func remove(_ observer: SKPaymentTransactionObserver) {
        lock.lock()
        observers.removeAll { $0 === observer }
        lock.unlock()
    }

    func paymentQueue(
        _ queue: SKPaymentQueue,
        updatedTransactions transactions: [SKPaymentTransaction]
    ) {
        var current: [SKPaymentTransaction] = []
        
        lock.lock()
        
        // Prevent multiple purchases from occupying the same memory (fix some crash)
        
        for transaction in transactions {
            guard !purchases.contains(where: { $0 === transaction }) else { continue }
            current.append(transaction)
            purchases.append(transaction)
        }
        
        let snapshot: [SKPaymentTransactionObserver] = observers
        lock.unlock()
        
        guard !current.isEmpty else { return }

        _ = snapshot.map { $0.paymentQueue(queue, updatedTransactions: current) }
    }

    private let lock: NSLock = .init()
    private var observers: [SKPaymentTransactionObserver] = []
    private var purchases: [SKPaymentTransaction] = []
}
