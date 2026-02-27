import UIKit
import SwiftUI
import Charts // 导入官方 Charts 框架

/// 支持动态展开和图表显示的币种 Cell
class CoinTableViewCell: UITableViewCell {
    
    static let identifier = "CoinTableViewCell"
    
    // MARK: - UI 控件
    
    private let containerView = UIView() // 卡片背景
    private let nameLabel = UILabel()    // 币种名称
    private let priceLabel = UILabel()   // 当前价格
    
    /// 展开状态指示器 (V 字图标)
    private let chevronImageView = UIImageView()
    
    /// 图表容器：用于承载 SwiftUI 的图表
    private let chartContainer = UIView()
    
    /// 图表的高度约束，用于动态控制展开/折叠
    private var chartHeightConstraint: NSLayoutConstraint?
    
    /// SwiftUI 图表的宿主控制器
    private var chartHost: UIHostingController<CoinChartView>?

    // MARK: - 初始化
    
    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        setupUI()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    // MARK: - UI 布局设置
    
    private func setupUI() {
        backgroundColor = .clear
        selectionStyle = .none
        
        // 1. 配置卡片背景
        containerView.backgroundColor = UIColor(white: 0.15, alpha: 1.0)
        containerView.layer.cornerRadius = 12
        contentView.addSubview(containerView)
        
        // 2. 配置基础 Label
        nameLabel.font = .preferredFont(forTextStyle: .headline)
        nameLabel.textColor = .white
        containerView.addSubview(nameLabel)
        
        priceLabel.font = .monospacedDigitSystemFont(ofSize: 16, weight: .bold)
        priceLabel.textColor = .white
        containerView.addSubview(priceLabel)
        
        // 3. 配置展开指示器
        chevronImageView.image = UIImage(systemName: "chevron.down")
        chevronImageView.tintColor = .gray
        chevronImageView.contentMode = .scaleAspectFit
        containerView.addSubview(chevronImageView)
        
        // 4. 配置图表容器
        chartContainer.clipsToBounds = true
        containerView.addSubview(chartContainer)
        
        [containerView, nameLabel, priceLabel, chevronImageView, chartContainer].forEach {
            $0.translatesAutoresizingMaskIntoConstraints = false
        }
        
        // 5. 设置约束 (这是实现动态高度的关键)
        let bottomConstraint = chartContainer.bottomAnchor.constraint(equalTo: containerView.bottomAnchor, constant: -16)
        // 降低优先级，防止在折叠时与高度约束冲突
        bottomConstraint.priority = .defaultHigh
        
        let heightConstraint = chartContainer.heightAnchor.constraint(equalToConstant: 0)
        self.chartHeightConstraint = heightConstraint

        NSLayoutConstraint.activate([
            containerView.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 8),
            containerView.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -8),
            containerView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            containerView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            
            // 顶部基本信息
            nameLabel.topAnchor.constraint(equalTo: containerView.topAnchor, constant: 16),
            nameLabel.leadingAnchor.constraint(equalTo: containerView.leadingAnchor, constant: 16),
            
            // 指示器放在名称左边
            chevronImageView.centerYAnchor.constraint(equalTo: nameLabel.centerYAnchor),
            chevronImageView.leadingAnchor.constraint(equalTo: containerView.leadingAnchor, constant: 12),
            chevronImageView.widthAnchor.constraint(equalToConstant: 14),
            
            // 修改名称 Label 的 Leading 约束，让出指示器的位置
            nameLabel.leadingAnchor.constraint(equalTo: chevronImageView.trailingAnchor, constant: 8),
            nameLabel.trailingAnchor.constraint(lessThanOrEqualTo: priceLabel.leadingAnchor, constant: -8),
            
            priceLabel.centerYAnchor.constraint(equalTo: nameLabel.centerYAnchor),
            priceLabel.trailingAnchor.constraint(equalTo: containerView.trailingAnchor, constant: -16),
            
            // 图表容器位于文字下方
            chartContainer.topAnchor.constraint(equalTo: nameLabel.bottomAnchor, constant: 12),
            chartContainer.leadingAnchor.constraint(equalTo: containerView.leadingAnchor, constant: 16),
            chartContainer.trailingAnchor.constraint(equalTo: containerView.trailingAnchor, constant: -16),
            bottomConstraint,
            heightConstraint
        ])
    }
    
    // MARK: - 数据绑定与状态控制
    
    /// 配置 Cell 状态
    /// - Parameters:
    ///   - coin: 币种模型
    ///   - isExpanded: 是否展开
    func configure(with coin: Coin, isExpanded: Bool) {
        nameLabel.text = coin.name
        priceLabel.text = "$\(String(format: "%.2f", coin.currentPrice))"
        
        // 更新指示器旋转角度
        let angle = isExpanded ? CGFloat.pi : 0
        UIView.animate(withDuration: 0.3) {
            self.chevronImageView.transform = CGAffineTransform(rotationAngle: angle)
        }
        
        // 展开且有历史数据时，嵌入图表
        if isExpanded, let history = coin.history {
            chartContainer.isHidden = false
            chartHeightConstraint?.constant = 150 // 设置展开高度
            embedChart(with: history)
        } else {
            chartContainer.isHidden = true
            chartHeightConstraint?.constant = 0   // 折叠高度
            removeChart() // 性能优化：关闭时卸载宿主
        }
    }
    
    private func embedChart(with history: [PricePoint]) {
        if let host = chartHost {
            host.rootView = CoinChartView(history: history)
            return
        }
        
        let host = UIHostingController(rootView: CoinChartView(history: history))
        host.view.backgroundColor = .clear
        chartContainer.addSubview(host.view)
        
        host.view.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            host.view.topAnchor.constraint(equalTo: chartContainer.topAnchor),
            host.view.bottomAnchor.constraint(equalTo: chartContainer.bottomAnchor),
            host.view.leadingAnchor.constraint(equalTo: chartContainer.leadingAnchor),
            host.view.trailingAnchor.constraint(equalTo: chartContainer.trailingAnchor)
        ])
        self.chartHost = host
    }
    
    private func removeChart() {
        chartHost?.view.removeFromSuperview()
        chartHost = nil
    }
}

