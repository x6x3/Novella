import SwiftUI

@available(iOS 15, *)
struct PreferencesView: View {
    @AppStorage("novella_isEnabled") private var isEnabled: Bool = true
    @AppStorage("novella_isGesture") private var isGesture: Bool = true
    @AppStorage("novella_isHidden") private var isHidden: Bool = false
    @AppStorage("novella_isReceipt") private var isReceipt: Bool = false
    @AppStorage("novella_isObserver") private var isObserver: Bool = false
    @AppStorage("novella_isSideloaded") private var isSideloaded: Bool = false
    @AppStorage("novella_isStealth") private var isStealth: Bool = false
    @AppStorage("novella_isPriceZero") private var isPriceZero: Bool = false
    @AppStorage("novella_isExtras") private var isExtras: Bool = true
    
    @Binding var isShowing: Bool
    @State private var isShowingOptions: Bool = false
    
    private let accent: Color = Color(red: 0.80, green: 0.63, blue: 0.87)
    
    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .center) {
                Button {
                    isShowing.toggle()
                } label: {
                    Image(systemName: "xmark.square.fill")
                        .frame(maxWidth: .infinity, alignment: .trailing)
                        .padding()
                }
                
                accent
                    .mask { NovellaShapeView() }
                    .frame(width: 50, height: 50)
                    .padding(.top)
                
                Text("Novella")
                    .font(.system(size: 32, weight: .semibold))
                    .padding(.top, 8)
                
                Text("by x6x3")
                    .font(.system(size: 20, weight: .light))
                    .foregroundColor(.secondary)
                    .padding(.bottom)
                    .alert("Select an action", isPresented: $isShowingOptions) {
                        Button("Apply Changes (Close App)") {
                            abort()
                        }
                        
                        Button("Hide Novella") {
                            isShowing.toggle()
                            NovellaController.shared.host.removeFromSuperview()
                        }
                        
                        Button("Copy Log") {
                            UIPasteboard.general.string = NovellaLog.shared.dump()
                        }
                        
                        Button("View Source Code / FAQ") {
                            if let url: URL = .init(string: "https://github.com/x6x3/Novella") {
                                UIApplication.shared.open(url, options: [:], completionHandler: nil)
                            }
                        }
                        
                        Button("Cancel", role: .cancel) {}
                    }
                
                VStack {
                    Toggle("Enabled", isOn: $isEnabled)
                    Toggle("3-Finger Gesture", isOn: $isGesture)
                    Toggle("Hide Permanently", isOn: $isHidden)
                    Toggle("Receipts", isOn: $isReceipt)
                    Toggle("Observer", isOn: $isObserver)
                    Toggle("Sideloaded", isOn: $isSideloaded)
                    Toggle("Stealth", isOn: $isStealth)
                    Toggle("0,01 Price", isOn: $isPriceZero)
                    Toggle("Extra SDKs", isOn: $isExtras)
                }
                .padding()
                .padding(.horizontal, 10)
                
                Button("Apply") {
                    isShowingOptions.toggle()
                }
                    .foregroundColor(.white)
                    .padding()
                    .padding([.leading, .trailing])
                    .background(
                        RoundedRectangle(cornerRadius: 13, style: .continuous)
                            .fill(accent)
                    )
                    .padding(.top)
                
                VStack(spacing: 4) {
                    Text("by x6x3, forked from Paisseon")
                    Text("Big Love to Paisseon <3")
                }
                .font(.footnote)
                .foregroundColor(.secondary)
                .padding(.top, 30)
                .padding(.bottom, 20)
            }
            .tint(accent)
        }
    }
}
