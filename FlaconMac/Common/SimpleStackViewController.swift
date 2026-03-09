import Cocoa
import SnapKit

/// 一个轻量级的栈导航控制器 (Headless Navigation Stack)
/// 不带 Navigation Bar，完全由内容页控制
class SimpleStackViewController: NSViewController {
    
    private(set) var viewControllers: [NSViewController] = []
    
    // 容器视图
    private let containerView = NSView()
    
    init(rootViewController: NSViewController) {
        super.init(nibName: nil, bundle: nil)
        self.push(rootViewController, animated: false)
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    override func loadView() {
        self.view = NSView()
        self.view.wantsLayer = true
        self.view.layer?.backgroundColor = NSColor.windowBackgroundColor.cgColor
        
        self.view.addSubview(containerView)
        containerView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }
    }
    
    /// 推入新页面
    func push(_ viewController: NSViewController, animated: Bool = true) {
        // 1. 添加到子控制器
        addChild(viewController)
        viewControllers.append(viewController)
        
        // 2. 准备视图
        containerView.addSubview(viewController.view)
        viewController.view.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }
        
        // 3. 动画
        if animated {
            viewController.view.wantsLayer = true
            viewController.view.alphaValue = 0
            viewController.view.layer?.transform = CATransform3DMakeTranslation(50, 0, 0)
            
            NSAnimationContext.runAnimationGroup { context in
                context.duration = 0.25
                context.timingFunction = CAMediaTimingFunction(name: .easeOut)
                viewController.view.animator().alphaValue = 1
                viewController.view.animator().layer?.transform = CATransform3DIdentity
            }
        }
    }
    
    /// 弹出当前页面
    func pop(animated: Bool = true) {
        guard viewControllers.count > 1, let topVC = viewControllers.last else { return }
        
        if animated {
            NSAnimationContext.runAnimationGroup { context in
                context.duration = 0.2
                context.timingFunction = CAMediaTimingFunction(name: .easeIn)
                topVC.view.animator().alphaValue = 0
                topVC.view.animator().layer?.transform = CATransform3DMakeTranslation(50, 0, 0)
            } completionHandler: {
                self.removeTopViewController()
            }
        } else {
            removeTopViewController()
        }
    }
    
    private func removeTopViewController() {
        guard let topVC = viewControllers.popLast() else { return }
        topVC.view.removeFromSuperview()
        topVC.removeFromParent()
    }
}

// 方便子控制器查找 Stack
extension NSViewController {
    var simpleStack: SimpleStackViewController? {
        var parent: NSViewController? = self.parent
        while parent != nil {
            if let stack = parent as? SimpleStackViewController {
                return stack
            }
            parent = parent?.parent
        }
        return nil
    }
}
