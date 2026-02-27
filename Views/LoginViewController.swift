import UIKit

/// UIKit 版的登录页面控制器
/// 负责展示登录界面，并在用户点击登录按钮时通知外部
class LoginViewController: UIViewController {
    
    // MARK: - 属性
    
    /// 登录成功后的回调闭包
    /// 外部（如 CoinApp）通过设置此闭包来处理页面跳转逻辑
    var onLoginSuccess: (() -> Void)?
    
    // MARK: - UI 控件
    
    /// 登录按钮：用户点击后进入市场
    private let loginButton = UIButton(type: .system)
    
    /// 标题 Label：展示 App 名称
    private let titleLabel = UILabel()
    
    /// 背景渐变层：用于实现美观的背景效果
    private let backgroundGradient = CAGradientLayer()
    
    // MARK: - 生命周期
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI() // 初始化 UI 界面
    }
    
    /// 布局子视图：当视图大小发生变化（如旋转或初始化布局）时调用
    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        // 确保渐变层的大小始终覆盖整个视图
        backgroundGradient.frame = view.bounds
    }
    
    // MARK: - UI 设置
    
    /// 初始化并配置 UI 控件
    private func setupUI() {
        // 1. 配置背景渐变 (从纯黑到深灰)
        backgroundGradient.colors = [UIColor.black.cgColor, UIColor(white: 0.1, alpha: 1.0).cgColor]
        view.layer.insertSublayer(backgroundGradient, at: 0)
        
        // 2. 配置标题 Label
        titleLabel.text = "Crypto Coin"
        titleLabel.font = .systemFont(ofSize: 36, weight: .bold)
        titleLabel.textColor = .white
        view.addSubview(titleLabel)
        
        // 3. 配置登录按钮
        loginButton.setTitle("进入市场", for: .normal)
        loginButton.backgroundColor = .yellow
        loginButton.setTitleColor(.black, for: .normal)
        loginButton.titleLabel?.font = .systemFont(ofSize: 18, weight: .semibold)
        loginButton.layer.cornerRadius = 25 // 圆角半径
        // 添加点击事件监听
        loginButton.addTarget(self, action: #selector(loginTapped), for: .touchUpInside)
        view.addSubview(loginButton)
        
        // 4. 配置 Auto Layout 约束
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        loginButton.translatesAutoresizingMaskIntoConstraints = false
        
        NSLayoutConstraint.activate([
            // 标题居中并靠上
            titleLabel.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            titleLabel.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 120),
            
            // 按钮居中并靠下
            loginButton.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            loginButton.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -100),
            loginButton.widthAnchor.constraint(equalToConstant: 240), // 固定宽度
            loginButton.heightAnchor.constraint(equalToConstant: 50)   // 固定高度
        ])
    }
    
    // MARK: - 交互事件
    
    /// 响应登录按钮点击
    @objc private func loginTapped() {
        // 禁用按钮防止重复点击
        loginButton.isEnabled = false
        
        // 执行一个简单的淡出动画，然后通知外部登录成功
        UIView.animate(withDuration: 0.2, animations: {
            self.loginButton.alpha = 0.5
        }) { _ in
            // 调用回调闭包
            self.onLoginSuccess?()
        }
    }
}

import SwiftUI

#Preview {
    LoginViewController()
}
