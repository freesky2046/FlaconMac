import Cocoa
import SnapKit

/// Listing 模块的主容器，采用 SplitView (左右分栏) 布局
/// 左侧：ListingViewController (列表/菜单)
/// 右侧：DetailViewController (内容详情)
class ListingSplitViewController: NSSplitViewController {
    

    
    private let listVC = ListingViewController()
    private let detailContainerVC = NSViewController() // 右侧详情的容器
    private var stackVC: SimpleStackViewController?
    
    
    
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
        // 根据 item 类型决定跳转到不同控制器
        let detailVC: NSViewController
        
        if item.title.contains("标题优化") {
            // 标题优化 -> 专门的学习路线页面
            detailVC = TitleLearningViewController()
        } else if item.title.contains("主图要求") {
            if self.stackVC == nil {
                // 主图要求 -> 专门的学习路线页面
                // 采用自包含导航的列表页
                let listVC = MainImageListViewController()
                // 使用 SimpleStackViewController 包装，提供无限层级导航能力
                let stackVC = SimpleStackViewController(rootViewController: listVC)
                self.stackVC = stackVC
            }
         
            detailVC = stackVC!
        } else {
            // 其他 -> 通用详情页
            detailVC = TitleDetailViewController(item: item)
        }
        
        // 添加到容器
        detailContainerVC.addChild(detailVC)
        detailContainerVC.view.addSubview(detailVC.view)
        
        detailVC.view.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }
    }
    
    private func showEmptyState() {
        detailContainerVC.children.forEach { $0.removeFromParent() }
        detailContainerVC.view.subviews.forEach { $0.removeFromSuperview() }
        
        let emptyVC = createEmptyStateViewController()
        detailContainerVC.addChild(emptyVC)
        detailContainerVC.view.addSubview(emptyVC.view)
        
        emptyVC.view.snp.makeConstraints { make in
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
