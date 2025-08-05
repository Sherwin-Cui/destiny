import SwiftUI

/// 占卜分类
enum DivinationType: String, CaseIterable, Identifiable {
    case love = "感情"
    case career = "事业"
    case health = "健康"
    case decision = "决策"
    case fortune = "运势"
    
    var id: String { self.rawValue }
    
    var icon: String {
        switch self {
        case .love: return "heart.fill"
        case .career: return "briefcase.fill"
        case .health: return "heart.text.square.fill"
        case .decision: return "arrow.triangle.branch"
        case .fortune: return "sparkles"
        }
    }
    
    var description: String {
        switch self {
        case .love: return "分析关系动态与情感建议"
        case .career: return "探索职业发展与机遇"
        case .health: return "关注身心健康状况"
        case .decision: return "为重要抉择提供指引"
        case .fortune: return "预测近期运势走向"
        }
    }
    
    var backgroundColor: Color {
        // 统一使用主题紫色的透明背景
        return Color.hex("7B2CBF").opacity(0.15)
    }
    
    var iconColor: Color {
        // 统一使用主题紫色，保持视觉一致性
        return Color.hex("7B2CBF")
    }
    
    /// 获取占卜类型的中文名称（为AI服务提供）
    var chineseName: String {
        return self.rawValue
    }
    
    /// 获取对应的牌阵
    var spread: Spread {
        switch self {
        case .love:
            return Spread(name: "圣三角", cardCount: 3, description: "简单而深入的感情分析",
                         structure: "过去 - 现在 - 未来", useCase: "适合快速查看感情发展阶段")
        case .career:
            return Spread(name: "四元素阵", cardCount: 4, description: "职业发展指引",
                         structure: "四个方位代表不同职业元素", useCase: "适合职业规划决策")
        case .health:
            return Spread(name: "七脉轮阵", cardCount: 7, description: "身心状态检查",
                         structure: "七个脉轮依次排列", useCase: "适合深入能量分析")
        case .decision:
            return Spread(name: "二择一阵", cardCount: 6, description: "权衡两个选择",
                         structure: "左右两侧各三张牌", useCase: "适合面临两个选择时")
        case .fortune:
            return Spread(name: "四季牌阵", cardCount: 4, description: "年度运势预测",
                         structure: "春 - 夏 - 秋 - 冬", useCase: "适合年度运势规划")
        }
    }
}

/// 分类选择页面 - 钱包式卡片堆叠设计
struct CategorySelectionView: View {
    /// 当前选中展开的卡片
    @State private var selectedCard: DivinationType? = nil
    /// 移除旧的导航控制
    // @State private var shouldNavigate = false
    // @State private var targetSpread: Spread?
    
    /// 卡片间距
    private let cardSpacing: CGFloat = 70
    /// 卡片宽高比 (4:3)
    private let cardAspectRatio: CGFloat = 4.0 / 3.0
    /// 展开卡片高度
    private let expandedCardHeight: CGFloat = 280
    
    var body: some View {
        ZStack {
            // 背景
            Color.hex("1A1A1A")
                .ignoresSafeArea()
            
                                     // 主要内容区域
            GeometryReader { geometry in
                let screenWidth = geometry.size.width
                let screenHeight = geometry.size.height
                let cardWidth = screenWidth - 40 // 减去左右padding
                let cardHeight = cardWidth * cardAspectRatio
                
                // 计算卡片堆叠的总高度
                let totalStackHeight = CGFloat(DivinationType.allCases.count - 1) * cardSpacing + cardHeight
                // 计算起始Y位置，整体下移，为大标题留出更多空间
                let startY = (screenHeight - totalStackHeight) / 2 + 60
                
                ZStack {
                    // 卡片堆叠容器 - 修复Hit Testing问题
                    // 关键修复：正序遍历，配合正确的zIndex计算
                    ForEach(Array(DivinationType.allCases.enumerated()), id: \.offset) { index, category in
                        WalletStyleCard(
                            category: category,
                            index: index,
                            isSelected: selectedCard == category,
                            isAnyCardSelected: selectedCard != nil,
                            cardSpacing: cardSpacing,
                            cardWidth: cardWidth,
                            cardHeight: cardHeight,
                            expandedCardHeight: expandedCardHeight,
                            screenWidth: screenWidth,
                            screenHeight: screenHeight,
                            startY: startY,
                            selectedCard: selectedCard
                        ) {
                            // 卡片点击处理
                            handleCardTap(category)
                        }
                    }
                }
                // 移除可能冲突的空白区域手势处理
            }
            .padding(.horizontal, 20)
        }
        .navigationTitle("选择占卜类型")
        .navigationBarTitleDisplayMode(.large)
        // 使用新的modifier来处理TabBar隐藏
        .toolbar {
            ToolbarItem(placement: .bottomBar) {
                EmptyView()
            }
        }
        // 将导航栏外观设置移到这里，确保在视图层级变化时保持一致
        .task {
            setupNavigationAppearance()
        }
        .toolbarBackground(.hidden, for: .navigationBar)
        .toolbarColorScheme(.dark, for: .navigationBar)
    }
    
