import Cocoa
import SnapKit

struct ListingItem {
    let level: String
    let title: String
    let description: String
    let iconName: String
    let color: NSColor
    let type: ItemType
    
    enum ItemType {
        case skill, memo
    }
}

class ListingCollectionViewItem: NSCollectionViewItem {
    
    // UI Elements
    private let cardView = NSView()
    private let iconView = NSImageView()
    private let titleLabel = NSTextField(labelWithString: "")
    private let descLabel = NSTextField(wrappingLabelWithString: "")
    private let badgeView = NSView()
    private let badgeLabel = NSTextField(labelWithString: "")
    
    // Data
    var item: ListingItem? {
        didSet {
            updateUI()
        }
    }
    
    override func loadView() {
        self.view = NSView()
        self.view.wantsLayer = true
        setupUI()
    }
    
    private func setupUI() {
        // 卡片背景
        cardView.wantsLayer = true
        cardView.layer?.backgroundColor = NSColor.textBackgroundColor.cgColor // 使用更亮的背景
        cardView.layer?.cornerRadius = 16
        cardView.layer?.borderWidth = 1
        cardView.layer?.borderColor = NSColor.separatorColor.withAlphaComponent(0.5).cgColor
        // 添加更柔和的阴影
        cardView.shadow = NSShadow()
        cardView.layer?.shadowColor = NSColor.black.cgColor
        cardView.layer?.shadowOpacity = 0.08
        cardView.layer?.shadowOffset = CGSize(width: 0, height: 4)
        cardView.layer?.shadowRadius = 8
        
        self.view.addSubview(cardView)
        
        cardView.snp.makeConstraints { make in
            make.edges.equalToSuperview().inset(10)
        }
        
        // 图标背景
        let iconBgView = NSView()
        iconBgView.wantsLayer = true
        iconBgView.layer?.cornerRadius = 20
        iconBgView.identifier = NSUserInterfaceItemIdentifier("iconBg")
        cardView.addSubview(iconBgView)
        
        iconBgView.snp.makeConstraints { make in
            make.top.leading.equalToSuperview().offset(20)
            make.width.height.equalTo(40)
        }
        
        // 图标
        iconView.symbolConfiguration = NSImage.SymbolConfiguration(pointSize: 20, weight: .semibold)
        iconBgView.addSubview(iconView)
        
        iconView.snp.makeConstraints { make in
            make.center.equalToSuperview()
        }
        
        // 难度标签 Badge
        badgeView.wantsLayer = true
        badgeView.layer?.cornerRadius = 8
        cardView.addSubview(badgeView)
        
        badgeLabel.font = .systemFont(ofSize: 11, weight: .bold)
        badgeView.addSubview(badgeLabel)
        
        badgeView.snp.makeConstraints { make in
            make.centerY.equalTo(iconBgView)
            make.trailing.equalToSuperview().offset(-20)
            make.height.equalTo(24)
            make.width.greaterThanOrEqualTo(50)
        }
        
        badgeLabel.snp.makeConstraints { make in
            make.center.equalToSuperview()
            make.leading.equalToSuperview().offset(10)
            make.trailing.equalToSuperview().offset(-10)
        }
        
        // 标题
        titleLabel.font = .systemFont(ofSize: 16, weight: .bold)
        titleLabel.textColor = .labelColor
        cardView.addSubview(titleLabel)
        
        titleLabel.snp.makeConstraints { make in
            make.top.equalTo(iconBgView.snp.bottom).offset(16)
            make.leading.equalToSuperview().offset(20)
            make.trailing.equalToSuperview().offset(-20)
        }
        
        // 描述
        descLabel.font = .systemFont(ofSize: 13)
        descLabel.textColor = .secondaryLabelColor
        descLabel.lineBreakMode = .byWordWrapping
        descLabel.maximumNumberOfLines = 3
        cardView.addSubview(descLabel)
        
        descLabel.snp.makeConstraints { make in
            make.top.equalTo(titleLabel.snp.bottom).offset(8)
            make.leading.trailing.equalTo(titleLabel)
            make.bottom.lessThanOrEqualToSuperview().offset(-20)
        }
    }
    
    private func updateUI() {
        guard let item = item else { return }
        
        // 更新图标背景色
        if let bgView = cardView.subviews.first(where: { $0.identifier?.rawValue == "iconBg" }) {
            bgView.layer?.backgroundColor = item.color.withAlphaComponent(0.1).cgColor
        }
        
        iconView.image = NSImage(systemSymbolName: item.iconName, accessibilityDescription: item.title)
        iconView.contentTintColor = item.color
        
        titleLabel.stringValue = item.title
        descLabel.stringValue = item.description
        
        badgeView.layer?.backgroundColor = item.color.withAlphaComponent(0.1).cgColor
        badgeLabel.stringValue = item.level
        badgeLabel.textColor = item.color
    }
    