// MARK: - SwiftUI 预览支持

#Preview("1. 收起状态") {
    let cell = CoinTableViewCell(style: .default, reuseIdentifier: "Cell")
    let mockCoin = Coin(currencyPair: "BTC_USDT", last: "65000", changePercentage: "2.5", history: nil)
    cell.configure(with: mockCoin, isExpanded: false)
    
    // 强制指定高度为 90，显式返回 View 类型
    return UIViewRepresentableContainer(view: cell.contentView)
        .frame(height: 90)
        .background(Color.black)
}

#Preview("2. 展开状态 (带图表)") {
    let cell = CoinTableViewCell(style: .default, reuseIdentifier: "Cell")
    
    // 构造模拟历史点
    let mockHistory = [
        PricePoint(price: 64000, timestamp: Date().addingTimeInterval(-3600)),
        PricePoint(price: 66000, timestamp: Date().addingTimeInterval(-1800)),
        PricePoint(price: 65000, timestamp: Date())
    ]
    let mockCoin = Coin(currencyPair: "BTC_USDT", last: "65000", changePercentage: "2.5", history: mockHistory)
    
    // 设置为展开状态
    cell.configure(with: mockCoin, isExpanded: true)
    
    // 展开状态预览高度设为 260，显式返回 View 类型
    return UIViewRepresentableContainer(view: cell.contentView)
        .frame(height: 260)
        .background(Color.black)
}

// 预览桥接辅助类
struct UIViewRepresentableContainer: UIViewRepresentable {
    let view: UIView
    func makeUIView(context: Context) -> UIView { view }
    func updateUIView(_ uiView: UIView, context: Context) {}
}