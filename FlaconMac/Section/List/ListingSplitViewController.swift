import Cocoa
import SnapKit

/// Listing 模块的主容器，采用 SplitView (左右分栏) 布局
/// 左侧：ListingViewController (列表/菜单)
/// 右侧：DetailViewController (内容详情)
class ListingSplitViewController: NSSplitViewController {
    
    private let listVC = ListingViewController()
    private let detailContainerVC = NSViewController() // 右侧详情的容器
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupSplitView()
        setupCallbacks()
    }
    
    private func setupSplitView() {
        // 配置 SplitView 样式
        self.splitView.dividerStyle = .thin
        self.splitView.isVertical = true
        
        // 1. 左侧列表项
        let sidebarItem = NSSplitViewItem(sidebarWithViewController: listVC)
        sidebarItem.minimumThickness = 280
        sidebarItem.maximumThickness = 400
        sidebarItem.preferredThicknessFraction = 0.3 // 默认占 30% 宽度
        sidebarItem.canCollapse = true // 允许折叠
        
        // 2. 右侧详情项
        // 初始显示一个空状态或引导页
        let emptyVC = createEmptyStateViewController()
        detailContainerVC.view = emptyVC.view
        detailContainerVC.addChild(emptyVC)
        
        let detailItem = NSSplitViewItem(viewController: detailContainerVC)
        detailItem.minimumThickness = 500
        
        addSplitViewItem(sidebarItem)
        addSplitViewItem(detailItem)
    }
    
    private func setupCallbacks() {
        // 监听列表点击事件
        listVC.onItemSelected = { [weak self] item in
            self?.showDetail(for: item)
        }
    }
    
    private func showDetail(for item: ListingItem) {
        // 移除旧的子控制器
        detailContainerVC.children.forEach { $0.removeFromParent() }
        detailContainerVC.view.subviews.forEach { $0.removeFromSuperview() }
        
        // 创建新的详情控制器
        // 注意：这里需要根据 item 类型决定跳转到普通详情还是特殊页面
        // 暂时统一跳转到 ListingDetailViewController，内部包含跳转逻辑
        let detailVC = ListingDetailViewController(item: item)
        
        // 添加到容器
        detailContainerVC.addChild(detailVC)
        detailContainerVC.view.addSubview(detailVC.view)
        
        detailVC.view.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }
    }
    
    private func createEmptyStateViewController() -> NSViewController {
        let vc = NSViewController()
        vc.view = NSView()
        vc.view.wantsLayer = true
        vc.view.layer?.backgroundColor = NSColor.windowBackgroundColor.cgColor
        
        let label = NSTextField(labelWithString: "请选择左侧的一个项目查看详情")
        label.font = .systemFont(ofSize: 16, weight: .medium)
        label.textColor = .tertiaryLabelColor
        vc.view.addSubview(label)
        
        label.snp.makeConstraints { make in
            make.center.equalToSuperview()
        }
        
        return vc
    }
}