    /// 处理卡片点击
    private func handleCardTap(_ category: DivinationType) {
        // 修改：只处理卡片展开/收起，不处理导航
        // 导航现在由NavigationLink自动处理
        if selectedCard == category {
            // 如果点击的是已展开的卡片，收起它
            withAnimation(.spring(response: 0.6, dampingFraction: 0.8)) {
                selectedCard = nil
            }
        } else {
            // 展开卡片
            withAnimation(.spring(response: 0.6, dampingFraction: 0.8)) {
                selectedCard = category
            }
        }
    }
    
    /// 设置导航栏外观，与图鉴页面保持一致
    private func setupNavigationAppearance() {
        DispatchQueue.main.async {
            if let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
               let window = windowScene.windows.first {
                // 创建完全透明的导航栏外观，确保滚动时不会变色
                let transparentAppearance = UINavigationBarAppearance()
                transparentAppearance.configureWithTransparentBackground()
                transparentAppearance.backgroundColor = UIColor.clear
                transparentAppearance.shadowColor = UIColor.clear
                // 明确设置标题颜色为白色
                transparentAppearance.titleTextAttributes = [
                    .foregroundColor: UIColor.white
                ]
                transparentAppearance.largeTitleTextAttributes = [
                    .foregroundColor: UIColor.white
                ]
                
                if let navController = window.rootViewController as? UINavigationController {
                    navController.navigationBar.standardAppearance = transparentAppearance
                    navController.navigationBar.compactAppearance = transparentAppearance
                    navController.navigationBar.scrollEdgeAppearance = transparentAppearance
                    // 强制设置为透明，防止滚动时变色
                    navController.navigationBar.isTranslucent = true
                }
            }
        }
    }
}

/// 钱包式卡片视图 - 修复Hit Testing问题
struct WalletStyleCard: View {
    let category: DivinationType
    let index: Int
    let isSelected: Bool
    let isAnyCardSelected: Bool
    let cardSpacing: CGFloat
    let cardWidth: CGFloat
    let cardHeight: CGFloat
    let expandedCardHeight: CGFloat
    let screenWidth: CGFloat
    let screenHeight: CGFloat
    let startY: CGFloat
    let selectedCard: DivinationType?
    let onTap: () -> Void
    
    /// 计算卡片的Y偏移量
    private var yOffset: CGFloat {
        if isSelected {
            // 选中的卡片居中显示
            return (screenHeight - cardHeight) / 2
        } else if isAnyCardSelected, let selectedCategory = selectedCard {
            // 有卡片被选中时，其他卡片的位置调整
            if let selectedIndex = DivinationType.allCases.firstIndex(of: selectedCategory) {
                if index < selectedIndex {
                    // 在选中卡片之前的卡片向上移动
                    return startY + CGFloat(index) * cardSpacing - 100
                } else {
                    // 在选中卡片之后的卡片向下移动
                    return startY + CGFloat(index) * cardSpacing + 100
                }
            }
        }
        
        // 默认堆叠位置（基于startY居中）
        return startY + CGFloat(index) * cardSpacing
    }
    
    /// 计算卡片的缩放比例
    private var scale: CGFloat {
        if isSelected {
            return 1.0
        } else if isAnyCardSelected {
            return 0.9
        } else {
            return 1.0
        }
    }
    
    /// 计算卡片的透明度
    private var opacity: CGFloat {
        if isSelected {
            return 1.0
        } else if isAnyCardSelected {
            return 0.6
        } else {
            return 1.0
        }
    }
    
    /// 修复zIndex计算 - 钱包式卡片堆叠顺序
    private var zIndex: Double {
        if isSelected {
            // 选中的卡片在最上层
            return 1000
        } else {
            // 钱包式堆叠：index越大的卡片zIndex越高
            // 感情(index=0)在最底层，运势(index=4)在最顶层
            return Double(index)
        }
    }
    
