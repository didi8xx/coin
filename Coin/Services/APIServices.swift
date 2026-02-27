import Foundation

/// 网络服务层 (Service Layer)
/// 负责处理所有与外部服务器的通信，并将原始数据转换为模型对象
class APIService {
    
    // MARK: - 单例配置
    
    /// APIService 的全局唯一实例
    /// 使用单例模式可以避免重复创建网络连接，节省资源
    static let shared = APIService()
    
    /// 私有化初始化方法
    /// 强制只能通过 APIService.shared 访问，防止外部误创多个“收发室”
    private init() {}
    
    // MARK: - API 方法
    
    /// 从 Gate.io 异步获取最新的市场行情
    /// - Returns: 经过过滤和排序后的 [Coin] 模型数组
    /// - Throws: 网络超时、URL 错误或 JSON 解析失败时抛出异常
    func fetchMarketData() async throws -> [Coin] {
        // 1. 定义 API 地址 (Gate.io 现货行情接口)
        let urlString = "https://api.gateio.ws/api/v4/spot/tickers"
        
        // 2. 验证并构造 URL 对象
        guard let url = URL(string: urlString) else {
            throw URLError(.badURL)
        }
        
        // 3. 发起异步网络请求
        // (data, _) 使用了元组解构，其中 _ 忽略了不需要的 HTTP 响应头信息
        let (data, _) = try await URLSession.shared.data(from: url)
        
        // 4. 【调试用】打印收到的原始 JSON 文本
        // 仅在开发阶段开启，方便观察数据结构是否发生变化
        if let jsonString = String(data: data, encoding: .utf8) {
            print("DEBUG: 收到原始数据 (前 500 字符): \(jsonString.prefix(500))...")
        }
        
        // 5. 将二进制数据解码为 Swift 模型
        // JSONDecoder 会根据 Coin 模型中的 CodingKeys 自动完成匹配
        let allTickers = try JSONDecoder().decode([Coin].self, from: data)
        
        // 6. 数据精炼处理
        return allTickers
            .filter { $0.currency_pair.hasSuffix("_USDT") } // 仅保留 USDT 交易区的币种
            .sorted { $0.currentPrice > $1.currentPrice }  // 按照当前价格从高到低排序（土豪榜）
            .prefix(20)                                    // 仅展示前 20 名，提升列表加载性能
            .map { $0 }                                     // 转换为数组返回
    }
}
