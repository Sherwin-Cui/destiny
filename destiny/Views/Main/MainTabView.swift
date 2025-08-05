import SwiftUI
import Combine

// MARK: - Navigation Manager
class DivinationNavigationManager: ObservableObject {
    @Published var divinationPath = NavigationPath()
    
    func navigateToResult(spread: Spread, drawnCards: [String], question: String, divinationType: String) {
        divinationPath.append(DivinationDestination.result(spread: spread, drawnCards: drawnCards, question: question, divinationType: divinationType))
    }
    
    func clearPath() {
        divinationPath = NavigationPath()
    }
}

// MARK: - Navigation Destination Types
enum DivinationDestination: Hashable {
    case categorySelection
    case cardDrawing(spread: Spread, divinationType: String)
    case result(spread: Spread, drawnCards: [String], question: String, divinationType: String)
}

// MARK: - Notification Names
extension Notification.Name {
    static let returnToDivinationHome = Notification.Name("returnToDivinationHome")
}

/// 主页标签视图
struct MainTabView: View {
    // 当前选中的标签
    @State private var selectedTab = Tab.divination
    
    // 导航路径管理 - 使用ObservableObject使子视图可以访问
    @StateObject private var navigationManager = DivinationNavigationManager()
    @State private var historyPath = NavigationPath()
    @State private var encyclopediaPath = NavigationPath()
    
    // 标签枚举
    enum Tab {
        case divination, history, encyclopedia
        
        var title: String {
            switch self {
            case .divination: return "占卜"
            case .history: return "历史"
            case .encyclopedia: return "图鉴"
            }
        }
        
        var icon: String {
            switch self {
            case .divination: return "sparkles"
            case .history: return "clock.arrow.circlepath"
            case .encyclopedia: return "book.fill"
            }
        }
    }
    
    var body: some View {
        TabView(selection: $selectedTab) {
            // 占卜页面 - 使用NavigationStack包装，添加路径管理
            NavigationStack(path: $navigationManager.divinationPath) {
                DivinationHomeView()
                    .navigationDestination(for: DivinationDestination.self) { destination in
                        switch destination {
                        case .categorySelection:
                            CategorySelectionView()
                                .environmentObject(navigationManager)
                        case .cardDrawing(let spread, let divinationType):
                            CardDrawingView(spread: spread, question: "今日占卜", divinationType: divinationType)
                                .environmentObject(navigationManager)
                        case .result(let spread, let drawnCards, let question, let divinationType):
                            ResultView(spread: spread, drawnCards: drawnCards, question: question, divinationType: divinationType)
                        }
                    }
                    .toolbarBackground(.hidden, for: .navigationBar)
                    .toolbarColorScheme(.dark, for: .navigationBar)
            }
            .tabItem {
                Image(systemName: Tab.divination.icon)
            }
            .tag(Tab.divination)
            
            // 历史记录页面 - HistoryListView已经包含NavigationStack
            NavigationStack {
                HistoryListView()
            }
            .tabItem {
                Image(systemName: Tab.history.icon)
            }
            .tag(Tab.history)
            
            // 图鉴页面 - 使用NavigationStack包装
            NavigationStack {
                EncyclopediaView()
            }
            .tabItem {
                Image(systemName: Tab.encyclopedia.icon)
            }
            .tag(Tab.encyclopedia)
        }
        .onAppear {
            setupTabBarAppearance()
        }
        .onReceive(NotificationCenter.default.publisher(for: .returnToDivinationHome)) { _ in
            // 清空占卜导航路径，返回到DivinationHomeView
            navigationManager.clearPath()
            print("🏠 导航路径已清空，返回占卜首页")
        }
    }
    
    private func setupTabBarAppearance() {
        DispatchQueue.main.async {
            let appearance = UITabBarAppearance()
            
            // 深色主题配置
            appearance.configureWithOpaqueBackground()
            appearance.backgroundColor = UIColor(Color.hex("2D2D2D"))
            
            // 选中状态颜色 - 紫色主题
            let selectedColor = UIColor(Color.hex("7B2CBF"))
            appearance.stackedLayoutAppearance.selected.iconColor = selectedColor
            
            // 未选中状态颜色 - 浅灰色  
            let unselectedColor = UIColor(Color.hex("E0E0E0"))
            appearance.stackedLayoutAppearance.normal.iconColor = unselectedColor
            
            // 移除顶部分割线，使用自定义阴影
            appearance.shadowColor = UIColor.clear
            appearance.shadowImage = UIImage()
            
            // 应用配置
            UITabBar.appearance().standardAppearance = appearance
            UITabBar.appearance().scrollEdgeAppearance = appearance
            
            // 调整TabBar项目位置
            UITabBar.appearance().itemPositioning = .centered
            UITabBar.appearance().itemSpacing = 0
            UITabBar.appearance().itemWidth = 60
        }
    }
}

// MARK: - 预览
#Preview {
    MainTabView()
} 