    var body: some View {
        // 使用单一View进行连续动画变换
        VStack(spacing: 0) {
            // 顶部区域：标题和图标（始终可见）
            HStack(spacing: 12) {
                // 标题
                Text(category.rawValue)
                    .font(.title3)
                    .fontWeight(.semibold)
                    .foregroundColor(Color.hex("FFFFFF"))
                
                // 图标
                Image(systemName: category.icon)
                    .font(.system(size: 24, weight: .medium))
                    .foregroundColor(category.iconColor)
                    .frame(width: 40, height: 40)
                    .background(
                        Circle()
                            .fill(
                                LinearGradient(
                                    colors: [
                                        Color.hex("7B2CBF").opacity(0.2),
                                        Color.hex("9A4DE8").opacity(0.1)
                                    ],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                    )
                
                Spacer()
            }
            .padding(.horizontal, 20)
            .padding(.top, 20)
            .frame(maxWidth: .infinity)
            
            // 动态展开的内容区域
            if isSelected {
                // 添加顶部间距，让内容更居中
                VStack(spacing: 0) {
                    Spacer()
                        .frame(height: 40) // 顶部间距
                    
                    VStack(spacing: 16) {
                        // 牌阵名称
                        HStack {
                            Text(category.spread.name)
                                .font(.title2)
                                .fontWeight(.bold)
                                .foregroundColor(Color.hex("FFD700"))
                            Spacer()
                        }
                        .padding(.horizontal, 20)
                        .transition(.asymmetric(
                            insertion: .opacity.combined(with: .offset(y: -10)),
                            removal: .opacity.combined(with: .offset(y: -10))
                        ))
                        
                        // 描述信息
                        VStack(alignment: .leading, spacing: 12) {
                            Text(category.description)
                                .font(.body)
                                .foregroundColor(Color.hex("E0E0E0"))
                                .lineLimit(2)
                            
                            Text(category.spread.description)
                                .font(.subheadline)
                                .foregroundColor(Color.hex("B0B0B0"))
                                .lineLimit(2)
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.horizontal, 20)
                        .transition(.asymmetric(
                            insertion: .opacity.combined(with: .offset(y: -5)),
                            removal: .opacity.combined(with: .offset(y: -5))
                        ))
                        
                        Spacer()
                            .frame(height: 20) // 内容与按钮间距
                        
                        // 开始占卜按钮
                        NavigationLink(value: DivinationDestination.cardDrawing(spread: category.spread, divinationType: category.chineseName)) {
                            HStack {
                                Text("开始占卜")
                                    .font(.headline)
                                    .fontWeight(.semibold)
                                    .foregroundColor(.white)
                                
                                Image(systemName: "arrow.right")
                                    .font(.system(size: 16, weight: .bold))
                                    .foregroundColor(.white)
                            }
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 16)
                            .background(
                                LinearGradient(
                                    colors: [
                                        Color.hex("7B2CBF"), 
                                        Color.hex("9A4DE8"),
                                        Color.hex("FFD700").opacity(0.8)
                                    ],
                                    startPoint: .leading,
                                    endPoint: .trailing
                                )
                            )
                            .cornerRadius(12)
                            .shadow(color: Color.hex("7B2CBF").opacity(0.4), radius: 8, x: 0, y: 4)
                        }
                        .padding(.horizontal, 20)
                        .padding(.bottom, 24)
                        .transition(.asymmetric(
                            insertion: .opacity.combined(with: .offset(y: 10)),
                            removal: .opacity.combined(with: .offset(y: 10))
                        ))
                    }
                }
                .transition(.asymmetric(
                    insertion: .opacity.combined(with: .scale(scale: 0.95)),
                    removal: .opacity.combined(with: .scale(scale: 0.95))
                ))
            } else {
                // 折叠状态的空白区域
                Spacer()
            }
        }
        .frame(width: cardWidth, height: cardHeight)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(
                    LinearGradient(
                        colors: [
                            Color.hex("2D2D2D"),
                            Color.hex("1A1A1A")
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 16)
                        .stroke(
                            LinearGradient(
                                colors: [
                                    Color.hex("7B2CBF").opacity(isSelected ? 0.6 : 0.3),
                                    Color.hex("FFD700").opacity(isSelected ? 0.3 : 0.1)
                                ],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            ),
                            lineWidth: isSelected ? 2 : 1
                        )
                )
                .shadow(
                    color: Color.hex("7B2CBF").opacity(isSelected ? 0.25 : 0.15), 
                    radius: isSelected ? 20 : 8, 
                    x: 0, 
                    y: isSelected ? 8 : 4
                )
                .shadow(
                    color: Color.black.opacity(isSelected ? 0.4 : 0.3), 
                    radius: isSelected ? 16 : 12, 
                    x: 0, 
                    y: isSelected ? 10 : 6
                )
        )
                 .scaleEffect(scale)
         .opacity(opacity)
         .offset(y: yOffset)
         .zIndex(zIndex)
        // 关键修复：精确控制点击区域和手势优先级
         .onTapGesture {
            // 阻止手势冒泡到父视图
                 onTap()
         }
         .allowsHitTesting(true)
        .animation(.spring(response: 0.6, dampingFraction: 0.8), value: isSelected)
        .animation(.spring(response: 0.6, dampingFraction: 0.8), value: isAnyCardSelected)
    }
}

// MARK: - 预览
#Preview {
    NavigationStack {
        CategorySelectionView()
    }
} 