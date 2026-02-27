import UIKit

/// UIKit 版的市场列表控制器
/// 负责管理行情列表的展示、刷新以及与 ViewModel 的交互
class MarketListViewController: UIViewController {
    
    // MARK: - 属性
    
    /// 视图模型：处理核心业务逻辑和数据获取
    private let viewModel = CoinViewModel()
    
    /// 列表控件：用于展示币种行情
    private let tableView = UITableView()
    
    /// 全屏加载指示器：在首次获取数据时展示
    private let activityIndicator = UIActivityIndicatorView(style: .large)
    
    /// 下拉刷新控件
    private let refreshControl = UIRefreshControl()
    
    /// 状态提示 Label：展示“加载中”、“加载失败”或“暂无数据”等文字
    private let statusLabel: UILabel = {
        let label = UILabel()
        label.textColor = .gray
        label.textAlignment = .center
        label.numberOfLines = 0
        label.text = "正在准备数据..."
        return label
    }()
    
    /// 存储展开状态的集合 (使用币种 ID 作为 Key)
    private var expandedCoinIds: Set<String> = []
    
    // MARK: - 生命周期
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()       // 初始化界面布局
        setupBindings() // 建立与 ViewModel 的数据绑定回调
        
        print("DEBUG: MarketListViewController viewDidLoad")
        fetchData()     // 初始获取数据
    }
    
    // MARK: - UI 设置
    
    /// 初始化并配置 UI 控件
    private func setupUI() {
        title = "行情" // 导航栏标题
        view.backgroundColor = UIColor(white: 0.05, alpha: 1.0) // 深黑色背景
        
        // 1. 配置 TableView
        tableView.backgroundColor = .clear
        tableView.alwaysBounceVertical = true // 即使内容不满一屏也能触发下拉刷新
        tableView.register(CoinTableViewCell.self, forCellReuseIdentifier: CoinTableViewCell.identifier)
        tableView.dataSource = self // 必须实现：提供数据源
        tableView.delegate = self   // 必须实现：处理点击、高度等
        tableView.separatorStyle = .none // 隐藏系统默认分割线
        tableView.contentInset = UIEdgeInsets(top: 10, left: 0, bottom: 10, right: 0) // 设置上下边距
        view.addSubview(tableView)
        
        // 2. 配置刷新控件
        refreshControl.tintColor = .yellow // 刷新圈颜色
        refreshControl.attributedTitle = NSAttributedString(string: "下拉刷新", attributes: [.foregroundColor: UIColor.yellow])
        refreshControl.addTarget(self, action: #selector(handleRefresh), for: .valueChanged)
        tableView.refreshControl = refreshControl
        
        // 3. 配置状态 Label
        view.addSubview(statusLabel)
        
        // 4. 配置加载指示器
        activityIndicator.color = .yellow
        view.addSubview(activityIndicator)
        
        // 5. 配置 Auto Layout 约束
        tableView.translatesAutoresizingMaskIntoConstraints = false
        statusLabel.translatesAutoresizingMaskIntoConstraints = false
        activityIndicator.translatesAutoresizingMaskIntoConstraints = false
        
        NSLayoutConstraint.activate([
            // TableView 铺满全屏
            tableView.topAnchor.constraint(equalTo: view.topAnchor),
            tableView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            tableView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            tableView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            
            // 状态 Label 居中
            statusLabel.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            statusLabel.centerYAnchor.constraint(equalTo: view.centerYAnchor, constant: -20),
            statusLabel.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 40),
            statusLabel.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -40),
            
            // 指示器位于 Label 下方
            activityIndicator.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            activityIndicator.topAnchor.constraint(equalTo: statusLabel.bottomAnchor, constant: 20)
        ])
    }
    
    // MARK: - 数据绑定
    
    /// 建立与 ViewModel 的通信桥梁
    private func setupBindings() {
        // 当 ViewModel 中的数据或状态发生变化时，会调用此闭包
        viewModel.onDataUpdated = { [weak self] in
            guard let self = self else { return }
            
            // 必须切换回主线程更新 UI
            DispatchQueue.main.async {
                print("DEBUG: ViewModel updated. Coins count: \(self.viewModel.coins.count)")
                
                self.tableView.reloadData()      // 刷新列表
                self.refreshControl.endRefreshing() // 结束下拉动画
                
                // --- 根据数据状态更新 UI ---
                let hasData = !self.viewModel.coins.isEmpty
                self.tableView.isHidden = !hasData    // 有数据才显示列表
                self.statusLabel.isHidden = hasData    // 有数据则隐藏提示文字
                
                if self.viewModel.isLoading {
                    self.statusLabel.text = "正在获取最新行情..."
                    if !self.refreshControl.isRefreshing {
                        self.activityIndicator.startAnimating()
                    }
                } else {
                    self.activityIndicator.stopAnimating()
                    if let error = self.viewModel.errorMessage {
                        self.statusLabel.text = "加载失败\n\(error)"
                        self.showError(error)
                    } else if !hasData {
                        self.statusLabel.text = "暂无行情数据\n请稍后再试"
                    }
                }
            }
        }
    }
    
    // MARK: - 交互事件
    
    /// 获取/更新行情数据
    private func fetchData() {
        Task {
            await viewModel.update()
        }
    }
    
    /// 响应下拉刷新手势
    @objc private func handleRefresh() {
        fetchData()
    }
    
    /// 展示错误弹窗
    private func showError(_ message: String) {
        let alert = UIAlertController(title: "提示", message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "重试", style: .default) { _ in
            self.fetchData()
        })
        alert.addAction(UIAlertAction(title: "取消", style: .cancel))
        present(alert, animated: true)
    }
}

