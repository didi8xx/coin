import Foundation

/// 视图模型 (ViewModel) - 适配 UIKit 版
/// 不再依赖 @Observable，改用闭包回调通知 UI 刷新
class CoinViewModel {
    /// 存储币种数据的数组
    private(set) var coins: [Coin] = []
    
    /// 加载状态
    private(set) var isLoading = false
    
    /// 错误信息
    private(set) var errorMessage: String? = nil
    
    /// 回调闭包：当数据或状态改变时调用
    /// ViewController 会设置这个闭包来执行 reloadData()
    var onDataUpdated: (() -> Void)?
    
    /// 异步更新数据的方法
    @MainActor
    func update() async {
        isLoading = true
        errorMessage = nil
        onDataUpdated?() // 通知 UI 进入加载状态
        
        do {
            let fetchedCoins = try await APIService.shared.fetchMarketData()
            self.coins = fetchedCoins
            print("✅ UIKit ViewModel: 数据更新成功")
        } catch {
            self.errorMessage = "网络请求失败: \(error.localizedDescription)"
            print("❌ UIKit ViewModel: 同步失败")
        }
        
        isLoading = false
        onDataUpdated?() // 通知 UI 刷新数据或显示错误
    }
}
