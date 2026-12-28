import Preferences

final class RootListController: PSListController {
    override var specifiers: NSMutableArray? {
        get {
            if let specifiers = value(forKey: "_specifiers") as? NSMutableArray {
                return specifiers
            }
            
            var specifiers: NSMutableArray = .init()
            
            SpecifierFactory.add([
                GroupCell(name: "General", footerText: ""),
                ToggleCell(name: "Enable", key: "isEnabled", defaultValue: true)
            ], to: &specifiers, in: self)
            
            if PrefsHelper.getValue(for: "isEnabled", fallback: true) as? Bool == true {
                SpecifierFactory.add([
                    ToggleCell(name: "Receipts", key: "isReceipt", defaultValue: false),
                    ToggleCell(name: "Observer", key: "isObserver", defaultValue: false),
                    ToggleCell(name: "Sideloaded", key: "isSideloaded", defaultValue: false),
                    ToggleCell(name: "Stealth", key: "isStealth", defaultValue: false),
                    ToggleCell(name: "0,01 Price", key: "isPriceZero", defaultValue: false),
                    ToggleCell(name: "Extra SDKs", key: "isExtras", defaultValue: true)
                ], to: &specifiers, in: self)
            }
            
            SpecifierFactory.add([
                GroupCell(name: "Injection Control", footerText: ""),
                ToggleCell(name: "Global Injection", key: "isGloballyInjected", defaultValue: false),
                AppsCell(name: "Enabled Apps", key: "apps", defaultValue: false),
                GroupCell(name: "Links", footerText: ""),
                ButtonCell(name: "Source Code", action: #selector(Self.openSource)),
                ButtonCell(name: "CyPwn's Discord", action: #selector(Self.openCyPwn)),
                GroupCell(name: "", footerText: poem)
            ], to: &specifiers, in: self)
            
            setValue(specifiers, forKey: "_specifiers")
            return specifiers
        }
        
        set { super.specifiers = newValue }
    }

    override func viewDidLoad() {
        super.viewDidLoad()
		
        navigationItem.rightBarButtonItem = UIBarButtonItem(
            title: "Apply",
            style: .done,
            target: self,
            action: #selector(respring)
        )
        
        table.tableHeaderView = HeaderView(style: .default, reuseIdentifier: "HeaderCell")
    }
    
    override func setPreferenceValue(_ value: Any, specifier: PSSpecifier) {
        super.setPreferenceValue(value, specifier: specifier)
        
        guard specifier.identifier == "isEnabled" else {
            return
        }
        
        if value as? Bool == true {
            var newSpecifiers: NSMutableArray = .init()
            
            SpecifierFactory.add([
                ToggleCell(name: "Receipts", key: "isReceipt", defaultValue: false),
                ToggleCell(name: "Observer", key: "isObserver", defaultValue: false),
                ToggleCell(name: "Sideloaded", key: "isSideloaded", defaultValue: false),
                ToggleCell(name: "Stealth", key: "isStealth", defaultValue: false),
                ToggleCell(name: "0,01 Price", key: "isPriceZero", defaultValue: false),
                    ToggleCell(name: "Extra SDKs", key: "isExtras", defaultValue: true)
            ], to: &newSpecifiers, in: self)
            
            self.insertContiguousSpecifiers(newSpecifiers as? [Any], afterSpecifierID: "isEnabled", animated: true)
        } else {
            let hiddenIDs: [Any] = self.specifiers(forIDs: ["isReceipt", "isObserver", "isSideloaded", "isStealth", "isPriceZero", "isExtras"])
            self.removeContiguousSpecifiers(hiddenIDs, animated: true)
        }
        
        table.tableHeaderView = HeaderView(style: .default, reuseIdentifier: nil)
    }
    
    @objc private func respring() {
        PrefsHelper.write()
        PrefsHelper.respring(withView: view)
    }
    
    @objc private func openSource() {
        if let url: URL = .init(string: "https://github.com/x6x3/Novella") {
            UIApplication.shared.open(url)
        }
    }
    
    @objc private func openCyPwn() {
        if let url: URL = .init(string: "https://discord.gg/cypwn") {
            UIApplication.shared.open(url)
        }
    }
    
    private let poem: String = "Optimized by x6x3, Big Love to Paisseon <3"
}