// MARK: - UITableView 代理实现

/// 实现 UITableView 的数据源和代理协议
extension MarketListViewController: UITableViewDataSource, UITableViewDelegate {
    
    /// 告诉 TableView 展示多少行
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return viewModel.coins.count
    }
    
    /// 告诉 TableView 每一行显示什么 Cell
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        // 复用池中取出 Cell
        guard let cell = tableView.dequeueReusableCell(withIdentifier: CoinTableViewCell.identifier, for: indexPath) as? CoinTableViewCell else {
            return UITableViewCell()
        }
        
        // 获取对应行的数据模型并配置 Cell
        let coin = viewModel.coins[indexPath.row]
        let isExpanded = expandedCoinIds.contains(coin.id)
        cell.configure(with: coin, isExpanded: isExpanded)
        return cell
    }
    
    /// 响应点击行事件：切换展开/折叠状态
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        let coin = viewModel.coins[indexPath.row]
        
        // 1. 切换 ID 在集合中的存在状态
        let isExpanding = !expandedCoinIds.contains(coin.id)
        if isExpanding {
            expandedCoinIds.insert(coin.id)
            // 2. 如果是展开，则触发加载该币种的历史数据
            Task {
                await viewModel.loadHistory(for: coin.id)
            }
        } else {
            expandedCoinIds.remove(coin.id)
        }
        
        // 3. 使用系统动画平滑刷新行高和内容
        tableView.performBatchUpdates {
            tableView.reloadRows(at: [indexPath], with: .fade)
        }
    }
    
    /// 动态计算行高
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        let coin = viewModel.coins[indexPath.row]
        // 展开状态 260，收起状态 90
        return expandedCoinIds.contains(coin.id) ? 260 : 90
    }
}

import SwiftUI

// 让这个 UIKit 控制器支持 SwiftUI 预览
#Preview {
    let marketVC = MarketListViewController()
    let nav = UINavigationController(rootViewController: marketVC)
    // 还原为最原始的设置：只保留大标题，不加任何额外配置
    nav.navigationBar.barStyle = .black
    nav.navigationBar.tintColor = .yellow
    nav.navigationBar.prefersLargeTitles = true

    return nav
}
