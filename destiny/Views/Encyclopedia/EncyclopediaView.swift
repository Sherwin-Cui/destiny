import SwiftUI
import SwiftData

// MARK: - 图鉴数据源
struct EncyclopediaDataSource {
    static let majorArcanaCards: [EncyclopediaView.EncyclopediaCard] = {
        let majorCards: [(String, Int, String)] = [
            ("愚者", 0, "新开始、纯真、冒险精神"),
            ("魔术师", 1, "技能、专注、资源运用"),
            ("女祭司", 2, "直觉、神秘、内在智慧"),
            ("皇后", 3, "创造力、丰饶、母性关怀"),
            ("皇帝", 4, "权威、结构、理性控制"),
            ("教皇", 5, "传统、精神指导、学习"),
            ("恋人", 6, "关系、选择、内心和谐"),
            ("战车", 7, "意志力、决心、胜利前进"),
            ("力量", 8, "内在力量、勇气、耐心"),
            ("隐者", 9, "内省、指导、寻求真理"),
            ("命运之轮", 10, "命运轮回、变化、机遇"),
            ("正义", 11, "公正、平衡、因果报应"),
            ("倒吊人", 12, "牺牲、新视角、等待时机"),
            ("死神", 13, "转变、结束、重生新生"),
            ("节制", 14, "平衡、耐心、中庸调和"),
            ("恶魔", 15, "束缚、诱惑、物质主义"),
            ("塔", 16, "突然变化、启示、旧制解体"),
            ("星星", 17, "希望、灵感、精神指引"),
            ("月亮", 18, "幻觉、恐惧、潜意识探索"),
            ("太阳", 19, "快乐、成功、生命活力"),
            ("审判", 20, "觉醒、救赎、新的开始"),
            ("世界", 21, "完成、成就、圆满整合")
        ]
        
        return majorCards.map { name, number, description in
            EncyclopediaView.EncyclopediaCard(
                number: number,
                name: name,
                suit: nil,
                category: .majorArcana,
                description: description,
                keywords: TarotCardData.keywords[name] ?? ["神秘", "灵性"],
                upright: TarotCardData.baseMeanings[name] ?? "正面含义",
                reversed: "逆位含义"
            )
        }
    }()
    
    static let minorArcanaCards: [EncyclopediaView.EncyclopediaCard] = {
        let suits = ["权杖", "圣杯", "宝剑", "金币"]
        let cardNames = ["王牌", "二", "三", "四", "五", "六", "七", "八", "九", "十", "侍者", "骑士", "王后", "国王"]
        
        var cards: [EncyclopediaView.EncyclopediaCard] = []
        for (_, suit) in suits.enumerated() {
            for (cardIndex, cardName) in cardNames.enumerated() {
                let description = getSuitDescription(suit, cardName)
                cards.append(EncyclopediaView.EncyclopediaCard(
                    number: cardIndex + 1,
                    name: cardName,
                    suit: suit,
                    category: .minorArcana,
                    description: description,
                    keywords: getSuitKeywords(suit),
                    upright: "正位含义",
                    reversed: "逆位含义"
                ))
            }
        }
        return cards
    }()
    
    private static func getSuitDescription(_ suit: String, _ cardName: String) -> String {
        switch suit {
        case "权杖":
            return "代表火元素，象征激情、创造力和行动力"
        case "圣杯":
            return "代表水元素，象征情感、直觉和精神层面"
        case "宝剑":
            return "代表风元素，象征思想、沟通和挑战"
        case "金币":
            return "代表土元素，象征物质、实用和现实"
        default:
            return "塔罗牌的含义"
        }
    }
    
    private static func getSuitKeywords(_ suit: String) -> [String] {
        switch suit {
        case "权杖":
            return ["激情", "创造", "行动"]
        case "圣杯":
            return ["情感", "直觉", "精神"]
        case "宝剑":
            return ["思想", "沟通", "挑战"]
        case "金币":
            return ["物质", "实用", "现实"]
        default:
            return ["神秘", "智慧"]
        }
    }
}

/// 塔罗牌图鉴视图
struct EncyclopediaView: View {
    // 设置导航栏外观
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
    
    // 搜索文本
    @State private var searchText = ""
    // 当前选中的分类
    @State private var selectedCategory: Category = .majorArcana
    // 是否只显示收藏
    @State private var showFavoritesOnly = false
    // 选中的卡牌
    @State private var selectedCard: EncyclopediaCard?
    // 选中的牌阵
    @State private var selectedSpread: EncyclopediaSpread?
    