    // 鼠标悬停效果 (可选)
    override func mouseEntered(with event: NSEvent) {
        NSAnimationContext.runAnimationGroup { context in
            context.duration = 0.2
            context.timingFunction = CAMediaTimingFunction(name: .easeOut)
            self.cardView.animator().layer?.transform = CATransform3DMakeScale(1.03, 1.03, 1.0)
            self.cardView.animator().layer?.shadowOpacity = 0.15
            self.cardView.animator().layer?.shadowOffset = CGSize(width: 0, height: 8)
            self.cardView.animator().layer?.shadowRadius = 12
        }
    }
    
    override func mouseExited(with event: NSEvent) {
        NSAnimationContext.runAnimationGroup { context in
            context.duration = 0.2
            context.timingFunction = CAMediaTimingFunction(name: .easeOut)
            self.cardView.animator().layer?.transform = CATransform3DIdentity
            self.cardView.animator().layer?.shadowOpacity = 0.08
            self.cardView.animator().layer?.shadowOffset = CGSize(width: 0, height: 4)
            self.cardView.animator().layer?.shadowRadius = 8
        }
    }
    
    func updateTrackingAreas() {
        
        // 确保追踪区域正确
        if let trackingArea = self.view.trackingAreas.first {
            self.view.removeTrackingArea(trackingArea)
        }
        let trackingArea = NSTrackingArea(rect: self.view.bounds, options: [.mouseEnteredAndExited, .activeInActiveApp], owner: self, userInfo: nil)
        self.view.addTrackingArea(trackingArea)
    }
}

class ListingViewController: NSViewController {
    
    private var collectionView: NSCollectionView!
    private var scrollView: NSScrollView!
    
    private let items: [ListingItem] = [
        ListingItem(level: "入门级", title: "标题优化 (Title)", description: "包含品牌、核心关键词、核心卖点。避免堆砌，保持可读性。", iconName: "text.cursor", color: .systemBlue, type: .skill),
        ListingItem(level: "入门级", title: "主图要求 (Main Image)", description: "纯白背景，产品占比85%以上。不能有文字、水印或赠品。", iconName: "photo", color: .systemBlue, type: .skill),
        ListingItem(level: "进阶级", title: "五点描述 (Bullet Points)", description: "前三点突出核心功能，后两点强调售后保障。每点开头大写简短摘要。", iconName: "list.bullet.indent", color: .systemGreen, type: .skill),
        ListingItem(level: "进阶级", title: "后台关键词 (Search Terms)", description: "250个字符以内。不要重复标题中的词，不需要标点符号，不要包含竞品品牌名。", iconName: "magnifyingglass", color: .systemGreen, type: .skill),
        ListingItem(level: "专家级", title: "A+ 页面 (A+ Content)", description: "通过图文结合展示品牌故事和对比图。提高转化率的关键工具。", iconName: "doc.richtext", color: .systemPurple, type: .skill),
        ListingItem(level: "专家级", title: "视频展示 (Video)", description: "前15秒抓住眼球。展示产品使用场景和解决的痛点。", iconName: "play.rectangle", color: .systemPurple, type: .skill),
        ListingItem(level: "备忘录", title: "违禁词检查", description: "避免使用：Best, No.1, Free, Guarantee 等夸大或绝对化词汇。", iconName: "exclamationmark.triangle", color: .systemOrange, type: .memo),
        ListingItem(level: "备忘录", title: "字符限制提醒", description: "大多数类目标题限200字符，五点限500字符/条。", iconName: "character.cursor.ibeam", color: .systemOrange, type: .memo)
    ]
    
    override func loadView() {
        self.view = NSView()
        self.view.wantsLayer = true
        self.view.layer?.backgroundColor = NSColor.windowBackgroundColor.cgColor
        
        setupUI()
    }
    
