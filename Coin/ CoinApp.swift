import SwiftUI
import UIKit

/// 桥接 UIKit 到 SwiftUI 的容器
struct RootViewControllerRepresentable: UIViewControllerRepresentable {
    @Binding var isLoggedIn: Bool
    
    func makeUIViewController(context: Context) -> UIViewController {
        if !isLoggedIn {
            let loginVC = LoginViewController()
            loginVC.onLoginSuccess = {
                // 使用动画切换状态，触发 SwiftUI 重新构建
                withAnimation(.easeInOut(duration: 0.6)) {
                    isLoggedIn = true
                }
            }
            return loginVC
        } else {
            let marketVC = MarketListViewController()
            let nav = UINavigationController(rootViewController: marketVC)
            // 设置导航栏样式
            nav.navigationBar.barStyle = .black
            nav.navigationBar.tintColor = .yellow
            nav.navigationBar.prefersLargeTitles = true
            return nav
        }
    }
    
    func updateUIViewController(_ uiViewController: UIViewController, context: Context) {
        // 当 isLoggedIn 状态改变时，SwiftUI 会销毁旧的 VC 并调用 makeUIViewController 创建新的
    }
}

@main
struct CoinApp: App {
    @State private var isLoggedIn = false
    
    var body: some Scene {
        WindowGroup {
            RootViewControllerRepresentable(isLoggedIn: $isLoggedIn)
                .ignoresSafeArea()
                .preferredColorScheme(.dark)
                .id(isLoggedIn) // 强制在状态改变时重新创建，实现转场效果
        }
    }
}
