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
    
    // 解决视图复用问题
    override func prepareForReuse() {
        super.prepareForReuse()
        isSelected = false
        highlightState = .none
        cardView.layer?.backgroundColor = NSColor.clear.cgColor
        titleLabel.textColor = .labelColor
    }
    // Data
    var item: ListingItem? {
        didSet {
            updateUI()
            if isSidebarMode {
                updateSelectionState()
            }
        }
    }
    
    override func loadView() {
        self.view = NSView()
        self.view.wantsLayer = true
        setupUI()
    }
    
    // 增加一个模式属性，如果是 Sidebar 模式，则使用紧凑布局
    var isSidebarMode: Bool = true // 默认为 true，因为现在主要作为 sidebar 使用
    
    // 增加 highlightState 支持
    override var highlightState: NSCollectionViewItem.HighlightState {
        didSet {
            // print("highlightState changed to: \(highlightState.rawValue)")
            if isSidebarMode {
                updateSelectionState()
            } else {
                super.highlightState = highlightState
            }
        }
    }

    override var isSelected: Bool {
        didSet {
            // print("isSelected changed to: \(isSelected)")
            if isSidebarMode {
                updateSelectionState()
            } else {
                super.isSelected = isSelected
            }
        }
    }

    private func updateSelectionState() {
        let isSelectedOrHighlighted = isSelected || highlightState == .forSelection
        
        // 只有 Sidebar 模式下才需要这种自定义的高亮
        if isSidebarMode {
            if isSelectedOrHighlighted {
                // 确保视图层级正确
                if cardView.superview == nil {
                    self.view.addSubview(cardView)
                }
                
                cardView.layer?.backgroundColor = NSColor.controlAccentColor.withAlphaComponent(0.15).cgColor
                titleLabel.textColor = NSColor.controlAccentColor
                
                if let bgView = cardView.subviews.first(where: { $0.identifier?.rawValue == "iconBg" }) {
                    bgView.layer?.backgroundColor = NSColor.controlAccentColor.withAlphaComponent(0.2).cgColor
                }
                iconView.contentTintColor = NSColor.controlAccentColor
            } else {
                cardView.layer?.backgroundColor = NSColor.clear.cgColor
                titleLabel.textColor = .labelColor
                
                if let bgView = cardView.subviews.first(where: { $0.identifier?.rawValue == "iconBg" }), let item = item {
                    bgView.layer?.backgroundColor = item.color.withAlphaComponent(0.1).cgColor
                }
                if let item = item {
                    iconView.contentTintColor = item.color
                }
            }
        }
    }
    
    private func setupUI() {
        // 卡片背景
        cardView.wantsLayer = true
        
        if isSidebarMode {
            cardView.layer?.cornerRadius = 6 // Sidebar 模式圆角更小
            cardView.layer?.borderWidth = 0
            cardView.shadow = nil
            cardView.layer?.backgroundColor = NSColor.clear.cgColor
        } else {
            cardView.layer?.backgroundColor = NSColor.textBackgroundColor.cgColor // 使用更亮的背景
            cardView.layer?.cornerRadius = 12 // 稍微减小圆角
            cardView.layer?.borderWidth = 1
            cardView.layer?.borderColor = NSColor.separatorColor.withAlphaComponent(0.5).cgColor
            // 添加更柔和的阴影
            cardView.shadow = NSShadow()
            cardView.layer?.shadowColor = NSColor.black.cgColor
            cardView.layer?.shadowOpacity = 0.08
            cardView.layer?.shadowOffset = CGSize(width: 0, height: 4)
            cardView.layer?.shadowRadius = 8
        }
        
        self.view.addSubview(cardView)
        
        // 调整边距，Sidebar 模式下更紧凑
        cardView.snp.makeConstraints { make in
            if isSidebarMode {
                make.edges.equalToSuperview().inset(NSEdgeInsets(top: 2, left: 10, bottom: 2, right: 10))
            } else {
                make.edges.equalToSuperview().inset(10)
            }
        }
        
        // 图标背景
        let iconBgView = NSView()
        iconBgView.wantsLayer = true
        iconBgView.layer?.cornerRadius = isSidebarMode ? 6 : 20 // Sidebar 模式下圆角更小
        iconBgView.identifier = NSUserInterfaceItemIdentifier("iconBg")
        cardView.addSubview(iconBgView)
        
        iconBgView.snp.makeConstraints { make in
            if isSidebarMode {
                make.leading.equalToSuperview().offset(8)
                make.centerY.equalToSuperview()
                make.width.height.equalTo(26) // 更小的图标背景
            } else {
                make.top.leading.equalToSuperview().offset(20)
                make.width.height.equalTo(40)
            }
        }
        
        // 图标
        iconView.symbolConfiguration = NSImage.SymbolConfiguration(pointSize: isSidebarMode ? 14 : 20, weight: .medium)
        iconBgView.addSubview(iconView)
        
        iconView.snp.makeConstraints { make in
            make.center.equalToSuperview()
        }
        
        // 难度标签 Badge (Sidebar 模式下可能不需要显示，或者简化)
        if !isSidebarMode {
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
        }
        
        // 标题
        titleLabel.font = .systemFont(ofSize: isSidebarMode ? 13 : 16, weight: isSidebarMode ? .regular : .bold)
        titleLabel.textColor = .labelColor
        cardView.addSubview(titleLabel)
        
        titleLabel.snp.makeConstraints { make in
            if isSidebarMode {
                make.leading.equalTo(iconBgView.snp.trailing).offset(10)
                make.centerY.equalToSuperview()
                make.trailing.equalToSuperview().offset(-8)
            } else {
                make.top.equalTo(iconBgView.snp.bottom).offset(16)
                make.leading.equalToSuperview().offset(20)
                make.trailing.equalToSuperview().offset(-20)
            }
        }
        
        // 描述 (Sidebar 模式下隐藏描述)
        if !isSidebarMode {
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
    }
    
    private func updateUI() {
        guard let item = item else { return }
        
        // 更新图标背景色 (只有在未选中时才应用 item 颜色，否则会被 selection 覆盖)
        if !isSelected && highlightState == .none {
            if let bgView = cardView.subviews.first(where: { $0.identifier?.rawValue == "iconBg" }) {
                bgView.layer?.backgroundColor = item.color.withAlphaComponent(0.1).cgColor
            }
            iconView.contentTintColor = item.color
        }
        
        iconView.image = NSImage(systemSymbolName: item.iconName, accessibilityDescription: item.title)
        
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
    
    // 选中事件回调
    var onItemSelected: ((ListingItem) -> Void)?
    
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
        // Collection View Setup
        let flowLayout = NSCollectionViewFlowLayout()
        // flowLayout.itemSize = NSSize(width: 260, height: 180) // 移除固定尺寸，改为代理动态计算
        flowLayout.sectionInset = NSEdgeInsets(top: 10, left: 10, bottom: 10, right: 10) // 整体边距
        flowLayout.minimumInteritemSpacing = 0 // 不需要水平间距
        flowLayout.minimumLineSpacing = 4 // 列表项之间的垂直间距
        
        collectionView = NSCollectionView()
        collectionView.collectionViewLayout = flowLayout
        // 允许选择
        collectionView.isSelectable = true
        collectionView.allowsMultipleSelection = false
        collectionView.allowsEmptySelection = false // 必须选中一个
        collectionView.backgroundColors = [.clear]
        
        scrollView = NSScrollView()
        scrollView.documentView = collectionView
        scrollView.hasVerticalScroller = true
        scrollView.hasHorizontalScroller = false // Sidebar 不需要水平滚动
        scrollView.drawsBackground = false // 背景透明
        self.view.addSubview(scrollView)
        
        scrollView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }
        
        // 注册 Item
        collectionView.register(ListingCollectionViewItem.self, forItemWithIdentifier: NSUserInterfaceItemIdentifier("ListingCollectionViewItem"))
        
        collectionView.dataSource = self
        collectionView.delegate = self
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.02) {
            let firstIndexPath = IndexPath(item: 0, section: 0)
            self.collectionView(self.collectionView, didDeselectItemsAt: [firstIndexPath])
        }
        
    }

    override func viewDidAppear() {
        super.viewDidAppear()
        
        // 监听窗口大小变化以调整布局
        NotificationCenter.default.addObserver(self, selector: #selector(windowDidResize), name: NSWindow.didResizeNotification, object: nil)
        
        if let window = view.window {
            print("Initial Window Size: \(window.frame.size)")
        }
        
        
        
        // 默认选中第一项
//        if !items.isEmpty && collectionView.selectionIndexPaths.isEmpty {
//            let firstIndexPath = IndexPath(item: 0, section: 0)
//            
//            // 确保数据已加载
//            DispatchQueue.main.async {
//                self.collectionView(self.collectionView, didDeselectItemsAt: [firstIndexPath])
////                self.collectionView(self.collectionView, didDeselectItemsAt: [firstIndexPath])
////                self.collectionView.selectItems(at: [firstIndexPath], scrollPosition: .top)
////                self.collectionView.reloadItems(at: [firstIndexPath]) // 强制刷新 Cell UI
////                self.onItemSelected?(self.items[0])
//            }
//        }
    }
    
    @objc private func windowDidResize(_ notification: Notification) {
        // 可以在这里根据窗口宽度动态调整 itemSize 或 sectionInset
        // 简单的自适应列数由 FlowLayout 自动处理，只要空间足够
        if let window = view.window {
            print("Current Window Size: \(window.frame.size)")
        }
        collectionView.collectionViewLayout?.invalidateLayout()
    }
    
    func deselectAll() {
        collectionView.deselectAll(nil)
        // 手动清除所有可见项的选中状态
        for visibleItem in collectionView.visibleItems() {
            if let item = visibleItem as? ListingCollectionViewItem {
                item.isSelected = false
            }
        }
    }
}

