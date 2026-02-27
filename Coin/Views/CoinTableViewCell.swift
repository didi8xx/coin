import UIKit

/// UIKit 版的币种列表行 (Cell)
/// 负责展示单个币种的具体行情信息（名称、价格等）
class CoinTableViewCell: UITableViewCell {
    
    // MARK: - 静态标识符
    
    /// 单元格复用标识符
    static let identifier = "CoinTableViewCell"
    
    // MARK: - UI 控件
    
    /// 容器视图：作为卡片背景，实现圆角和阴影效果
    private let containerView = UIView()
    
    /// 币种名称 Label (如: BTC)
    private let nameLabel = UILabel()
    
    /// 当前价格 Label
    private let priceLabel = UILabel()
    
    // MARK: - 初始化
    
    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        setupUI() // 初始化 UI 布局
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    // MARK: - UI 设置
    
    /// 初始化并配置子控件
    private func setupUI() {
        // 1. 配置 Cell 本身
        backgroundColor = .clear // 背景透明，使用容器视图作为背景
        selectionStyle = .none   // 取消选中时的灰色高亮效果
        
        // 2. 配置容器卡片 (深灰色圆角矩形)
        containerView.backgroundColor = UIColor(white: 0.15, alpha: 1.0)
        containerView.layer.cornerRadius = 12 // 设置圆角
        contentView.addSubview(containerView)
        
        // 3. 配置名称 Label
        nameLabel.font = .preferredFont(forTextStyle: .headline)
        nameLabel.textColor = .white
        containerView.addSubview(nameLabel)
        
        // 4. 配置价格 Label
        // 使用等宽数字字体 (Monospaced Digit)，防止价格变动时数字抖动
        priceLabel.font = .monospacedDigitSystemFont(ofSize: 16, weight: .bold)
        priceLabel.textColor = .white
        containerView.addSubview(priceLabel)
        
        // 5. 配置 Auto Layout 约束
        containerView.translatesAutoresizingMaskIntoConstraints = false
        nameLabel.translatesAutoresizingMaskIntoConstraints = false
        priceLabel.translatesAutoresizingMaskIntoConstraints = false
        
        NSLayoutConstraint.activate([
            // 容器视图约束：四周留出边距，形成卡片感
            containerView.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 8),
            containerView.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -8),
            containerView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            containerView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            
            // 名称 Label：居中左对齐
            nameLabel.centerYAnchor.constraint(equalTo: containerView.centerYAnchor),
            nameLabel.leadingAnchor.constraint(equalTo: containerView.leadingAnchor, constant: 16),
            
            // 价格 Label：居中右对齐
            priceLabel.centerYAnchor.constraint(equalTo: containerView.centerYAnchor),
            priceLabel.trailingAnchor.constraint(equalTo: containerView.trailingAnchor, constant: -16)
        ])
    }
    
    // MARK: - 数据配置
    
    /// 使用 Coin 模型更新 Cell 界面
    /// - Parameter coin: 币种模型数据
    func configure(with coin: Coin) {
        nameLabel.text = coin.name
        // 格式化价格，保留两位小数
        priceLabel.text = "$\(String(format: "%.2f", coin.currentPrice))"
    }
}

import SwiftUI

// 预览单个 Cell 的效果
#Preview {
    // 创建一个容器视图来承载 Cell，模拟 TableView 的环境
    let cell = CoinTableViewCell(style: .default, reuseIdentifier: CoinTableViewCell.identifier)
    let mockCoin = Coin(currency_pair: "BTC_USDT", last: "65000.00", change_percentage: "2.5")
    cell.configure(with: mockCoin)
    
    // 返回一个固定高度的视图进行预览
    return UIViewRepresentableContainer(view: cell.contentView)
        .frame(height: 90)
        .background(Color.black)
}

/// 辅助容器：将 UIView 包装成 SwiftUI View 供预览使用
struct UIViewRepresentableContainer: UIViewRepresentable {
    let view: UIView
    func makeUIView(context: Context) -> UIView { view }
    func updateUIView(_ uiView: UIView, context: Context) {}
}