    // 分类枚举
    enum Category: String, CaseIterable {
        case majorArcana = "大阿卡那"
        case minorArcana = "小阿卡那"
        case spreads = "牌阵"
        
        var icon: String {
            switch self {
            case .majorArcana: return "sparkles"
            case .minorArcana: return "suit.club.fill"
            case .spreads: return "square.grid.3x3.fill"
            }
        }
    }
    
    // 图鉴卡牌数据模型
    struct EncyclopediaCard: Identifiable, Hashable {
        let id = UUID()
        let number: Int
        let name: String
        let suit: String?
        let category: Category
        let description: String
        let keywords: [String]
        let upright: String
        let reversed: String
        var isFavorite: Bool = false
        
        var displayName: String {
            if let suit = suit {
                return "\(name) - \(suit)"
            }
            return name
        }
        
        var displayNumber: String {
            if category == .majorArcana {
                return "\(number)号牌"
            } else {
                return suit ?? ""
            }
        }
    }
    
    // 图鉴牌阵数据模型
    struct EncyclopediaSpread: Identifiable, Hashable {
        let id = UUID()
        let name: String
        let cardCount: Int
        let description: String
        let useCase: String
        let difficulty: String
        var isFavorite: Bool = false
        
        var difficultyColor: String {
            switch difficulty {
            case "入门": return "90EE90"
            case "进阶": return "FFD700"
            case "专业": return "FF8C00"
            default: return "999999"
            }
        }
    }
    
        // 大阿卡那数据 (22张标准塔罗牌)
    private var majorArcanaCards: [EncyclopediaCard] {
        return EncyclopediaDataSource.majorArcanaCards
    }

    // 小阿卡那数据 (56张牌：4花色 × 14张)
    private var minorArcanaCards: [EncyclopediaCard] {
        return EncyclopediaDataSource.minorArcanaCards
    }
    
    // 牌阵数据
    private var spreadData: [EncyclopediaSpread] {
        [
            EncyclopediaSpread(
                name: "圣三角阵",
                cardCount: 3,
                description: "通过过去、现在、未来三个时间维度，洞察情感发展脉络",
                useCase: "感情占卜、关系咨询",
                difficulty: "入门"
            ),
            EncyclopediaSpread(
                name: "四元素阵",
                cardCount: 4,
                description: "从风火土水四大元素角度，全面分析事业发展",
                useCase: "事业占卜、工作决策",
                difficulty: "进阶"
            ),
            EncyclopediaSpread(
                name: "七脉轮阵",
                cardCount: 7,
                description: "对应七个脉轮能量中心，深度解读健康状况",
                useCase: "健康占卜、能量调整",
                difficulty: "专业"
            ),
            EncyclopediaSpread(
                name: "二择一阵",
                cardCount: 6,
                description: "帮助在两个选择间做出明智决定",
                useCase: "决策占卜、选择咨询",
                difficulty: "入门"
            ),
            EncyclopediaSpread(
                name: "四季牌阵",
                cardCount: 4,
                description: "通过春夏秋冬四季循环，预测运势发展",
                useCase: "运势占卜、时运预测",
                difficulty: "进阶"
            )
        ]
    }
    
    // 过滤后的数据
    private var filteredCards: [EncyclopediaCard] {
        let allCards = selectedCategory == .majorArcana ? majorArcanaCards : minorArcanaCards
        return allCards.filter { card in
            let matchesSearch = searchText.isEmpty || 
                card.name.localizedCaseInsensitiveContains(searchText) ||
                card.keywords.joined().localizedCaseInsensitiveContains(searchText)
            let matchesFavorite = !showFavoritesOnly || card.isFavorite
            return matchesSearch && matchesFavorite
        }
    }
    
    private var filteredSpreads: [EncyclopediaSpread] {
        return spreadData.filter { spread in
            let matchesSearch = searchText.isEmpty || 
                spread.name.localizedCaseInsensitiveContains(searchText) ||
                spread.description.localizedCaseInsensitiveContains(searchText)
            let matchesFavorite = !showFavoritesOnly || spread.isFavorite
            return matchesSearch && matchesFavorite
        }
    }
    
