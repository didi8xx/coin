import Foundation

// MARK: - 第一部分：时间序列数据模型
/// 用于 Swift Charts 渲染的原子数据点
struct PricePoint: Identifiable, Codable {
    let id: UUID
    let price: Double
    let timestamp: Date
    
    // 自定义构造函数，因为 API 不会返回 UUID，我们需要在创建时生成
    init(price: Double, timestamp: Date) {
        self.id = UUID()
        self.price = price
        self.timestamp = timestamp
    }
}

// MARK: - 第二部分：币种主模型
/// 适配 Gate.io 接口的币种数据模型
struct Coin: Codable, Identifiable {
    
    // 1. Identifiable 协议实现：让 UI 框架通过交易对识别每一行
    var id: String { currencyPair }
    
    // 2. CodingKeys：将 API 的蛇形命名 (snake_case) 映射为 Swift 的小驼峰 (camelCase)
    enum CodingKeys: String, CodingKey {
        case currencyPair = "currency_pair"
        case last
        case changePercentage = "change_percentage"
    }

    // 原始 API 数据字段
    let currencyPair: String      // 对应 "currency_pair"
    let last: String              // 最新成交价（字符串）
    let changePercentage: String  // 24h 涨跌幅（字符串）

    // 3. 核心扩展：图表历史记录（Optional）
    // 初始解析列表时为 nil，仅在进入详情页通过 fetchHistory 填充 [cite: 2026-02-24]
    var history: [PricePoint]?

    // MARK: - 计算属性 (View 层直接使用)
    
    /// 去掉后缀的币种名称（如 "BTC"）
    var name: String {
        currencyPair.replacingOccurrences(of: "_USDT", with: "")
    }

    /// 价格数值转换
    var currentPrice: Double {
        Double(last) ?? 0.0
    }

    /// 涨跌幅数值转换
    var priceChange: Double {
        Double(changePercentage) ?? 0.0
    }
}