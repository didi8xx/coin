import Foundation

/// 网络服务层：专注于从 Gate.io 获取原始行情数据
/// 遵循“哑管道”原则，不包含任何过滤、排序或截断等业务逻辑 [cite: 2026-02-24]
class APIService {
    /// 全局单例
    static let shared = APIService()
    
    /// 自定义会话：设置 15 秒超时，防止无限转圈
    private let session: URLSession = {
        let config = URLSessionConfiguration.default
        config.timeoutIntervalForRequest = 15
        return URLSession(configuration: config)
    }()
    
    private init() {}

    // MARK: - 获取全量行情数据
    
    /// 异步获取 Gate.io 的全量币种行情
    /// - Returns: 未经任何处理的原始 [Coin] 数组 [cite: 2026-02-24]
    func fetchAllTickers() async throws -> [Coin] {
        let urlString = "https://api.gateio.ws/api/v4/spot/tickers"
        guard let url = URL(string: urlString) else {
            throw URLError(.badURL)
        }

        // 1. 发起网络请求并挂起等待数据返回
        let (data, response) = try await session.data(from: url)
        
        // 检查 HTTP 状态码
        if let httpResponse = response as? HTTPURLResponse, httpResponse.statusCode != 200 {
            print("⚠️ API 响应异常，状态码: \(httpResponse.statusCode)")
            throw URLError(.badServerResponse)
        }
        
        // 2. 将 JSON 解析为 Coin 结构体数组
        do {
            let allTickers = try JSONDecoder().decode([Coin].self, from: data)
            return allTickers
        } catch {
            print("❌ JSON 解析失败: \(error)")
            throw error
        }
    }

    // MARK: - 获取 K 线历史数据
    
    /// 异步获取特定币种的历史 K 线数据
    /// - Parameter currencyPair: 交易对名称，如 "BTC_USDT" [cite: 2026-02-24]
    /// - Returns: 解析后的 [PricePoint] 数组 [cite: 2026-02-24]
    func fetchHistory(for currencyPair: String) async throws -> [PricePoint] {
        // limit=100 仅作为 API 的基础参数配置，而非业务端的截断 [cite: 2026-02-24]
        let urlString = "https://api.gateio.ws/api/v4/spot/candlesticks?currency_pair=\(currencyPair)&limit=100"
        guard let url = URL(string: urlString) else {
            throw URLError(.badURL)
        }

        let (data, _) = try await session.data(from: url)
        
        // Gate.io 返回的是 [[String]] 嵌套数组格式 [cite: 2026-02-24]
        let rawData = try JSONDecoder().decode([[String]].self, from: data)
        
        // 核心映射逻辑：将原始字符串数组转换为业务可用的模型点
        let points = rawData.compactMap { item -> PricePoint? in
            guard let timeStr = item.first, 
                  let priceStr = item.indices.contains(2) ? item[2] : nil,
                  let timestamp = Double(timeStr),
                  let price = Double(priceStr) else { return nil }
            
            return PricePoint(
                price: price,
                timestamp: Date(timeIntervalSince1970: timestamp)
            )
        }
        
        return points
    }
}