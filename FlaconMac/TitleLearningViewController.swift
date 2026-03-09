import Cocoa
import SnapKit

struct LearningStep {
    let title: String
    let description: String
    let iconName: String
    let color: NSColor
}

// 自定义 View，重写 isFlipped 以确保内容从顶部开始排列
private class FlippedView: NSView {
    override var isFlipped: Bool {
        return true
    }
}

class StepChecklistView: NSView {
    var onToggle: ((Bool) -> Void)?
    private let step: LearningStep
    private var isCompleted: Bool
    
    // UI Elements
    private let containerView = NSView()
    private let iconBg = NSView()
    private let iconView = NSImageView()
    private let titleLabel = NSTextField(labelWithString: "")
    private let descLabel = NSTextField(wrappingLabelWithString: "")
    private let checkbox = NSImageView()
    
    init(step: LearningStep, isCompleted: Bool) {
        self.step = step
        self.isCompleted = isCompleted
        super.init(frame: .zero)
        setupUI()
        updateState(animated: false)
    }
    
    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }
    
    private func setupUI() {
        // 容器样式
        addSubview(containerView)
        containerView.wantsLayer = true
        containerView.layer?.cornerRadius = 12
        containerView.layer?.borderWidth = 1
        
        containerView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }
        
        // 左侧图标区域
        iconBg.wantsLayer = true
        iconBg.layer?.cornerRadius = 24
        containerView.addSubview(iconBg)
        
        iconView.symbolConfiguration = NSImage.SymbolConfiguration(pointSize: 24, weight: .semibold)
        iconBg.addSubview(iconView)
        
        // 文本内容
        titleLabel.font = .systemFont(ofSize: 16, weight: .bold)
        titleLabel.textColor = .labelColor
        containerView.addSubview(titleLabel)
        
        descLabel.font = .systemFont(ofSize: 14)
        descLabel.textColor = .secondaryLabelColor
        containerView.addSubview(descLabel)
        
        // 右侧复选框
        checkbox.symbolConfiguration = NSImage.SymbolConfiguration(pointSize: 24, weight: .regular)
        containerView.addSubview(checkbox)
        
        // 布局
        iconBg.snp.makeConstraints { make in
            make.leading.equalToSuperview().offset(16)
            make.centerY.equalToSuperview()
            make.width.height.equalTo(48)
        }
        
        iconView.snp.makeConstraints { make in
            make.center.equalToSuperview()
        }
        
        checkbox.snp.makeConstraints { make in
            make.trailing.equalToSuperview().offset(-16)
            make.centerY.equalToSuperview()
            make.width.height.equalTo(24)
        }
        
        titleLabel.snp.makeConstraints { make in
            make.top.equalToSuperview().offset(16)
            make.leading.equalTo(iconBg.snp.trailing).offset(16)
            make.trailing.equalTo(checkbox.snp.leading).offset(-16)
        }
        
        descLabel.snp.makeConstraints { make in
            make.top.equalTo(titleLabel.snp.bottom).offset(8)
            make.leading.equalTo(titleLabel)
            make.trailing.equalTo(checkbox.snp.leading).offset(-16)
            make.bottom.equalToSuperview().offset(-16)
        }
        
        // 点击手势
        let clickGesture = NSClickGestureRecognizer(target: self, action: #selector(handleClick))
        self.addGestureRecognizer(clickGesture)
        
        // 填充数据
        titleLabel.stringValue = step.title
        descLabel.stringValue = step.description
    }
    
    @objc private func handleClick() {
        isCompleted.toggle()
        updateState(animated: true)
        onToggle?(isCompleted)
    }
    
    private func updateState(animated: Bool) {
        NSAnimationContext.runAnimationGroup { context in
            context.duration = animated ? 0.2 : 0
            
            if isCompleted {
                // 完成状态
                containerView.layer?.backgroundColor = NSColor.controlAccentColor.withAlphaComponent(0.1).cgColor
                containerView.layer?.borderColor = NSColor.controlAccentColor.cgColor
                
                iconBg.layer?.backgroundColor = NSColor.controlAccentColor.withAlphaComponent(0.2).cgColor
                iconView.image = NSImage(systemSymbolName: "checkmark", accessibilityDescription: nil)
                iconView.contentTintColor = NSColor.controlAccentColor
                
                checkbox.image = NSImage(systemSymbolName: "checkmark.circle.fill", accessibilityDescription: nil)
                checkbox.contentTintColor = NSColor.controlAccentColor
                
                titleLabel.textColor = NSColor.controlAccentColor
            } else {
                // 未完成状态
                containerView.layer?.backgroundColor = NSColor.controlBackgroundColor.cgColor
                containerView.layer?.borderColor = NSColor.separatorColor.cgColor
                
                iconBg.layer?.backgroundColor = step.color.withAlphaComponent(0.1).cgColor
                iconView.image = NSImage(systemSymbolName: step.iconName, accessibilityDescription: nil)
                iconView.contentTintColor = step.color
                
                checkbox.image = NSImage(systemSymbolName: "circle", accessibilityDescription: nil)
                checkbox.contentTintColor = .tertiaryLabelColor
                
                titleLabel.textColor = .labelColor
            }
        }
    }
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
    
    private var completedSteps: Set<Int> {
        get {
            let array = UserDefaults.standard.array(forKey: "TitleLearning_CompletedSteps") as? [Int] ?? []
            return Set(array)
        }
        set {
            UserDefaults.standard.set(Array(newValue), forKey: "TitleLearning_CompletedSteps")
        }
    }
    
    override func loadView() {
        self.view = NSView()
        self.view.wantsLayer = true
        self.view.layer?.backgroundColor = NSColor.windowBackgroundColor.cgColor
        
        setupUI()
    }
    
    private func setupUI() {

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
        let contentView = FlippedView()
        scrollView.documentView = contentView
        
        // 关键修复：确保 contentView 的宽度等于 scrollView 的可见宽度
        contentView.snp.makeConstraints { make in
            make.top.leading.trailing.equalToSuperview()
            make.width.equalTo(scrollView.contentView)
        }
        
        // 构建时间轴/步骤列表
        var lastView: NSView?
        
        for (index, step) in steps.enumerated() {
            let isCompleted = completedSteps.contains(index)
            let stepView = StepChecklistView(step: step, isCompleted: isCompleted)
            stepView.onToggle = { [weak self] completed in
                if completed {
                    self?.completedSteps.insert(index)
                } else {
                    self?.completedSteps.remove(index)
                }
            }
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
}