    private func setupUI() {
        // 顶部 Header
        let headerView = NSView()
        headerView.wantsLayer = true
        headerView.layer?.backgroundColor = NSColor.systemBlue.withAlphaComponent(0.05).cgColor // 轻微的蓝色背景
        self.view.addSubview(headerView)
        
        headerView.snp.makeConstraints { make in
            make.top.leading.trailing.equalToSuperview()
            make.height.equalTo(180)
        }
        
        // 装饰性背景圆 (可选)
        let circleView = NSView()
        circleView.wantsLayer = true
        circleView.layer?.cornerRadius = 100
        circleView.layer?.backgroundColor = NSColor.systemBlue.withAlphaComponent(0.1).cgColor
        headerView.addSubview(circleView)
        
        circleView.snp.makeConstraints { make in
            make.trailing.equalToSuperview().offset(-60)
            make.top.equalToSuperview().offset(-40)
            make.width.height.equalTo(200)
        }
        
        let titleLabel = NSTextField(labelWithString: "Listing 优化指南")
        titleLabel.font = .systemFont(ofSize: 32, weight: .heavy)
        titleLabel.textColor = .labelColor
        headerView.addSubview(titleLabel)
        
        titleLabel.snp.makeConstraints { make in
            make.top.equalToSuperview().offset(48)
            make.leading.equalToSuperview().offset(48)
        }
        
        let subtitleLabel = NSTextField(wrappingLabelWithString: "掌握核心要素，打造高转化率页面。\n从标题到 A+ 页面，每一个细节都决定了产品的成败。")
        subtitleLabel.font = .systemFont(ofSize: 15)
        subtitleLabel.textColor = .secondaryLabelColor
        headerView.addSubview(subtitleLabel)
        
        subtitleLabel.snp.makeConstraints { make in
            make.top.equalTo(titleLabel.snp.bottom).offset(12)
            make.leading.equalTo(titleLabel)
            make.width.lessThanOrEqualTo(600)
        }
        
        // Collection View Setup
        let flowLayout = NSCollectionViewFlowLayout()
        // flowLayout.itemSize = NSSize(width: 260, height: 180) // 移除固定尺寸，改为代理动态计算
        flowLayout.sectionInset = NSEdgeInsets(top: 30, left: 48, bottom: 40, right: 48)
        flowLayout.minimumInteritemSpacing = 24
        flowLayout.minimumLineSpacing = 24
        
        collectionView = NSCollectionView()
        collectionView.collectionViewLayout = flowLayout
        collectionView.isSelectable = true
        collectionView.backgroundColors = [.clear]
        
        scrollView = NSScrollView()
        scrollView.hasVerticalScroller = true
        scrollView.drawsBackground = false
        scrollView.borderType = .noBorder
        scrollView.documentView = collectionView
        self.view.addSubview(scrollView)
        
        scrollView.snp.makeConstraints { make in
            make.top.equalTo(headerView.snp.bottom)
            make.leading.trailing.bottom.equalToSuperview()
        }
        
        // 注册 Item
        collectionView.register(ListingCollectionViewItem.self, forItemWithIdentifier: NSUserInterfaceItemIdentifier("ListingCollectionViewItem"))
        
        collectionView.dataSource = self
        collectionView.delegate = self
        
        // 监听窗口大小变化以调整布局
        NotificationCenter.default.addObserver(self, selector: #selector(windowDidResize), name: NSWindow.didResizeNotification, object: nil)
    }
    
    @objc private func windowDidResize(_ notification: Notification) {
        // 可以在这里根据窗口宽度动态调整 itemSize 或 sectionInset
        // 简单的自适应列数由 FlowLayout 自动处理，只要空间足够
        collectionView.collectionViewLayout?.invalidateLayout()
    }
}

extension ListingViewController: NSCollectionViewDataSource, NSCollectionViewDelegate, NSCollectionViewDelegateFlowLayout {
    
    func collectionView(_ collectionView: NSCollectionView, layout collectionViewLayout: NSCollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> NSSize {
        // 使用实际的 ScrollView 宽度，因为它包含滚动条，可能需要扣除
        let width = collectionView.bounds.width
        
        let insets = NSEdgeInsets(top: 30, left: 48, bottom: 40, right: 48)
        let spacing: CGFloat = 24
        
        // 目标列数：3列
        let columns: CGFloat = 3
        
        // 计算可用宽度
        // 注意：如果宽度太小导致无法容纳3列，FlowLayout会自动换行，所以这里计算出的宽度可能会导致实际列数少于3（如果窗口很小）
        // 但我们会尽力计算出适合3列的宽度
        let availableWidth = width - insets.left - insets.right - (spacing * (columns - 1))
        
        // 计算每个 item 的宽度
        let itemWidth = floor(availableWidth / columns)
        
        // 保持高度一致，宽度自适应
        // 确保宽度不小于最小值，避免布局错乱
        let finalWidth = max(itemWidth, 200)
        
        return NSSize(width: finalWidth, height: 180)
    }
    
    func collectionView(_ collectionView: NSCollectionView, numberOfItemsInSection section: Int) -> Int {
        return items.count
    }
    
    func collectionView(_ collectionView: NSCollectionView, itemForRepresentedObjectAt indexPath: IndexPath) -> NSCollectionViewItem {
        let item = collectionView.makeItem(withIdentifier: NSUserInterfaceItemIdentifier("ListingCollectionViewItem"), for: indexPath)
        
        if let listingItem = item as? ListingCollectionViewItem {
            listingItem.item = items[indexPath.item]
        }
        
        return item
    }
    
    func collectionView(_ collectionView: NSCollectionView, didSelectItemsAt indexPaths: Set<IndexPath>) {
        guard let indexPath = indexPaths.first else { return }
        let item = items[indexPath.item]
        
        let detailVC = ListingDetailViewController(item: item)
        self.navigationController?.pushViewController(detailVC)
        
        collectionView.deselectItems(at: indexPaths)
    }
}
