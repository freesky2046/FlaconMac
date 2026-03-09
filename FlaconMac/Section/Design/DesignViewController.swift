import Cocoa
import SnapKit

struct SkillItem {
    let category: String
    let name: String
    let level: Double // 0.0 to 1.0
    let iconName: String
    let color: NSColor
}

class DesignViewController: NSViewController {
    
    private var tableView: NSTableView!
    private var scrollView: NSScrollView!
    
    private let skills: [SkillItem] = [
        SkillItem(category: "视觉设计", name: "PS 产品精修", level: 0.85, iconName: "wand.and.stars", color: .systemBlue),
        SkillItem(category: "视觉设计", name: "C4D 建模渲染", level: 0.60, iconName: "cube.fill", color: .systemBlue),
        SkillItem(category: "视觉设计", name: "A+ 页面品牌故事", level: 0.70, iconName: "book.closed.fill", color: .systemPink),
        SkillItem(category: "视频制作", name: "产品主图视频剪辑", level: 0.55, iconName: "video.fill", color: .systemRed)
    ]
    
    override func loadView() {
        self.view = NSView()
        self.view.wantsLayer = true
        self.view.layer?.backgroundColor = NSColor.windowBackgroundColor.cgColor
        
        setupUI()
    }
    
    private func setupUI() {
        let headerLabel = NSTextField(labelWithString: "视觉设计技能树")
        headerLabel.font = .systemFont(ofSize: 22, weight: .bold)
        self.view.addSubview(headerLabel)
        
        scrollView = NSScrollView()
        scrollView.hasVerticalScroller = true
        scrollView.drawsBackground = false
        scrollView.borderType = .noBorder
        self.view.addSubview(scrollView)
        
        tableView = NSTableView()
        tableView.headerView = nil
        tableView.backgroundColor = .clear
        tableView.selectionHighlightStyle = .none
        tableView.intercellSpacing = NSSize(width: 0, height: 16)
        
        let column = NSTableColumn(identifier: NSUserInterfaceItemIdentifier("SkillColumn"))
        tableView.addTableColumn(column)
        
        tableView.delegate = self
        tableView.dataSource = self
        
        scrollView.documentView = tableView
        
        headerLabel.snp.makeConstraints { make in
            make.top.equalToSuperview().offset(24)
            make.leading.equalToSuperview().offset(32)
        }
        
        scrollView.snp.makeConstraints { make in
            make.top.equalTo(headerLabel.snp.bottom).offset(16)
            make.leading.equalToSuperview().offset(20)
            make.trailing.equalToSuperview().offset(-20)
            make.bottom.equalToSuperview().offset(-20)
        }
    }
}

extension DesignViewController: NSTableViewDataSource, NSTableViewDelegate {
    func numberOfRows(in tableView: NSTableView) -> Int {
        return skills.count
    }
    
    func tableView(_ tableView: NSTableView, viewFor tableColumn: NSTableColumn?, row: Int) -> NSView? {
        let skill = skills[row]
        let identifier = NSUserInterfaceItemIdentifier("SkillCell")
        
        var cell = tableView.makeView(withIdentifier: identifier, owner: self)
        if cell == nil {
            cell = NSView()
            cell?.identifier = identifier
        } else {
            cell?.subviews.forEach { $0.removeFromSuperview() }
        }
        
        guard let container = cell else { return nil }
        
        // 技能卡片背景
        let cardView = NSView()
        cardView.wantsLayer = true
        cardView.layer?.backgroundColor = NSColor.controlBackgroundColor.cgColor
        cardView.layer?.cornerRadius = 12
        cardView.layer?.borderWidth = 1
        cardView.layer?.borderColor = NSColor.separatorColor.cgColor
        container.addSubview(cardView)
        
        // 图标容器
        let iconBg = NSView()
        iconBg.wantsLayer = true
        iconBg.layer?.backgroundColor = skill.color.withAlphaComponent(0.1).cgColor
        iconBg.layer?.cornerRadius = 8
        cardView.addSubview(iconBg)
        
        let iconView = NSImageView()
        iconView.image = NSImage(systemSymbolName: skill.iconName, accessibilityDescription: skill.name)
        iconView.contentTintColor = skill.color
        iconView.symbolConfiguration = NSImage.SymbolConfiguration(pointSize: 16, weight: .semibold)
        iconBg.addSubview(iconView)
        
        // 文本堆栈
        let textStack = NSStackView()
        textStack.orientation = .vertical
        textStack.alignment = .leading
        textStack.spacing = 2
        cardView.addSubview(textStack)
        
        let categoryLabel = NSTextField(labelWithString: skill.category)
        categoryLabel.font = .systemFont(ofSize: 10, weight: .bold)
        categoryLabel.textColor = skill.color
        
        let nameLabel = NSTextField(labelWithString: skill.name)
        nameLabel.font = .systemFont(ofSize: 14, weight: .semibold)
        
        textStack.addArrangedSubview(categoryLabel)
        textStack.addArrangedSubview(nameLabel)
        
        // 进度条背景
        let progressBg = NSView()
        progressBg.wantsLayer = true
        progressBg.layer?.backgroundColor = NSColor.quaternaryLabelColor.cgColor
        progressBg.layer?.cornerRadius = 3
        cardView.addSubview(progressBg)
        
        // 进度条填充
        let progressFill = NSView()
        progressFill.wantsLayer = true
        progressFill.layer?.backgroundColor = skill.color.cgColor
        progressFill.layer?.cornerRadius = 3
        progressBg.addSubview(progressFill)
        
        // 百分比
        let percentLabel = NSTextField(labelWithString: "\(Int(skill.level * 100))%")
        percentLabel.font = .monospacedDigitSystemFont(ofSize: 11, weight: .medium)
        percentLabel.textColor = .secondaryLabelColor
        cardView.addSubview(percentLabel)
        
        cardView.snp.makeConstraints { make in
            make.top.bottom.equalToSuperview()
            make.leading.equalToSuperview().offset(12)
            make.trailing.equalToSuperview().offset(-12)
        }
        
        iconBg.snp.makeConstraints { make in
            make.leading.equalToSuperview().offset(16)
            make.centerY.equalToSuperview()
            make.width.height.equalTo(32)
        }
        
        iconView.snp.makeConstraints { make in
            make.center.equalToSuperview()
        }
        
        textStack.snp.makeConstraints { make in
            make.leading.equalTo(iconBg.snp.trailing).offset(16)
            make.centerY.equalToSuperview()
            make.width.equalTo(140)
        }
        
        progressBg.snp.makeConstraints { make in
            make.leading.equalTo(textStack.snp.trailing).offset(20)
            make.trailing.equalTo(percentLabel.snp.leading).offset(-12)
            make.centerY.equalToSuperview()
            make.height.equalTo(6)
        }
        
        progressFill.snp.makeConstraints { make in
            make.leading.top.bottom.equalToSuperview()
            make.width.equalToSuperview().multipliedBy(skill.level)
        }
        
        percentLabel.snp.makeConstraints { make in
            make.trailing.equalToSuperview().offset(-16)
            make.centerY.equalToSuperview()
            make.width.equalTo(35)
        }
        
        return container
    }
    
    func tableView(_ tableView: NSTableView, heightOfRow row: Int) -> CGFloat {
        return 72
    }
}
