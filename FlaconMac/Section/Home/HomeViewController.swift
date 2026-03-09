import Cocoa
import SnapKit

class HomeViewController: NSViewController {
    
    override func loadView() {
        self.view = NSView()
        self.view.wantsLayer = true
        self.view.layer?.backgroundColor = NSColor.windowBackgroundColor.cgColor
        
        setupUI()
    }
    
    private func setupUI() {
        let headerLabel = NSTextField(labelWithString: "运营概览")
        headerLabel.font = .systemFont(ofSize: 24, weight: .bold)
        self.view.addSubview(headerLabel)
        
        // 网格容器 (使用 StackView 模拟)
        let mainStack = NSStackView()
        mainStack.orientation = .vertical
        mainStack.spacing = 20
        mainStack.alignment = .leading
        self.view.addSubview(mainStack)
        
        // 第一行卡片
        let row1 = NSStackView()
        row1.orientation = .horizontal
        row1.spacing = 20
        row1.distribution = .fillEqually
        
        let salesCard = createStatCard(title: "今日销量", value: "$4,280", trend: "+12.5%", icon: "cart.fill", color: .systemBlue)
        let ordersCard = createStatCard(title: "订单总数", value: "156", trend: "+8.2%", icon: "box.truck.fill", color: .systemOrange)
        let cvrCard = createStatCard(title: "转化率 (CVR)", value: "18.4%", trend: "-1.2%", icon: "percent", color: .systemGreen)
        
        row1.addArrangedSubview(salesCard)
        row1.addArrangedSubview(ordersCard)
        row1.addArrangedSubview(cvrCard)
        
        // 第二行卡片
        let row2 = NSStackView()
        row2.orientation = .horizontal
        row2.spacing = 20
        row2.distribution = .fillEqually
        
        let acosCard = createStatCard(title: "广告 ACOS", value: "24.5%", trend: "-2.1%", icon: "target", color: .systemRed)
        let roasCard = createStatCard(title: "广告 ROAS", value: "4.08", trend: "+0.3", icon: "arrow.up.right.circle.fill", color: .systemPurple)
        let profitCard = createStatCard(title: "预估净利", value: "$1,120", trend: "+15.0%", icon: "dollarsign.circle.fill", color: .systemTeal)
        
        row2.addArrangedSubview(acosCard)
        row2.addArrangedSubview(roasCard)
        row2.addArrangedSubview(profitCard)
        
        mainStack.addArrangedSubview(row1)
        mainStack.addArrangedSubview(row2)
        
        headerLabel.snp.makeConstraints { make in
            make.top.equalToSuperview().offset(32)
            make.leading.equalToSuperview().offset(32)
        }
        
        mainStack.snp.makeConstraints { make in
            make.top.equalTo(headerLabel.snp.bottom).offset(24)
            make.leading.equalToSuperview().offset(32)
            make.trailing.equalToSuperview().offset(-32)
        }
        
        row1.snp.makeConstraints { make in
            make.width.equalToSuperview()
        }
        
        row2.snp.makeConstraints { make in
            make.width.equalToSuperview()
        }
    }
    
    private func createStatCard(title: String, value: String, trend: String, icon: String, color: NSColor) -> NSView {
        let card = NSView()
        card.wantsLayer = true
        card.layer?.backgroundColor = NSColor.controlBackgroundColor.cgColor
        card.layer?.cornerRadius = 12
        card.layer?.borderWidth = 1
        card.layer?.borderColor = NSColor.separatorColor.cgColor
        
        card.snp.makeConstraints { make in
            make.height.equalTo(120)
        }
        
        // 图标背景
        let iconBg = NSView()
        iconBg.wantsLayer = true
        iconBg.layer?.backgroundColor = color.withAlphaComponent(0.1).cgColor
        iconBg.layer?.cornerRadius = 8
        card.addSubview(iconBg)
        
        let iconView = NSImageView()
        iconView.image = NSImage(systemSymbolName: icon, accessibilityDescription: title)
        iconView.contentTintColor = color
        iconView.symbolConfiguration = NSImage.SymbolConfiguration(pointSize: 18, weight: .semibold)
        iconBg.addSubview(iconView)
        
        let titleLabel = NSTextField(labelWithString: title)
        titleLabel.font = .systemFont(ofSize: 13, weight: .medium)
        titleLabel.textColor = .secondaryLabelColor
        card.addSubview(titleLabel)
        
        let valueLabel = NSTextField(labelWithString: value)
        valueLabel.font = .systemFont(ofSize: 22, weight: .bold)
        valueLabel.textColor = .labelColor
        card.addSubview(valueLabel)
        
        let trendLabel = NSTextField(labelWithString: trend)
        trendLabel.font = .systemFont(ofSize: 12, weight: .semibold)
        trendLabel.textColor = trend.contains("+") ? .systemGreen : .systemRed
        card.addSubview(trendLabel)
        
        iconBg.snp.makeConstraints { make in
            make.top.equalToSuperview().offset(16)
            make.leading.equalToSuperview().offset(16)
            make.width.height.equalTo(36)
        }
        
        iconView.snp.makeConstraints { make in
            make.center.equalToSuperview()
        }
        
        titleLabel.snp.makeConstraints { make in
            make.top.equalToSuperview().offset(18)
            make.leading.equalTo(iconBg.snp.trailing).offset(12)
        }
        
        valueLabel.snp.makeConstraints { make in
            make.top.equalTo(iconBg.snp.bottom).offset(12)
            make.leading.equalToSuperview().offset(16)
        }
        
        trendLabel.snp.makeConstraints { make in
            make.centerY.equalTo(valueLabel)
            make.trailing.equalToSuperview().offset(-16)
        }
        
        return card
    }
}
