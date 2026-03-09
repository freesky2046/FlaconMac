import Cocoa
import SnapKit

/// 一个简单的 macOS 导航控制器，模拟 iOS UINavigationController 的 push/pop 行为
class NavigationController: NSViewController {
    
    private var viewControllers: [NSViewController] = []
    private let containerView = NSView()
    
    // 初始化时传入根视图控制器
    init(rootViewController: NSViewController) {
        super.init(nibName: nil, bundle: nil)
        self.pushViewController(rootViewController, animated: false)
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    override func loadView() {
        self.view = NSView()
        self.view.wantsLayer = true
        
        // 设置容器视图
        self.view.addSubview(containerView)
        containerView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }
        
        // 如果已经有控制器但视图未加载，现在加载它
        if let currentVC = viewControllers.last {
            displayViewController(currentVC)
        }
    }
    
    func pushViewController(_ viewController: NSViewController, animated: Bool = true) {
        // 如果已有显示的控制器，先保留它
        let previousVC = viewControllers.last
        
        // 添加到栈中
        viewControllers.append(viewController)
        
        // 如果视图已加载，则进行显示和动画
        if isViewLoaded {
            // 添加子控制器关系
            self.addChild(viewController)
            
            // 添加新视图
            containerView.addSubview(viewController.view)
            
            if animated {
                // 初始位置：在右侧屏幕外
                viewController.view.snp.makeConstraints { make in
                    make.top.bottom.width.equalToSuperview()
                    make.leading.equalToSuperview().offset(self.view.bounds.width)
                }
                self.view.layoutSubtreeIfNeeded()
                
                // 更新约束到目标位置
                viewController.view.snp.updateConstraints { make in
                    make.leading.equalToSuperview().offset(0)
                }
                
                if let oldVC = previousVC {
                    // 旧视图移动到左侧 (视差效果)
                    // 使用 remakeConstraints 确保从 edges 约束转换为明确的宽度约束，防止拉伸
                    oldVC.view.snp.remakeConstraints { make in
                        make.top.bottom.width.equalToSuperview()
                        make.leading.equalToSuperview().offset(-self.view.bounds.width / 3)
                    }
                }
                
                // 执行动画
                NSAnimationContext.runAnimationGroup { context in
                    context.duration = 0.3
                    context.timingFunction = CAMediaTimingFunction(name: .easeInEaseOut)
                    context.allowsImplicitAnimation = true
                    
                    self.view.layoutSubtreeIfNeeded()
                } completionHandler: {
                    previousVC?.view.removeFromSuperview() // 移除旧视图以节省资源，但保持控制器实例
                }
            } else {
                // 无动画，直接显示
                viewController.view.snp.makeConstraints { make in
                    make.edges.equalToSuperview()
                }
                previousVC?.view.removeFromSuperview()
            }
        }
    }
    
    func popViewController(animated: Bool = true) {
        guard viewControllers.count > 1 else { return }
        
        let currentVC = viewControllers.popLast()!
        let previousVC = viewControllers.last!
        
        if isViewLoaded {
            // 准备前一个视图
            containerView.addSubview(previousVC.view, positioned: .below, relativeTo: currentVC.view)
            
            // 恢复前一个视图的约束 (如果在 push 时被修改过)
            previousVC.view.snp.remakeConstraints { make in
                make.top.bottom.width.equalToSuperview()
                make.leading.equalToSuperview().offset(-self.view.bounds.width / 3)
            }
            self.view.layoutSubtreeIfNeeded()
            
            // 更新约束到目标位置
            currentVC.view.snp.updateConstraints { make in
                make.leading.equalToSuperview().offset(self.view.bounds.width)
            }
            
            previousVC.view.snp.updateConstraints { make in
                make.leading.equalToSuperview().offset(0)
            }
            
            if animated {
                NSAnimationContext.runAnimationGroup { context in
                    context.duration = 0.3
                    context.timingFunction = CAMediaTimingFunction(name: .easeInEaseOut)
                    context.allowsImplicitAnimation = true
                    
                    self.view.layoutSubtreeIfNeeded()
                } completionHandler: {
                    currentVC.view.removeFromSuperview()
                    currentVC.removeFromParent()
                    // 确保最终约束正确
                    previousVC.view.snp.remakeConstraints { make in
                        make.edges.equalToSuperview()
                    }
                }
            } else {
                currentVC.view.removeFromSuperview()
                currentVC.removeFromParent()
                previousVC.view.snp.remakeConstraints { make in
                    make.edges.equalToSuperview()
                }
            }
        } else {
            // 视图未加载时的纯数据操作
            currentVC.removeFromParent()
        }
    }
    
    private func displayViewController(_ viewController: NSViewController) {
        self.addChild(viewController)
        containerView.addSubview(viewController.view)
        viewController.view.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }
    }
}

// 方便查找 NavigationController 的扩展
extension NSViewController {
    var navigationController: NavigationController? {
        var parent = self.parent
        while parent != nil {
            if let nav = parent as? NavigationController {
                return nav
            }
            parent = parent?.parent
        }
        return nil
    }
}
