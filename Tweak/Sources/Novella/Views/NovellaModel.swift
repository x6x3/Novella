import Combine

@available(iOS 15, *)
final class NovellaModel: ObservableObject {
    @Published var isShowing: Bool = false
    static let shared: NovellaModel = .init()
    private init() {}
}
