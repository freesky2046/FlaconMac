import Cocoa
import SnapKit

struct AmazonSkill {
    let name: String
    let description: String
    let icon: String
    let color: NSColor
}

// 自定义 View，重写 isFlipped 以确保内容从顶部开始排列
private class FlippedView: NSTableView {
    override var isFlipped: Bool {
        return true
    }
}

class OtherViewController: NSViewController {
    
    private var tableView: FlippedView!
    private var scrollView: NSScrollView!
    
    private let skills: [AmazonSkill] = [
        AmazonSkill(name: "选品调研", description: "市场容量分析、竞品差异化寻找、供应链评估", icon: "magnifyingglass.circle.fill", color: .systemBlue),
        AmazonSkill(name: "物流仓储", description: "FBA 发货计划、头程物流成本控制、库存周转监控", icon: "shippingbox.fill", color: .systemOrange),
        AmazonSkill(name: "合规安全", description: "品牌备案、二审申诉、类目审核、合规性认证", icon: "shield.checkered", color: .systemGreen),
        AmazonSkill(name: "财务结算", description: "回款周期核算、利润报表分析、汇率损耗管理", icon: "dollarsign.circle.fill", color: .systemRed),
        AmazonSkill(name: "站外引流", description: "Facebook/TikTok 红人对接、Deal 站发帖投放", icon: "megaphone.fill", color: .systemPurple),
        AmazonSkill(name: "客户服务", description: "邮件回复技巧、Review/Feedback 处理、退款纠纷解决", icon: "person.2.fill", color: .systemTeal)
    ]
    
    override func loadView() {
        self.view = NSView()
        self.view.wantsLayer = true
        self.view.layer?.backgroundColor = NSColor.windowBackgroundColor.cgColor
        
        setupUI()
    }
    
    private func setupUI() {
        let headerLabel = NSTextField(labelWithString: "亚马逊运营技能表")
        headerLabel.font = .systemFont(ofSize: 22, weight: .bold)
        self.view.addSubview(headerLabel)
        
        scrollView = NSScrollView()
        scrollView.hasVerticalScroller = true
        scrollView.drawsBackground = false
        scrollView.borderType = .noBorder
        self.view.addSubview(scrollView)
        
        tableView = FlippedView()
        tableView.headerView = nil
        tableView.backgroundColor = .clear
        tableView.selectionHighlightStyle = .regular
        tableView.intercellSpacing = NSSize(width: 0, height: 16)
        
        let column = NSTableColumn(identifier: NSUserInterfaceItemIdentifier("AmazonSkillColumn"))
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

extension OtherViewController: NSTableViewDataSource, NSTableViewDelegate {
    func numberOfRows(in tableView: NSTableView) -> Int {
        return skills.count
    }
    
    func tableView(_ tableView: NSTableView, viewFor tableColumn: NSTableColumn?, row: Int) -> NSView? {
        let skill = skills[row]
        let identifier = NSUserInterfaceItemIdentifier("AmazonSkillCell")
        
        var cell = tableView.makeView(withIdentifier: identifier, owner: self)
        if cell == nil {
            cell = NSView()
            cell?.identifier = identifier
        } else {
            cell?.subviews.forEach { $0.removeFromSuperview() }
        }
        
        guard let container = cell else { return nil }
        
        let cardView = NSView()
        cardView.wantsLayer = true
        cardView.layer?.backgroundColor = NSColor.controlBackgroundColor.cgColor
        cardView.layer?.cornerRadius = 12
        cardView.layer?.borderWidth = 1
        cardView.layer?.borderColor = NSColor.separatorColor.cgColor
        container.addSubview(cardView)
        
        let iconBg = NSView()
        iconBg.wantsLayer = true
        iconBg.layer?.backgroundColor = skill.color.withAlphaComponent(0.1).cgColor
        iconBg.layer?.cornerRadius = 10
        cardView.addSubview(iconBg)
        
        let iconView = NSImageView()
        iconView.image = NSImage(systemSymbolName: skill.icon, accessibilityDescription: skill.name)
        iconView.contentTintColor = skill.color
        iconView.symbolConfiguration = NSImage.SymbolConfiguration(pointSize: 18, weight: .bold)
        iconBg.addSubview(iconView)
        
        let nameLabel = NSTextField(labelWithString: skill.name)
        nameLabel.font = .systemFont(ofSize: 15, weight: .bold)
        cardView.addSubview(nameLabel)
        
        let descLabel = NSTextField(labelWithString: skill.description)
        descLabel.font = .systemFont(ofSize: 12)
        descLabel.textColor = .secondaryLabelColor
        descLabel.lineBreakMode = .byWordWrapping
        descLabel.maximumNumberOfLines = 2
        cardView.addSubview(descLabel)
        
        cardView.snp.makeConstraints { make in
            make.top.bottom.equalToSuperview()
            make.leading.equalToSuperview().offset(12)
            make.trailing.equalToSuperview().offset(-12)
        }
        
        iconBg.snp.makeConstraints { make in
            make.leading.equalToSuperview().offset(16)
            make.centerY.equalToSuperview()
            make.width.height.equalTo(44)
        }
        
        iconView.snp.makeConstraints { make in
            make.center.equalToSuperview()
        }
        
        nameLabel.snp.makeConstraints { make in
            make.leading.equalTo(iconBg.snp.trailing).offset(16)
            make.top.equalToSuperview().offset(14)
            make.trailing.equalToSuperview().offset(-16)
        }
        
        descLabel.snp.makeConstraints { make in
            make.leading.equalTo(nameLabel)
            make.top.equalTo(nameLabel.snp.bottom).offset(4)
            make.trailing.equalToSuperview().offset(-16)
        }
        
        return container
    }
    
    func tableView(_ tableView: NSTableView, heightOfRow row: Int) -> CGFloat {
        return 80
    }
    
    func tableViewSelectionDidChange(_ notification: Notification) {
        let row = tableView.selectedRow
        guard row >= 0 else { return }
        
        let skill = skills[row]
        if skill.name == "选品调研" {
            let detailVC = ProductResearchLearningViewController()
            self.navigationController?.pushViewController(detailVC, animated: true)
        }
        
        // 取消选中状态，以便下次还能触发点击
        tableView.deselectRow(row)
    }
}
