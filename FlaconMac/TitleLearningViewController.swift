import Cocoa
import SnapKit

struct LearningStep {
    let title: String
    let description: String
    let iconName: String
    let color: NSColor
}

class TitleLearningViewController: NSViewController {
    
    private let steps: [LearningStep] = [
        LearningStep(title: "1. 关键词挖掘", description: "使用工具（如 H10, JS）收集核心流量词和长尾词。分析竞品标题，提取高频关键词。", iconName: "magnifyingglass", color: .systemBlue),
        LearningStep(title: "2. 品牌先行", description: "标题首位必须是品牌名（Brand Name），建立品牌认知，防止被跟卖。", iconName: "tag.fill", color: .systemPurple),
        LearningStep(title: "3. 核心卖点提炼", description: "紧跟品牌名之后，用最简练的语言描述产品的核心功能、材质、适用场景。", iconName: "star.fill", color: .systemOrange),
        LearningStep(title: "4. 埋词与可读性", description: "将收集的关键词自然融入标题中。避免堆砌，保证语句通顺，符合当地语言习惯。", iconName: "text.alignleft", color: .systemGreen),
        LearningStep(title: "5. 格式规范检查", description: "首字母大写（介词除外）；数字用阿拉伯数字；避免使用促销性词语（如 Best Seller, Free）。", iconName: "checkmark.circle.fill", color: .systemRed),
        LearningStep(title: "6. 字符数控制", description: "通常建议控制在 200 字符以内（移动端显示约 80 字符，核心信息前置）。", iconName: "character.cursor.ibeam", color: .systemGray)
    ]
    
    override func loadView() {
        self.view = NSView()
        self.view.wantsLayer = true
        self.view.layer?.backgroundColor = NSColor.windowBackgroundColor.cgColor
        
        setupUI()
    }
    
    private func setupUI() {
        // 返回按钮
        let backButton = NSButton(title: "返回", target: self, action: #selector(backAction))
        backButton.bezelStyle = .texturedRounded
        backButton.image = NSImage(systemSymbolName: "chevron.left", accessibilityDescription: "Back")
        self.view.addSubview(backButton)
        
        backButton.snp.makeConstraints { make in
            make.top.leading.equalToSuperview().offset(20)
        }

        // 顶部标题
        let headerLabel = NSTextField(labelWithString: "亚马逊标题优化学习路线")
        headerLabel.font = .systemFont(ofSize: 24, weight: .bold)
        headerLabel.textColor = .labelColor
        self.view.addSubview(headerLabel)
        
        headerLabel.snp.makeConstraints { make in
            make.top.equalToSuperview().offset(30)
            make.centerX.equalToSuperview()
        }
        
        // 滚动视图
        let scrollView = NSScrollView()
        scrollView.hasVerticalScroller = true
        scrollView.drawsBackground = false
        scrollView.borderType = .noBorder
        self.view.addSubview(scrollView)
        
        scrollView.snp.makeConstraints { make in
            make.top.equalTo(headerLabel.snp.bottom).offset(20)
            make.leading.trailing.bottom.equalToSuperview()
        }
        
        // 内容容器
        let contentView = NSView()
        scrollView.documentView = contentView
        
        // 关键修复：确保 contentView 的宽度等于 scrollView 的可见宽度
        contentView.snp.makeConstraints { make in
            make.top.leading.trailing.equalToSuperview()
            make.width.equalTo(scrollView.contentView)
        }
        
        // 构建时间轴/步骤列表
        var lastView: NSView?
        
        for (index, step) in steps.enumerated() {
            let stepView = createStepView(step: step)
            contentView.addSubview(stepView)
            
            stepView.snp.makeConstraints { make in
                if let last = lastView {
                    make.top.equalTo(last.snp.bottom).offset(24)
                } else {
                    make.top.equalToSuperview().offset(20)
                }
                make.leading.equalToSuperview().offset(40)
                make.trailing.equalToSuperview().offset(-40)
            }
            
            // 连接线 (除了最后一个)
            if index < steps.count - 1 {
                let line = NSView()
                line.wantsLayer = true
                line.layer?.backgroundColor = NSColor.separatorColor.cgColor
                contentView.addSubview(line, positioned: .below, relativeTo: stepView)
                
                line.snp.makeConstraints { make in
                    make.top.equalTo(stepView.snp.bottom)
                    make.leading.equalTo(stepView).offset(40) // 对齐图标中心
                    make.width.equalTo(2)
                    make.height.equalTo(24)
                }
            }
            
            lastView = stepView
        }
        
        // 设置 contentView 底部约束
        if let last = lastView {
            last.snp.makeConstraints { make in
                make.bottom.equalToSuperview().offset(-40)
            }
        }
    }
    
    @objc private func backAction() {
        // 如果是被 present (Sheet) 出来的，则 dismiss
        if let presenting = presentingViewController {
            presenting.dismiss(self)
        } else {
            // 否则尝试 pop (兼容旧逻辑)
            // self.navigationController?.popViewController()
            self.view.window?.close()
        }
    }
    
    private func createStepView(step: LearningStep) -> NSView {
        let container = NSView()
        container.wantsLayer = true
        container.layer?.backgroundColor = NSColor.controlBackgroundColor.cgColor
        container.layer?.cornerRadius = 12
        container.layer?.borderWidth = 1
        container.layer?.borderColor = NSColor.separatorColor.cgColor
        
        // 左侧图标区域
        let iconBg = NSView()
        iconBg.wantsLayer = true
        iconBg.layer?.backgroundColor = step.color.withAlphaComponent(0.1).cgColor
        iconBg.layer?.cornerRadius = 24
        container.addSubview(iconBg)
        
        let iconView = NSImageView()
        iconView.image = NSImage(systemSymbolName: step.iconName, accessibilityDescription: nil)
        iconView.contentTintColor = step.color
        iconView.symbolConfiguration = NSImage.SymbolConfiguration(pointSize: 24, weight: .semibold)
        iconBg.addSubview(iconView)
        
        // 文本内容
        let titleLabel = NSTextField(labelWithString: step.title)
        titleLabel.font = .systemFont(ofSize: 16, weight: .bold)
        titleLabel.textColor = .labelColor
        container.addSubview(titleLabel)
        
        let descLabel = NSTextField(wrappingLabelWithString: step.description)
        descLabel.font = .systemFont(ofSize: 14)
        descLabel.textColor = .secondaryLabelColor
        container.addSubview(descLabel)
        
        // 约束布局
        iconBg.snp.makeConstraints { make in
            make.leading.equalToSuperview().offset(16)
            make.centerY.equalToSuperview()
            make.width.height.equalTo(48)
        }
        
        iconView.snp.makeConstraints { make in
            make.center.equalToSuperview()
        }
        
        titleLabel.snp.makeConstraints { make in
            make.top.equalToSuperview().offset(16)
            make.leading.equalTo(iconBg.snp.trailing).offset(16)
            make.trailing.equalToSuperview().offset(-16)
        }
        
        descLabel.snp.makeConstraints { make in
            make.top.equalTo(titleLabel.snp.bottom).offset(8)
            make.leading.equalTo(titleLabel)
            make.trailing.equalToSuperview().offset(-16)
            make.bottom.equalToSuperview().offset(-16)
        }
        
        return container
    }
}