extension ListingViewController: NSCollectionViewDataSource, NSCollectionViewDelegate, NSCollectionViewDelegateFlowLayout {
    
    func collectionView(_ collectionView: NSCollectionView, layout collectionViewLayout: NSCollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> NSSize {
        // Sidebar 模式下，强制单列，高度更小
        let width = collectionView.bounds.width
        let height: CGFloat = 44 // 标准列表项高度
        
        return NSSize(width: width, height: height)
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
        
        // 触发回调给 SplitViewController
        onItemSelected?(item)
        
        // 强制刷新所有 Cell 以更新选中状态 UI
        // collectionView.reloadItems(at: collectionView.visibleItems().compactMap { collectionView.indexPath(for: $0) })
        // 或者只刷新选中的和之前选中的
        // 这里最简单的方式是刷新全部，或者遍历可见 cell 更新状态
        
        for visibleItem in collectionView.visibleItems() {
            if let listingItem = visibleItem as? ListingCollectionViewItem {
                // 强制更新状态
                listingItem.isSelected = collectionView.selectionIndexPaths.contains(collectionView.indexPath(for: visibleItem)!)
            }
        }
    }
    
    func collectionView(_ collectionView: NSCollectionView, didDeselectItemsAt indexPaths: Set<IndexPath>) {
        // 刷新取消选中的 Cell
        for indexPath in indexPaths {
            if let item = collectionView.item(at: indexPath) as? ListingCollectionViewItem {
                item.isSelected = false
            }
        }
    }
}
