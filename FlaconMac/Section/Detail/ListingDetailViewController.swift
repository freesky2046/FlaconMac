import Cocoa
import SnapKit

class ListingDetailViewController: NSViewController {
    
    private let item: ListingItem
    
    init(item: ListingItem) {
        self.item = item
        super.init(nibName: nil, bundle: nil)
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    override func loadView() {
        self.view = NSView()
        self.view.wantsLayer = true
        self.view.layer?.backgroundColor =   NSColor.windowBackgroundColor.cgColor
        
        setupUI()
    }
    
    private func setupUI() {
        // 创建 ScrollView
        let scrollView = NSScrollView()
        scrollView.hasVerticalScroller = true
//        scrollView.drawsBackground = false
        scrollView.borderType = .noBorder
        scrollView.wantsLayer = true
        scrollView.automaticallyAdjustsContentInsets = false // 禁止自动调整内边距，防止顶部留白
        self.view.addSubview(scrollView)
        
        scrollView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }
        
        // 创建内容容器 View (使用 FlippedView 确保内容从顶部开始)
        let contentView = FlippedView()
        contentView.wantsLayer = true
//        contentView.layer?.backgroundColor = NSColor.red.cgColor
        scrollView.documentView = contentView
        
        contentView.snp.makeConstraints { make in
            make.top.equalToSuperview()
            make.leading.trailing.equalTo(self.view)
            // 高度由内容撑开，不固定
        }
        
        // --- 顶部 Header 区域 ---
        let headerView = NSView()
        headerView.wantsLayer = true
        headerView.layer?.backgroundColor = item.color.withAlphaComponent(0.08).cgColor
        contentView.addSubview(headerView)
        
        headerView.snp.makeConstraints { make in
            make.top.leading.trailing.equalToSuperview() // 确保顶部紧贴
            make.height.equalTo(60) // 进一步缩小高度
        }
        
        // 返回按钮
        let backButton = NSButton(title: "返回", target: self, action: #selector(backAction))
        backButton.bezelStyle = .texturedRounded
        backButton.image = NSImage(systemSymbolName: "chevron.left", accessibilityDescription: "Back")
        backButton.font = .systemFont(ofSize: 13, weight: .medium)
        headerView.addSubview(backButton)
        
        backButton.snp.makeConstraints { make in
            make.leading.equalToSuperview().offset(16)
            make.centerY.equalToSuperview()
            make.width.equalTo(50)
        }
        
        // 小图标
        let iconView = NSImageView()
        iconView.image = NSImage(systemSymbolName: item.iconName, accessibilityDescription: item.title)
        iconView.contentTintColor = item.color
        iconView.symbolConfiguration = NSImage.SymbolConfiguration(pointSize: 20, weight: .semibold)
        headerView.addSubview(iconView)
        
        iconView.snp.makeConstraints { make in
            make.leading.equalTo(backButton.snp.trailing).offset(12)
            make.centerY.equalToSuperview()
            make.width.height.equalTo(24)
        }
        
        // 标题 (单行显示，与图标对齐)
        let titleLabel = NSTextField(labelWithString: item.title)
        titleLabel.font = .systemFont(ofSize: 18, weight: .bold)
        titleLabel.textColor = .labelColor
        headerView.addSubview(titleLabel)
        
        titleLabel.snp.makeConstraints { make in
            make.leading.equalTo(iconView.snp.trailing).offset(10)
            make.centerY.equalToSuperview()
        }
        
        // 难度标签 (Badge) - 移到标题右侧
        let badgeView = NSView()
        badgeView.wantsLayer = true
        badgeView.layer?.backgroundColor = item.color.cgColor
        badgeView.layer?.cornerRadius = 8
        headerView.addSubview(badgeView)
        
        let badgeLabel = NSTextField(labelWithString: item.level)
        badgeLabel.font = .systemFont(ofSize: 10, weight: .bold)
        badgeLabel.textColor = .white
        badgeView.addSubview(badgeLabel)
        
        badgeView.snp.makeConstraints { make in
            make.leading.equalTo(titleLabel.snp.trailing).offset(12)
            make.centerY.equalToSuperview()
            make.height.equalTo(18)
            make.width.greaterThanOrEqualTo(44)
        }
        
        badgeLabel.snp.makeConstraints { make in
            make.center.equalToSuperview()
            make.leading.equalToSuperview().offset(6)
            make.trailing.equalToSuperview().offset(-6)
        }
        
        // --- 主要内容区域 ---
        
        // 简介卡片 (减少顶部间距)
        let introCard = createCardView()
        contentView.addSubview(introCard)
        
        introCard.snp.makeConstraints { make in
            make.top.equalTo(headerView.snp.bottom).offset(16) // 减少间距 24 -> 16
            make.leading.equalToSuperview().offset(24)
            make.trailing.equalToSuperview().offset(-24)
        }
        
        let introTitle = createSectionTitle("核心概念")
        introCard.addSubview(introTitle)
        
        let descLabel = NSTextField(wrappingLabelWithString: item.description)
        descLabel.font = .systemFont(ofSize: 15)
        descLabel.textColor = .labelColor
        introCard.addSubview(descLabel)
        
        introTitle.snp.makeConstraints { make in
            make.top.leading.equalToSuperview().offset(20)
        }
        
        descLabel.snp.makeConstraints { make in
            make.top.equalTo(introTitle.snp.bottom).offset(12)
            make.leading.equalTo(introTitle)
            make.trailing.equalToSuperview().offset(-20)
            make.bottom.equalToSuperview().offset(-20)
        }
        
        // 实操建议卡片
        let tipsCard = createCardView()
        contentView.addSubview(tipsCard)
        
        tipsCard.snp.makeConstraints { make in
            make.top.equalTo(introCard.snp.bottom).offset(20)
            make.leading.trailing.equalTo(introCard)
        }
        
        let tipsTitle = createSectionTitle("实操指南")
        tipsCard.addSubview(tipsTitle)
        
        // 模拟更丰富的列表内容
        let tipsStack = NSStackView()
        tipsStack.orientation = .vertical
        tipsStack.alignment = .leading
        tipsStack.spacing = 16
        tipsCard.addSubview(tipsStack)
        
        let tip1 = createTipItem(icon: "chart.line.uptrend.xyaxis", text: "关键指标监控：持续关注点击率(CTR)和转化率(CVR)，低于行业平均水平需立即优化。")
        let tip2 = createTipItem(icon: "eye", text: "竞品分析：定期观察 Top 100 竞品的图片和文案变动，寻找差异化切入点。")
        let tip3 = createTipItem(icon: "shield.checkerboard", text: "平台合规：确保所有图片和文字符合亚马逊最新的政策规定，避免因违规导致下架。")
        
        tipsStack.addArrangedSubview(tip1)
        tipsStack.addArrangedSubview(tip2)
        tipsStack.addArrangedSubview(tip3)
        
        tipsTitle.snp.makeConstraints { make in
            make.top.leading.equalToSuperview().offset(20)
        }
        
        tipsStack.snp.makeConstraints { make in
            make.top.equalTo(tipsTitle.snp.bottom).offset(16)
            make.leading.equalTo(tipsTitle)
            make.trailing.equalToSuperview().offset(-20)
            make.bottom.equalToSuperview().offset(-20)
        }
        
        // --- 学习路线入口 ---
        let learningButton = NSButton(title: "查看亚马逊标题优化学习路线", target: self, action: #selector(openLearningPath))
        learningButton.bezelStyle = .rounded
        learningButton.font = .systemFont(ofSize: 14, weight: .medium)
        contentView.addSubview(learningButton)
        
        learningButton.snp.makeConstraints { make in
            make.top.equalTo(tipsCard.snp.bottom).offset(30)
            make.centerX.equalToSuperview()
            make.height.equalTo(32)
            make.width.equalTo(240)
            make.bottom.equalToSuperview().offset(-40) // 恢复正常底部间距
        }
    }
    
    // 自定义 View，重写 isFlipped 以确保内容从顶部开始排列
    private class FlippedView: NSView {
        override var isFlipped: Bool {
            return true
        }
    }
    
    @objc private func openLearningPath() {
        let learningVC = TitleLearningViewController()
        self.navigationController?.pushViewController(learningVC, animated: true)
    }
    
    // 辅助方法：创建卡片背景
    private func createCardView() -> NSView {
        let view = NSView()
        view.wantsLayer = true
        view.layer?.backgroundColor = NSColor.controlBackgroundColor.cgColor
        view.layer?.cornerRadius = 12
        view.layer?.borderWidth = 1
        view.layer?.borderColor = NSColor.separatorColor.cgColor
        return view
    }
    
    // 辅助方法：创建分节标题
    private func createSectionTitle(_ text: String) -> NSTextField {
        let label = NSTextField(labelWithString: text)
        label.font = .systemFont(ofSize: 16, weight: .bold)
        label.textColor = .headerTextColor
        return label
    }
    
    // 辅助方法：创建带图标的建议条目
    private func createTipItem(icon: String, text: String) -> NSView {
        let container = NSView()
        
        let iconView = NSImageView()
        iconView.image = NSImage(systemSymbolName: icon, accessibilityDescription: nil)
        iconView.contentTintColor = item.color
        iconView.symbolConfiguration = NSImage.SymbolConfiguration(pointSize: 18, weight: .regular)
        container.addSubview(iconView)
        
        let label = NSTextField(wrappingLabelWithString: text)
        label.font = .systemFont(ofSize: 14)
        label.textColor = .secondaryLabelColor
        container.addSubview(label)
        
        iconView.snp.makeConstraints { make in
            make.leading.top.equalToSuperview()
            make.width.height.equalTo(24)
        }
        
        label.snp.makeConstraints { make in
            make.leading.equalTo(iconView.snp.trailing).offset(12)
            make.top.equalToSuperview().offset(2)
            make.trailing.equalToSuperview()
            make.bottom.equalToSuperview()
        }
        
        return container
    }
    
    @objc private func backAction() {
        self.navigationController?.popViewController()
    }
}
