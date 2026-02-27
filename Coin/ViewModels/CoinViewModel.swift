import Foundation

/// 视图模型 (ViewModel) - 负责加密货币列表的业务逻辑与状态管理
/// 采用类 (Class) 作为引用类型，确保多个视图可以观察到同一个状态中心 [cite: 2026-02-24]。
/// 使用 @MainActor 确保所有对 UI 属性的修改都发生在主线程，防止多线程竞争导致崩溃 [cite: 2026-02-24]。
@MainActor
class CoinViewModel {
    
    // MARK: - 状态属性 (State)
    
    /// 存储精炼后的币种数据数组 [cite: 2026-02-24]
    /// 使用 private(set) 确保外部只能读取，修改权仅保留在 ViewModel 内部，保证数据流向清晰 [cite: 2026-02-24]。
    private(set) var coins: [Coin] = []
    
    /// 网络请求加载状态，用于驱动 UI 加载指示器（如菊花转圈） [cite: 2026-02-24]
    private(set) var isLoading = false
    
    /// 存储错误信息，用于在 UI 层向用户展示异常提醒 [cite: 2026-02-24]
    private(set) var errorMessage: String? = nil
    
    // MARK: - 通信机制
    
    /// 回调闭包：当数据或状态改变时由 ViewModel 触发
    /// UIKit 中的 ViewController 会通过设置这个闭包来执行 tableView.reloadData() [cite: 2026-02-24]。
    var onDataUpdated: (() -> Void)?
    
    // MARK: - 业务逻辑 (Actions)
    
    /// 异步获取前 20 名 USDT 交易对币种列表 [cite: 2026-02-24]
    func update() async {
        // 开始加载：重置状态并通知 UI 渲染加载效果
        isLoading = true
        errorMessage = nil
        onDataUpdated?()
        
        do {
            let allTickers = try await APIService.shared.fetchAllTickers()
            
            // 执行精炼逻辑
            self.coins = Array(allTickers
                .filter { $0.currencyPair.hasSuffix("_USDT") }
                .sorted { $0.currentPrice > $1.currentPrice }
                .prefix(20)
            )
            
            // --- 加回这行日志，方便你在开发时盯着控制台看 ---
            print("✅ 逻辑层已精炼出前 \(self.coins.count) 名币种")
            
        } catch {
            self.errorMessage = "行情同步失败: \(error.localizedDescription)"
            print("❌ 业务流异常: \(error)") // 报错也记得打个日志，方便定位问题
        }
        
        isLoading = false
        onDataUpdated?()
    }
    
    /// 针对特定币种加载历史 K 线数据并进行“数据缝合”
    /// 逻辑：由于 Coin 是 struct，必须通过索引找到原件，拷贝副本并修改后写回原数组 [cite: 2026-02-24]。
    /// - Parameter coinId: 币种唯一标识符（如 "BTC_USDT"）
    func loadHistory(for coinId: String) async {
        // 1. 定位目标币种在数组中的位置
        guard let index = coins.firstIndex(where: { $0.id == coinId }) else {
            print("⚠️ 未找到该币种索引，无法加载历史")
            return
        }
        
        // 2. 缓存检查：如果该币种已有历史数据，则跳过请求，节省公司流量 [cite: 2026-02-24]
        if coins[index].history != nil { return }
        
        do {
            // 3. 异步获取该币种的 100 个历史价格点 [cite: 2026-02-24]
            let historyPoints = try await APIService.shared.fetchHistory(for: coinId)
            
            // 4. 执行缝合：利用 Swift 结构体的值语义特性进行安全更新 [cite: 2026-02-24]
            var updatedCoin = coins[index]
            updatedCoin.history = historyPoints
            coins[index] = updatedCoin
            
            // 5. 通知 UI 界面：历史数据已到位，请渲染图表
            onDataUpdated?()
            print("✅ \(coinId) 的历史数据缝合完成")
        } catch {
            self.errorMessage = "加载图表失败: \(error.localizedDescription)"
            onDataUpdated?()
            print("❌ 加载历史数据失败: \(error)")
        }
    }
}