    var body: some View {
        ZStack {
            // 背景渐变 - 与历史页面保持一致
            LinearGradient(
                colors: [
                    Color.hex("1A1A1A"),
                    Color.hex("1A1A1A")
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()
            
            VStack(spacing: 0) {
                // 搜索栏
                searchBar
                
                // 分类选择器和筛选器
                categorySection
                
                // 内容区域
                ScrollView {
                    if selectedCategory == .spreads {
                        // 牌阵列表
                        LazyVStack(spacing: 12) {
                            ForEach(filteredSpreads) { spread in
                                spreadCell(spread)
                            }
                        }
                        .padding(16)
                    } else {
                        // 卡牌网格
                        LazyVGrid(columns: [
                            GridItem(.flexible()),
                            GridItem(.flexible())
                        ], spacing: 16) {
                            ForEach(filteredCards) { card in
                                cardCell(card)
                            }
                        }
                        .padding(16)
                    }
                }
            }
        }
        .navigationTitle("塔罗图鉴")
        .navigationBarTitleDisplayMode(.large)
        .toolbarBackground(.hidden, for: .navigationBar)
        .toolbarColorScheme(.dark, for: .navigationBar)
        .onAppear {
            setupNavigationAppearance()
        }
        .navigationDestination(item: $selectedCard) { card in
            CardDetailView(card: card)
        }
        .navigationDestination(item: $selectedSpread) { spread in
            SpreadDetailView(spread: spread)
        }
    }
    
    /// 搜索栏
    private var searchBar: some View {
        HStack {
            HStack {
                Image(systemName: "magnifyingglass")
                    .foregroundColor(Color.hex("B0B0B0"))
                
                TextField("搜索卡牌、牌阵或关键词", text: $searchText)
                    .textFieldStyle(PlainTextFieldStyle())
                    .foregroundColor(Color.hex("FFFFFF"))
                
                if !searchText.isEmpty {
                    Button {
                        searchText = ""
                    } label: {
                        Image(systemName: "xmark.circle.fill")
                            .foregroundColor(Color.hex("B0B0B0"))
                    }
                }
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .background(Color.hex("2D2D2D"))
            .cornerRadius(10)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 8)
    }
    
    /// 分类和筛选区域
    private var categorySection: some View {
        VStack(spacing: 8) {
            // 分类选择器和收藏按钮
            HStack {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 16) {
                        ForEach(Category.allCases, id: \.self) { category in
                            categoryButton(category)
                        }
                        
                        // 收藏按钮 - 与分类按钮样式保持一致
                        Button(action: {
                            withAnimation {
                                showFavoritesOnly.toggle()
                            }
                        }) {
                            HStack(spacing: 8) {
                                Image(systemName: showFavoritesOnly ? "heart.fill" : "heart")
                                Text("收藏")
                            }
                            .font(.subheadline)
                            .fontWeight(.medium)
                            .padding(.horizontal, 16)
                            .padding(.vertical, 10)
                            .background(showFavoritesOnly ?
                                       Color(hex: "7B2CBF") :
                                        Color.hex("242424"))
                            .foregroundColor(showFavoritesOnly ?
                                           Color.white :
                                            Color.hex("E0E0E0"))
                            .cornerRadius(25)
                            
                        }
                    }
                    .padding(.horizontal, 16)
                }
            }
        }
        .padding(.vertical, 8)
        .background(Color.clear)
        .shadow(color: Color.black.opacity(0.3), radius: 4, y: 2)
    }
    
    /// 分类按钮
    private func categoryButton(_ category: Category) -> some View {
        Button(action: {
            withAnimation {
                selectedCategory = category
            }
        }) {
            HStack(spacing: 8) {
                Image(systemName: category.icon)
                Text(category.rawValue)
            }
            .font(.subheadline)
            .fontWeight(.medium)
            .padding(.horizontal, 16)
            .padding(.vertical, 10)
            .background(selectedCategory == category ?
                       Color(hex: "7B2CBF") :
                        Color.hex("242424"))
            .foregroundColor(selectedCategory == category ?
                           Color.white :
                            Color.hex("E0E0E0"))
            .cornerRadius(25)

        }
    }
    
    /// 卡牌单元格
    private func cardCell(_ card: EncyclopediaCard) -> some View {
        Button(action: {
            selectedCard = card
        }) {
            VStack(alignment: .leading, spacing: 8) {
                // 卡牌图片占位
                Rectangle()
                    .fill(
                        LinearGradient(
                            colors: [Color(hex: "7B2CBF").opacity(0.3), Color(hex: "9D4EDD").opacity(0.3)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .aspectRatio(2/3, contentMode: .fit)
                    .cornerRadius(8)
                    .overlay(
                        VStack {
                            Image(systemName: card.category == .majorArcana ? "sparkles" : "suit.club.fill")
                                .font(.system(size: 24))
                                .foregroundColor(Color(hex: "7B2CBF"))
                            
                            Text("\(card.number)")
                                .font(.caption)
                                .fontWeight(.medium)
                                .foregroundColor(Color(hex: "7B2CBF"))
                        }
                    )
                    .overlay(
                        // 收藏标记
                        VStack {
                            HStack {
                                Spacer()
                                if card.isFavorite {
                                    Image(systemName: "heart.fill")
                                        .font(.caption)
                                        .foregroundColor(Color.red)
                                        .padding(6)
                                        .background(Color.white.opacity(0.9))
                                        .clipShape(Circle())
                                }
                            }
                            Spacer()
                        }
                        .padding(8)
                    )
                
                // 卡牌信息
                VStack(alignment: .leading, spacing: 4) {
                    Text(card.name)
                        .font(.subheadline)
                        .fontWeight(.semibold)
                        .foregroundColor(Color.hex("FFFFFF"))
                        .lineLimit(1)
                    
                    Text(card.displayNumber)
                        .font(.caption)
                        .foregroundColor(Color.hex("E0E0E0"))
                    
                    // 关键词标签
                    LazyVGrid(columns: [GridItem(.flexible())], spacing: 2) {
                        ForEach(Array(card.keywords.prefix(2)), id: \.self) { keyword in
                            Text(keyword)
                                .font(.caption2)
                                .foregroundColor(Color(hex: "7B2CBF"))
                                .padding(.horizontal, 6)
                                .padding(.vertical, 2)
                                .background(Color(hex: "7B2CBF").opacity(0.1))
                                .cornerRadius(8)
                        }
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            .padding(12)
            .background(Color.hex("242424"))
            .cornerRadius(12)
            .shadow(color: Color.black.opacity(0.3), radius: 8, x: 0, y: 4)
        }
        .buttonStyle(PlainButtonStyle())
    }
    
    /// 牌阵单元格
    private func spreadCell(_ spread: EncyclopediaSpread) -> some View {
        Button(action: {
            selectedSpread = spread
        }) {
            HStack(spacing: 16) {
                // 牌阵图标
                VStack {
                    Image(systemName: "square.grid.3x3.fill")
                        .font(.system(size: 24))
                        .foregroundColor(Color(hex: "7B2CBF"))
                    
                    Text("\(spread.cardCount)张")
                        .font(.caption2)
                        .foregroundColor(Color.hex("E0E0E0"))
                }
                .frame(width: 60, height: 60)
                .background(Color(hex: "7B2CBF").opacity(0.1))
                .cornerRadius(12)
                
                // 牌阵信息
                VStack(alignment: .leading, spacing: 6) {
                    HStack {
                        Text(spread.name)
                            .font(.headline)
                            .fontWeight(.semibold)
                            .foregroundColor(Color.hex("FFFFFF"))
                        
                        Spacer()
                        
                        // 收藏按钮
                        if spread.isFavorite {
                            Image(systemName: "heart.fill")
                                .font(.caption)
                                .foregroundColor(Color.red)
                        }
                    }
                    
                    Text(spread.description)
                        .font(.caption)
                        .foregroundColor(Color.hex("E0E0E0"))
                        .lineLimit(2)
                    
                    Text("适用于：\(spread.useCase)")
                        .font(.caption2)
                        .foregroundColor(Color(hex: "7B2CBF"))
                        .padding(.top, 2)
                }
                
                Spacer()
            }
            .padding(16)
            .background(Color.hex("242424"))
            .cornerRadius(12)
            .shadow(color: Color.black.opacity(0.3), radius: 8, x: 0, y: 4)
        }
        .buttonStyle(PlainButtonStyle())
    }
    

}

// MARK: - 预览
struct EncyclopediaView_Previews: PreviewProvider {
    static var previews: some View {
        NavigationStack {
            EncyclopediaView()
        }
    }
} 