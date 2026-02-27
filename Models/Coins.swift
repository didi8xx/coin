import Foundation

/// 适配 Gate.io 接口的币种数据模型
/// 遵循 Codable 协议以便进行 JSON 编解码，遵循 Identifiable 协议以便在 SwiftUI 列表中唯一标识
struct Coin: Codable, Identifiable {
    /// 计算属性：使用 currency_pair 作为唯一标识符 id
    /// 这是 Identifiable 协议的要求，确保 List 或 ForEach 能正确识别每一行
    var id: String { currency_pair }
//     从 gate.io 收到的 JSON 数据示例
//   {
//     "currency_pair": "CORL_USDT",
//     "last": "0.00115",
//     "lowest_ask": "0.001154",
//     "highest_bid": "0.00115",
//     "change_percentage": "2.58",
//     "base_volume": "9641823.7",
//     "quote_volume": "10750.9080206",
//     "high_24h": "0.001154",
//     "low_24h": "0.001079"
//   },
//   {
//     "currency_pair": "SOIL_USDT",
//     "last": "0.10204",
//     "lowest_ask": "0.10226",
//     "highest_bid": "0.10204",
//     "change_percentage": "4.26",
//     "base_volume": "101576",
//     "quote_volume": "10147.93101",
//     "high_24h": "0.1084",
//     "low_24h": "0.09379"
//   },

    /// 交易对名称，例如 "BTC_USDT"
    /// 对应 JSON 中的 "currency_pair" 字段
    let currency_pair: String
    
    /// 最新成交价（字符串格式）
    /// 对应 JSON 中的 "last" 字段，因为 API 可能返回高精度字符串，所以先接收为 String
    let last: String
    
    /// 24小时涨跌幅百分比（字符串格式）
    /// 对应 JSON 中的 "change_percentage" 字段
    let change_percentage: String

    // MARK: - 计算属性 (用于 View 层展示)
    
    /// 提取币种名称
    /// 逻辑：将交易对字符串中的 "_USDT" 后缀移除，只保留币种本身名称（如 "BTC"）
    var name: String {
        currency_pair.replacingOccurrences(of: "_USDT", with: "")
    }

    /// 将价格字符串转换为 Double 类型
    /// 如果转换失败（例如字符串为空或格式错误），则默认为 0.0
    var currentPrice: Double {
        Double(last) ?? 0.0
    }

    /// 将涨跌幅字符串转换为 Double 类型
    /// 用于数值比较和颜色判断（如涨为绿，跌为红）
    var priceChange: Double {
        Double(change_percentage) ?? 0.0
    }
}
