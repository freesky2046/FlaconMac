import Cocoa
import SnapKit

class MainImageListViewController: NSViewController {
    
    // 列表容器
    private let listContainerView = NSView()
    
    private let requirements = [
        ("纯白背景", "主图必须使用纯白背景（RGB值：255, 255, 255）。", "square.fill"),
        ("产品占比", "产品必须占据图片面积的 85% 以上。", "percent"),
        ("像素要求", "图片最长边至少 1000 像素，以便支持缩放功能。", "arrow.up.left.and.arrow.down.right"),
        ("无干扰元素", "不得包含文字、水印、Logo、边框或赠品。", "slash.circle"),
        ("真实展示", "必须展示实际产品，不得使用渲染图或插画。", "camera")
    ]
    
    override func loadView() {
        self.view = NSView()
        self.view.wantsLayer = true
        self.view.layer?.backgroundColor = NSColor.windowBackgroundColor.cgColor
        setupUI()
    }
    
    private func setupUI() {
        // 1. 设置列表容器
        listContainerView.wantsLayer = true
        self.view.addSubview(listContainerView)
        listContainerView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }
        
        setupListView(in: listContainerView)
    }
    
    private func setupListView(in container: NSView) {
        // 标题
        let titleLabel = NSTextField(labelWithString: "主图要求列表")
        titleLabel.font = .systemFont(ofSize: 24, weight: .bold)
        titleLabel.textColor = .labelColor
        container.addSubview(titleLabel)
        
        titleLabel.snp.makeConstraints { make in
            make.top.equalToSuperview().offset(30)
            make.leading.equalToSuperview().offset(30)
        }
        
        let scrollView = NSScrollView()
        scrollView.hasVerticalScroller = true
        scrollView.drawsBackground = false
        container.addSubview(scrollView)
        
        scrollView.snp.makeConstraints { make in
            make.top.equalTo(titleLabel.snp.bottom).offset(20)
            make.leading.trailing.bottom.equalToSuperview()
        }
        
        let contentView = FlippedView()
        scrollView.documentView = contentView
        
        contentView.snp.makeConstraints { make in
            make.top.leading.trailing.equalToSuperview()
            make.width.equalTo(scrollView.contentView)
        }
        
        addListItems(to: contentView)
    }
    
    private func addListItems(to view: NSView) {
        var lastView: NSView?
        
        for (index, req) in requirements.enumerated() {
            let itemButton = NSButton(frame: .zero)
            itemButton.title = ""
            itemButton.bezelStyle = .regularSquare
            itemButton.isBordered = false
            itemButton.wantsLayer = true
            itemButton.layer?.backgroundColor = NSColor.controlBackgroundColor.cgColor
            itemButton.layer?.cornerRadius = 8
            itemButton.layer?.borderWidth = 1
            itemButton.layer?.borderColor = NSColor.separatorColor.cgColor
            itemButton.target = self
            itemButton.action = #selector(itemClicked(_:))
            itemButton.tag = index
            view.addSubview(itemButton)
            
            itemButton.snp.makeConstraints { make in
                if let last = lastView {
                    make.top.equalTo(last.snp.bottom).offset(12)
                } else {
                    make.top.equalToSuperview().offset(20)
                }
                make.leading.equalToSuperview().offset(20)
                make.trailing.equalToSuperview().offset(-20)
                make.height.equalTo(60)
            }
            
            // 图标
            let iconView = NSImageView()
            iconView.image = NSImage(systemSymbolName: req.2, accessibilityDescription: nil)
            iconView.contentTintColor = .systemBlue
            iconView.unregisterDraggedTypes()
            itemButton.addSubview(iconView)
            
            iconView.snp.makeConstraints { make in
                make.leading.equalToSuperview().offset(16)
                make.centerY.equalToSuperview()
                make.width.height.equalTo(24)
            }
            
            // 标题
            let titleLabel = NSTextField(labelWithString: "\(index + 1). \(req.0)")
            titleLabel.font = .systemFont(ofSize: 15, weight: .medium)
            titleLabel.textColor = .labelColor
            titleLabel.isEditable = false
            titleLabel.isSelectable = false
            itemButton.addSubview(titleLabel)
            
            titleLabel.snp.makeConstraints { make in
                make.leading.equalTo(iconView.snp.trailing).offset(12)
                make.centerY.equalToSuperview()
            }
            
            // 箭头
            let arrowView = NSImageView()
            arrowView.image = NSImage(systemSymbolName: "chevron.right", accessibilityDescription: nil)
            arrowView.contentTintColor = .tertiaryLabelColor
            itemButton.addSubview(arrowView)
            
            arrowView.snp.makeConstraints { make in
                make.trailing.equalToSuperview().offset(-16)
                make.centerY.equalToSuperview()
                make.width.height.equalTo(14)
            }
            
            lastView = itemButton
        }
        
        if let last = lastView {
            last.snp.makeConstraints { make in
                make.bottom.equalToSuperview().offset(-20)
            }
        }
    }
    
    @objc private func itemClicked(_ sender: NSButton) {
        let index = sender.tag
        if index >= 0 && index < requirements.count {
            showDetail(for: requirements[index].0)
        }
    }
    
    private func showDetail(for requirement: String) {
        // 创建详情页
        let detailVC = MainImageLearningViewController()
        detailVC.requirementTitle = requirement // 传递标题
        
        // 使用 SimpleStackViewController 推入
        // 注意：onBack 不需要手动设置了，如果 MainImageLearningViewController 
        // 能够自己调用 self.simpleStack?.pop() 的话。
        // 但为了保持 MainImageLearningViewController 的独立性，我们还是设置回调。
        detailVC.onBack = { [weak self] in
            self?.simpleStack?.pop()
        }
        
        // 关键改动：使用 stack 推入
        self.simpleStack?.push(detailVC)
    }
}

private class FlippedView: NSView {
    override var isFlipped: Bool { return true }
}
