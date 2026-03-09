import Cocoa
import SnapKit

// 自定义 View，重写 isFlipped 以确保内容从顶部开始排列
private class FlippedView: NSView {
    override var isFlipped: Bool {
        return true
    }
}

class ProductResearchLearningViewController: NSViewController {
    
    private let steps: [LearningStep] = [
        LearningStep(title: "1. 市场容量与趋势分析", description: "利用 Google Trends 和亚马逊前台搜索量，判断类目是否处于上升期。避开垄断系数过高的红海类目。", iconName: "chart.xyaxis.line", color: .systemBlue),
        LearningStep(title: "2. 竞品差异化寻找", description: "分析 Top 100 竞品的差评（Review），找到用户痛点。在功能、材质、外观或包装上做微创新。", iconName: "magnifyingglass.circle", color: .systemPurple),
        LearningStep(title: "3. 供应链评估", description: "在 1688 或线下展会寻找优质工厂。核算起订量（MOQ）、开模成本和生产周期。", iconName: "shippingbox", color: .systemOrange),
        LearningStep(title: "4. 利润核算", description: "使用 FBA 计算器。确保毛利率在 30% 以上，ROI 大于 1:3。考虑头程运费、仓储费和广告成本。", iconName: "dollarsign.circle", color: .systemGreen),
        LearningStep(title: "5. 合规与侵权排查", description: "查询美国/欧盟专利库，确保无外观专利侵权。确认产品是否需要相关认证（如 CPC, FDA, CE）。", iconName: "shield.checkerboard", color: .systemRed)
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
        let headerLabel = NSTextField(labelWithString: "亚马逊选品调研学习路线")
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
        
        contentView.snp.makeConstraints { make in
            make.top.leading.trailing.equalToSuperview()
//            make.width.equalTo(scrollView.contentView)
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
