import Foundation

/// Fixed-size, thread-safe ring buffer log (newest entries kept)
final class NovellaLog {
    static let shared: NovellaLog = .init()
    
    private let capacity: Int = 512
    private let lock: NSLock = .init()
    private var buffer: [String] = []
    
    func write(_ message: String) {
        lock.lock()
        buffer.append(message)
        if buffer.count > capacity { buffer.removeFirst(buffer.count - capacity) }
        lock.unlock()
    }
    
    func dump() -> String {
        lock.lock()
        defer { lock.unlock() }
        return buffer.joined(separator: "\n")
    }
}

func novellaLog(_ message: String) {
    NovellaLog.shared.write(message)
}
