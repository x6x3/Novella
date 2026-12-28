import Foundation

/// Intercepts receipt validation requests at the NSURLProtocol level (covers sessions the URLSession hook misses)
@objc(NovellaURLProtocol)
final class NovellaURLProtocol: URLProtocol {
    private static let handledKey: String = "novella_handled"
    
    override class func canInit(with request: URLRequest) -> Bool {
        if URLProtocol.property(forKey: handledKey, in: request) != nil { return false }
        
        let url: String = request.url?.absoluteString ?? ""
        return url.contains("verifyReceipt") || url.contains("sandbox.itunes.apple.com") || url.contains("buy.itunes.apple.com")
    }
    
    override class func canonicalRequest(for request: URLRequest) -> URLRequest { request }
    
    override func startLoading() {
        let productID: String = NovellaDelegate.shared.products.last?.productIdentifier ?? ""
        let data: Data? = ReceiptGenerator.response(for: productID)
        
        if let url: URL = request.url,
           let response: HTTPURLResponse = .init(url: url, statusCode: 200, httpVersion: "HTTP/1.1", headerFields: ["Content-Type": "application/json"])
        {
            client?.urlProtocol(self, didReceive: response, cacheStoragePolicy: .notAllowed)
        }
        
        if let data { client?.urlProtocol(self, didLoad: data) }
        client?.urlProtocolDidFinishLoading(self)
    }
    
    override func stopLoading() {}
}
