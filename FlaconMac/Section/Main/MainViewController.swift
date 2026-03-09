import Cocoa


class MainViewController: NSTabViewController {
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        // 设置 Tab 样式为 segmented
        self.tabStyle = .toolbar
        
        // 创建四个 Tab 页面
        let homeVC = HomeViewController()
        let listingSplitVC = ListingSplitViewController() // 使用新的 SplitViewController
        // let listingVC = ListingViewController() // 旧的
        // let listingNav = NavigationController(rootViewController: listingVC) // 旧的
        let designVC = DesignViewController()
        let otherVC = OtherViewController()
        let otherNav = NavigationController(rootViewController: otherVC) // 使用导航控制器包装 OtherViewController
        
        // 创建 Tab 按钮项
        let homeItem = NSTabViewItem(viewController: homeVC)
        homeItem.label = "看板"
        homeItem.image = NSImage(systemSymbolName: "house", accessibilityDescription: "看板")
        
        let listingItem = NSTabViewItem(viewController: listingSplitVC)
        listingItem.label = "Listing"
        listingItem.image = NSImage(systemSymbolName: "list.bullet", accessibilityDescription: "Listing")
        
        let designItem = NSTabViewItem(viewController: designVC)
        designItem.label = "设计"
        designItem.image = NSImage(systemSymbolName: "paintbrush", accessibilityDescription: "设计")
        
        let otherItem = NSTabViewItem(viewController: otherNav)
        otherItem.label = "其他"
        otherItem.image = NSImage(systemSymbolName: "ellipsis.circle", accessibilityDescription: "其他")
        
        // 添加到 Tab 控制器
        self.addTabViewItem(homeItem)
        self.addTabViewItem(listingItem)
        self.addTabViewItem(designItem)
        self.addTabViewItem(otherItem)
    }
}
