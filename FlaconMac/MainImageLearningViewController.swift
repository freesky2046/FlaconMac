import Cocoa
import SnapKit

class MainImageLearningViewController: NSViewController {
    
    var onBack: (() -> Void)?
    var requirementTitle: String?
    
    override func loadView() {
        self.view = NSView()
        self.view.wantsLayer = true
        self.view.layer?.backgroundColor = NSColor.windowBackgroundColor.cgColor
        setupUI()
    }
    
    private func setupUI() {
        // 标题
        let titleLabel = NSTextField(labelWithString: requirementTitle ?? "主图要求学习路线")
        titleLabel.font = .systemFont(ofSize: 24, weight: .bold)
        titleLabel.textColor = .labelColor
        self.view.addSubview(titleLabel)
        
        titleLabel.snp.makeConstraints { make in
            make.top.equalToSuperview().offset(30)
            make.centerX.equalToSuperview()
        }
        
        // 返回按钮
        let backButton = NSButton()
        backButton.image = NSImage(systemSymbolName: "chevron.left", accessibilityDescription: "Back")
        backButton.bezelStyle = .regularSquare
        backButton.isBordered = false
        backButton.contentTintColor = .labelColor
        backButton.target = self
        backButton.action = #selector(backAction)
        self.view.addSubview(backButton)
        
        backButton.snp.makeConstraints { make in
            make.centerY.equalTo(titleLabel)
            make.leading.equalToSuperview().offset(20)
            make.width.height.equalTo(32)
        }
        
        // 分割线
        let separator = NSView()
        separator.wantsLayer = true
        separator.layer?.backgroundColor = NSColor.separatorColor.cgColor
        self.view.addSubview(separator)
        
        separator.snp.makeConstraints { make in
            make.top.equalTo(titleLabel.snp.bottom).offset(20)
            make.leading.trailing.equalToSuperview()
            make.height.equalTo(1)
        }
        
        // 滚动视图
        let scrollView = NSScrollView()
        scrollView.hasVerticalScroller = true
        scrollView.drawsBackground = false
        self.view.addSubview(scrollView)
        
        scrollView.snp.makeConstraints { make in
            make.top.equalTo(separator.snp.bottom)
            make.leading.trailing.bottom.equalToSuperview()
        }
        
        let contentView = FlippedView()
        scrollView.documentView = contentView
        
        contentView.snp.makeConstraints { make in
            make.top.leading.trailing.equalToSuperview()
            make.width.equalTo(scrollView.contentView)
        }
        
        addContent(to: contentView)
    }
    
    private func addContent(to view: NSView) {
        let requirements = [
            ("纯白背景", "主图必须使用纯白背景（RGB值：255, 255, 255）。", "square.fill"),
            ("产品占比", "产品必须占据图片面积的 85% 以上。", "percent"),
            ("像素要求", "图片最长边至少 1000 像素，以便支持缩放功能。", "arrow.up.left.and.arrow.down.right"),
            ("无干扰元素", "不得包含文字、水印、Logo、边框或赠品（除非也是产品一部分）。", "slash.circle"),
            ("真实展示", "必须展示实际产品，不得使用渲染图或插画。", "camera")
        ]
        
        var lastView: NSView?
        
        for (index, req) in requirements.enumerated() {
            let container = NSView()
            container.wantsLayer = true
            container.layer?.backgroundColor = NSColor.controlBackgroundColor.cgColor
            container.layer?.cornerRadius = 8
            container.layer?.borderWidth = 1
            container.layer?.borderColor = NSColor.separatorColor.cgColor
            view.addSubview(container)
            
            container.snp.makeConstraints { make in
                if let last = lastView {
                    make.top.equalTo(last.snp.bottom).offset(16)
                } else {
                    make.top.equalToSuperview().offset(20)
                }
                make.leading.equalToSuperview().offset(20)
                make.trailing.equalToSuperview().offset(-20)
                make.height.greaterThanOrEqualTo(80)
            }
            
            // 图标
            let iconView = NSImageView()
            iconView.image = NSImage(systemSymbolName: req.2, accessibilityDescription: nil)
            iconView.contentTintColor = .systemBlue
            iconView.symbolConfiguration = NSImage.SymbolConfiguration(pointSize: 24, weight: .regular)
            container.addSubview(iconView)
            
            iconView.snp.makeConstraints { make in
                make.leading.equalToSuperview().offset(16)
                make.centerY.equalToSuperview()
                make.width.height.equalTo(32)
            }
            
            // 标题
            let titleLabel = NSTextField(labelWithString: "\(index + 1). \(req.0)")
            titleLabel.font = .systemFont(ofSize: 16, weight: .bold)
            container.addSubview(titleLabel)
            
            titleLabel.snp.makeConstraints { make in
                make.top.equalToSuperview().offset(16)
                make.leading.equalTo(iconView.snp.trailing).offset(16)
                make.trailing.equalToSuperview().offset(-16)
            }
            
            // 描述
            let descLabel = NSTextField(wrappingLabelWithString: req.1)
            descLabel.font = .systemFont(ofSize: 14)
            descLabel.textColor = .secondaryLabelColor
            container.addSubview(descLabel)
            
            descLabel.snp.makeConstraints { make in
                make.top.equalTo(titleLabel.snp.bottom).offset(8)
                make.leading.equalTo(titleLabel)
                make.trailing.equalTo(titleLabel)
                make.bottom.equalToSuperview().offset(-16)
            }
            
            lastView = container
        }
        
        // 底部留白
        if let last = lastView {
            last.snp.makeConstraints { make in
                make.bottom.equalToSuperview().offset(-20)
            }
        }
    }
    
    @objc private func backAction() {
        onBack?()
    }
}

private class FlippedView: NSView {
    override var isFlipped: Bool { return true }
}
