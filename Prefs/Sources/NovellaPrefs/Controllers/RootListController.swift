import Preferences

final class RootListController: PSListController {
    override var specifiers: NSMutableArray? {
        get {
            if let specifiers = value(forKey: "_specifiers") as? NSMutableArray {
                return specifiers
            }
            
            var specifiers: NSMutableArray = .init()
            
            SpecifierFactory.add([
                GroupCell(name: "Injection", footerText: "Pick the apps Novella loads into. Open one of them and use the Novella overlay (3-finger tap or the floating button) to change options."),
                AppsCell(name: "Enabled Apps", key: "apps", defaultValue: false),
                GroupCell(name: "Links", footerText: ""),
                ButtonCell(name: "Source Code", action: #selector(Self.openSource)),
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
    
    @objc private func respring() {
        PrefsHelper.write()
        PrefsHelper.respring(withView: view)
    }
    
    @objc private func openSource() {
        if let url: URL = .init(string: "https://github.com/x6x3/Novella") {
            UIApplication.shared.open(url)
        }
    }
    
    private let poem: String = "by x6x3, forked from Paisseon\nBig Love to Paisseon <3"
}
