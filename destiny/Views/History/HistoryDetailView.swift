import SwiftUI
import SwiftData

/// 历史详情页面
struct HistoryDetailView: View {
    let history: ReadingHistory
    
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    
    // 状态管理
    @State private var isFavorite: Bool = false
    @State private var showingShareSheet = false
    @State private var showingDeleteAlert = false
    @State private var selectedCard: TarotCard?
    @State private var showingCardDetail = false
    @State private var shareImage: UIImage?
    
    // 重新生成的卡牌数据
    @State private var tarotCards: [TarotCard] = []
    
    // 牌阵信息
    private var spread: Spread {
        Spread(
            name: history.spreadName,
            cardCount: history.cardPreviews.count,
            description: getSpreadDescription(for: history.spreadName),
            structure: getSpreadStructure(for: history.spreadName),
            useCase: getSpreadUseCase(for: history.spreadName)
        )
    }
    
    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                // 历史信息头部
                historyHeaderSection
                
                // 卡牌结果展示
                cardsResultSection
                
                // 解读内容
                interpretationSection
                
                // 操作按钮
                actionButtonsSection
            }
            .padding(.horizontal, 16)
            .padding(.bottom, 20)
        }
        .navigationTitle("占卜详情")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                favoriteButton
            }
        }
        .onAppear {
            setupTarotCards()
        }
        .sheet(isPresented: $showingShareSheet) {
            if let shareImage = shareImage {
                ShareSheet(activityItems: [shareImage])
            }
        }
        .sheet(isPresented: $showingCardDetail) {
            if let selectedCard = selectedCard {
                CardDetailModal(card: selectedCard, spread: spread)
            }
        }
        .alert("确认删除", isPresented: $showingDeleteAlert) {
            Button("取消", role: .cancel) { }
            Button("删除", role: .destructive) {
                deleteHistory()
            }
        } message: {
            Text("删除后无法恢复，确定要删除这条历史记录吗？")
        }
        .toolbar(.hidden, for: .tabBar) // 隐藏底部TabBar
    }
    
    // MARK: - 视图组件
    
    /// 历史信息头部
    private var historyHeaderSection: some View {
        VStack(spacing: 16) {
            // 日期和牌阵信息
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text("占卜时间")
                        .font(.caption)
                        .foregroundColor(Color.hex("B0B0B0"))
                    
                    Text(history.date, style: .date)
                        .font(.headline)
                        .foregroundColor(Color.hex("FFFFFF"))
                }
                
                Spacer()
                
                VStack(alignment: .trailing, spacing: 4) {
                    Text("牌阵类型")
                        .font(.caption)
                        .foregroundColor(Color.hex("B0B0B0"))
                    
                    Text(history.spreadName)
                        .font(.headline)
                        .foregroundColor(Color.hex("7B2CBF"))
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(Color.hex("F8F9FA"))
            )
            
            // 占卜问题
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Text("占卜问题")
                        .font(.subheadline)
                        .fontWeight(.semibold)
                        .foregroundColor(Color.hex("FFFFFF"))
                    
                    Spacer()
                }
                
                Text(history.question)
                    .font(.body)
                    .foregroundColor(Color.hex("E0E0E0"))
                    .multilineTextAlignment(.leading)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(Color.hex("F8F9FA"))
            )
        }
    }
    
    /// 卡牌结果展示
    private var cardsResultSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("卡牌结果")
                .font(.headline)
                .foregroundColor(Color.hex("FFFFFF"))
            
            // 动态网格布局
            LazyVGrid(columns: gridColumns, spacing: 16) {
                ForEach(Array(tarotCards.enumerated()), id: \.element.id) { index, card in
                    CardView(
                        card: card,
                        index: index,
                        isAnimating: true
                    ) {
                        selectedCard = card
                        showingCardDetail = true
                    }
                }
            }
            .padding(.horizontal, 8)
        }
    }
    
    /// 解读内容
    private var interpretationSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("占卜解读")
                .font(.headline)
                .foregroundColor(Color.hex("FFFFFF"))
            
            // 整体解读
            VStack(alignment: .leading, spacing: 12) {
                Text("整体解读")
                    .font(.subheadline)
                    .fontWeight(.semibold)
                    .foregroundColor(Color.hex("7B2CBF"))
                
                Text(getOverallInterpretation())
                    .font(.body)
                    .foregroundColor(Color.hex("E0E0E0"))
                    .lineSpacing(4)
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(Color.hex("7B2CBF").opacity(0.05))
            )
            
            // 建议与启示
            VStack(alignment: .leading, spacing: 12) {
                Text("建议与启示")
                    .font(.subheadline)
                    .fontWeight(.semibold)
                    .foregroundColor(Color.hex("FFD700"))
                
                Text(getAdvice())
                    .font(.body)
                    .foregroundColor(Color.hex("E0E0E0"))
                    .lineSpacing(4)
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(Color.hex("FFD700").opacity(0.05))
            )
        }
    }
    
    /// 操作按钮区域
    private var actionButtonsSection: some View {
        VStack(spacing: 16) {
            HStack(spacing: 16) {
                // 分享按钮
                shareButton
                
                // 重新解读按钮
                reinterpretButton
            }
            
            // 删除记录按钮
            deleteButton
        }
    }
    
    /// 分享按钮
    private var shareButton: some View {
        Button(action: shareReading) {
            HStack {
                Image(systemName: "square.and.arrow.up")
                Text("分享结果")
            }
            .frame(maxWidth: .infinity)
            .frame(height: 50)
            .foregroundColor(.white)
            .background(shareButtonGradient)
            .cornerRadius(12)
        }
        .buttonStyle(ScaleButtonStyle())
    }
    
    /// 重新解读按钮
    private var reinterpretButton: some View {
        Button(action: reinterpretReading) {
            HStack {
                Image(systemName: "arrow.clockwise")
                Text("重新解读")
            }
            .frame(maxWidth: .infinity)
            .frame(height: 50)
            .foregroundColor(Color.hex("7B2CBF"))
            .background(reinterpretButtonBackground)
            .cornerRadius(12)
        }
        .buttonStyle(ScaleButtonStyle())
    }
    
    /// 删除记录按钮
    private var deleteButton: some View {
        Button(action: { showingDeleteAlert = true }) {
            HStack {
                Image(systemName: "trash")
                Text("删除记录")
            }
            .frame(maxWidth: .infinity)
            .frame(height: 50)
            .foregroundColor(.white)
            .background(deleteButtonBackground)
            .cornerRadius(12)
        }
        .buttonStyle(ScaleButtonStyle())
    }
    
    /// 收藏按钮
    private var favoriteButton: some View {
        Button(action: toggleFavorite) {
            Image(systemName: isFavorite ? "heart.fill" : "heart")
                .foregroundColor(isFavorite ? Color.hex("FFD700") : Color.hex("999999"))
                .scaleEffect(isFavorite ? 1.2 : 1.0)
                .animation(.spring(response: 0.3, dampingFraction: 0.6), value: isFavorite)
        }
    }
    
    // MARK: - 样式定义
    
    /// 分享按钮渐变
    private var shareButtonGradient: LinearGradient {
        LinearGradient(
            gradient: Gradient(colors: [
                Color.hex("7B2CBF"),
                Color.hex("9D4EDD")
            ]),
            startPoint: .leading,
            endPoint: .trailing
        )
    }
    
    /// 重新解读按钮背景
    private var reinterpretButtonBackground: some View {
        RoundedRectangle(cornerRadius: 12)
            .stroke(Color.hex("7B2CBF"), lineWidth: 2)
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(Color.hex("7B2CBF").opacity(0.05))
            )
    }
    
    /// 删除按钮背景
    private var deleteButtonBackground: LinearGradient {
        LinearGradient(
            gradient: Gradient(colors: [
                Color.hex("FF6B6B"),
                Color.hex("FF5252")
            ]),
            startPoint: .leading,
            endPoint: .trailing
        )
    }
    
    /// 网格配置
    private var gridColumns: [GridItem] {
        let columns: Int
        switch spread.name {
        case "圣三角":
            columns = 3
        case "四元素阵", "四季牌阵", "二择一阵":
            columns = 2
        case "七脉轮阵":
            columns = 1
        default:
            columns = 2
        }
        
        return Array(repeating: GridItem(.flexible(), spacing: 16), count: columns)
    }
    
    // MARK: - 业务逻辑
    
    /// 初始化塔罗牌数据
    private func setupTarotCards() {
        tarotCards = history.cardPreviews.enumerated().map { index, cardName in
            TarotCard(
                name: cardName,
                meaning: getCardMeaning(for: cardName, in: spread, at: index),
                keywords: getCardKeywords(for: cardName),
                position: getPositionMeaning(for: spread, at: index)
            )
        }
    }
    
    /// 分享占卜结果
    private func shareReading() {
        let shareView = HistoryShareImageView(spread: spread, cards: tarotCards, date: history.date, question: history.question)
        let renderer = ImageRenderer(content: shareView)
        renderer.scale = 3.0
        
        if let image = renderer.uiImage {
            shareImage = image
            showingShareSheet = true
        }
    }
    
    /// 重新解读
    private func reinterpretReading() {
        // 导航到占卜主页，开始新的占卜
        // 这里可以通过NotificationCenter或者环境对象来通知主页面切换到占卜tab
        dismiss()
    }
    
    /// 切换收藏状态
    private func toggleFavorite() {
        withAnimation(.spring(response: 0.3, dampingFraction: 0.6)) {
            isFavorite.toggle()
        }
        
        // 触觉反馈
        let impactFeedback = UIImpactFeedbackGenerator(style: .light)
        impactFeedback.impactOccurred()
        
        // TODO: 保存收藏状态到数据库
    }
    
    /// 删除历史记录
    private func deleteHistory() {
        modelContext.delete(history)
        try? modelContext.save()
        dismiss()
    }
    
    /// 获取牌阵描述
    private func getSpreadDescription(for spreadName: String) -> String {
        switch spreadName {
        case "圣三角":
            return "简单而深入的时间维度分析"
        case "四元素阵":
            return "全面分析四大元素的平衡状态"
        case "七脉轮阵":
            return "深入了解身心灵的能量状态"
        case "二择一阵":
            return "帮助做出重要人生选择"
        case "四季牌阵":
            return "揭示人生四季的发展规律"
        default:
            return "专业的塔罗牌占卜分析"
        }
    }
    
    /// 获取牌阵结构
    private func getSpreadStructure(for spreadName: String) -> String {
        switch spreadName {
        case "圣三角":
            return "过去 - 现在 - 未来"
        case "四元素阵":
            return "风 - 火 - 土 - 水"
        case "七脉轮阵":
            return "海底轮 → 顶轮"
        case "二择一阵":
            return "选择A vs 选择B"
        case "四季牌阵":
            return "春 - 夏 - 秋 - 冬"
        default:
            return "专业牌阵布局"
        }
    }
    
    /// 获取牌阵用途
    private func getSpreadUseCase(for spreadName: String) -> String {
        switch spreadName {
        case "圣三角":
            return "适合感情发展和时间分析"
        case "四元素阵":
            return "适合事业规划和全面分析"
        case "七脉轮阵":
            return "适合健康状况和能量分析"
        case "二择一阵":
            return "适合重要决策和选择分析"
        case "四季牌阵":
            return "适合运势发展和周期分析"
        default:
            return "适合综合性占卜分析"
        }
    }
    
    /// 获取卡牌含义
    private func getCardMeaning(for cardName: String, in spread: Spread, at index: Int) -> String {
        let position = getPositionMeaning(for: spread, at: index)
        let baseMeaning = TarotCardData.baseMeanings[cardName] ?? "探索内心的声音，寻找属于自己的道路。"
        return "在\(position)的位置上，\(cardName)代表着：\(baseMeaning)"
    }
    
    /// 获取卡牌关键词
    private func getCardKeywords(for cardName: String) -> [String] {
        return TarotCardData.keywords[cardName] ?? ["探索", "成长", "智慧"]
    }
    
    /// 获取位置含义
    private func getPositionMeaning(for spread: Spread, at index: Int) -> String {
        switch spread.name {
        case "圣三角":
            return ["过去", "现在", "未来"][safe: index] ?? "第\(index + 1)张"
        case "四元素阵":
            return ["风元素（思想）", "火元素（行动）", "土元素（物质）", "水元素（情感）"][safe: index] ?? "第\(index + 1)张"
        case "七脉轮阵":
            return ["海底轮", "脐轮", "太阳轮", "心轮", "喉轮", "眉心轮", "顶轮"][safe: index] ?? "第\(index + 1)张"
        case "二择一阵":
            let positions = ["选择A优势", "选择A挑战", "选择A结果", "选择B优势", "选择B挑战", "选择B结果"]
            return positions[safe: index] ?? "第\(index + 1)张"
        case "四季牌阵":
            return ["春（开始）", "夏（发展）", "秋（收获）", "冬（总结）"][safe: index] ?? "第\(index + 1)张"
        default:
            return "第\(index + 1)张"
        }
    }
    
    /// 获取整体解读
    private func getOverallInterpretation() -> String {
        switch spread.name {
        case "圣三角":
            return "从时间的维度来看，您的过去经历为现在奠定了基础，而现在的选择将直接影响未来的发展。这三张牌揭示了一个完整的时间循环，提醒您要从过去学习，把握现在，展望未来。"
        case "四元素阵":
            return "四大元素的平衡显示了您当前生活的全貌。风元素代表您的思考模式，火元素反映您的行动力，土元素显示物质基础，水元素揭示情感状态。这个牌阵提醒您要在各个层面保持平衡。"
        case "七脉轮阵":
            return "七个脉轮的状态反映了您身心灵的整体健康。从基础的安全感到最高的灵性觉知，每个层面都需要关注和平衡。这个牌阵指引您从根本上调整自己的能量状态。"
        case "二择一阵":
            return "面对重要的选择时，这个牌阵为您展示了两个选项的全貌。通过对比两个选择的优势、挑战和可能结果，您可以更清晰地看到哪条道路更适合您的发展。"
        case "四季牌阵":
            return "如同自然的四季循环，您的人生也有不同的阶段和节奏。这个牌阵显示了一个完整的发展周期，提醒您要顺应时节，在适当的时机做适当的事情。"
        default:
            return "这次占卜为您揭示了当前情况的深层含义。每张牌都承载着重要的信息，需要您用心感受和理解。相信您的直觉，它会引导您找到正确的方向。"
        }
    }
    
    /// 获取建议
    private func getAdvice() -> String {
        switch spread.name {
        case "圣三角":
            return "建议您：1. 从过去的经验中汲取智慧；2. 把握当下的机会和挑战；3. 为未来做好准备和规划。记住，时间是流动的，每个当下都是创造未来的机会。"
        case "四元素阵":
            return "建议您：1. 平衡理性思考与直觉感受；2. 将想法转化为具体行动；3. 关注物质基础的同时不忽视精神需求；4. 保持情感的稳定和流动。"
        case "七脉轮阵":
            return "建议您：1. 加强身体锻炼，巩固根基；2. 培养创造力和情感表达；3. 提升个人意志力；4. 开放心境，学会爱与被爱；5. 诚实沟通；6. 发展直觉和洞察力；7. 追求精神成长。"
        case "二择一阵":
            return "建议您：1. 仔细权衡两个选择的利弊；2. 考虑长远影响而非短期利益；3. 倾听内心的声音；4. 寻求信任的人的建议；5. 做出决定后要坚定执行。"
        case "四季牌阵":
            return "建议您：1. 春季时积极开始新计划；2. 夏季时全力发展和成长；3. 秋季时收获成果并感恩；4. 冬季时休息反思，为下一个循环做准备。"
        default:
            return "相信这次占卜带给您的启示，将其融入到日常生活中。保持开放的心态，勇敢面对挑战，您会找到属于自己的道路。"
        }
    }
}

// MARK: - 历史专用分享图片视图

/// 历史分享图片视图
struct HistoryShareImageView: View {
    let spread: Spread
    let cards: [TarotCard]
    let date: Date
    let question: String
    
    var body: some View {
        VStack(spacing: 20) {
            shareImageHeader
            shareImageCards
            shareImageFooter
        }
        .frame(width: 300, height: 500)
        .background(
            LinearGradient(
                gradient: Gradient(colors: [
                    Color.hex("2D2D2D"),
                    Color.hex("3A3A3A")
                ]),
                startPoint: .top,
                endPoint: .bottom
            )
        )
    }
    
    // 分享图片头部
    private var shareImageHeader: some View {
        VStack(spacing: 12) {
            Text("塔罗占卜结果")
                .font(.title2)
                .fontWeight(.bold)
                .foregroundColor(Color.hex("FFFFFF"))
            
            Text(spread.name)
                .font(.headline)
                .foregroundColor(Color.hex("7B2CBF"))
            
            Text(date.formatted(.dateTime.locale(.init(identifier: "zh_CN"))))
                .font(.caption)
                .foregroundColor(Color.hex("B0B0B0"))
            
            Text(question)
                .font(.caption)
                .foregroundColor(Color.hex("E0E0E0"))
                .multilineTextAlignment(.center)
                .lineLimit(2)
                .padding(.horizontal, 20)
        }
    }
    
    // 分享图片卡牌
    private var shareImageCards: some View {
        LazyVGrid(columns: shareGridColumns, spacing: 8) {
            ForEach(Array(cards.enumerated()), id: \.element.id) { index, card in
                HistoryShareCardView(card: card)
            }
        }
        .padding(.horizontal, 20)
    }
    
    // 分享图片底部
    private var shareImageFooter: some View {
        VStack(spacing: 8) {
            Text("✨ Destiny塔罗占卜 ✨")
                .font(.caption)
                .foregroundColor(Color.hex("7B2CBF"))
            
            Text("探索命运的奥秘")
                .font(.caption2)
                .foregroundColor(Color.hex("B0B0B0"))
        }
    }
    
    // 分享网格配置
    private var shareGridColumns: [GridItem] {
        let columns: Int
        switch spread.name {
        case "圣三角":
            columns = 3
        case "四元素阵", "四季牌阵", "二择一阵":
            columns = 2
        case "七脉轮阵":
            columns = 1
        default:
            columns = 2
        }
        
        return Array(repeating: GridItem(.flexible(), spacing: 8), count: columns)
    }
}

/// 历史分享用卡牌视图
struct HistoryShareCardView: View {
    let card: TarotCard
    
    var body: some View {
        VStack(spacing: 4) {
            RoundedRectangle(cornerRadius: 8)
                .fill(
                    LinearGradient(
                        gradient: Gradient(colors: [
                            Color.hex("7B2CBF").opacity(0.1),
                            Color.hex("9D4EDD").opacity(0.1)
                        ]),
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .frame(height: 60)
                .overlay(
                    VStack(spacing: 2) {
                        Image(systemName: "sparkles")
                            .font(.caption)
                            .foregroundColor(Color.hex("7B2CBF"))
                        
                        Text(card.name)
                            .font(.caption2)
                            .foregroundColor(Color.hex("FFFFFF"))
                            .lineLimit(1)
                    }
                )
            
            Text(card.position)
                .font(.caption2)
                .foregroundColor(Color.hex("E0E0E0"))
                .lineLimit(1)
        }
    }
}

// MARK: - 辅助扩展
// Array的safe subscript扩展已在ResultView中定义，无需重复

// MARK: - 预览
struct HistoryDetailView_Previews: PreviewProvider {
    static var previews: some View {
        let config = ModelConfiguration(isStoredInMemoryOnly: true)
        let container = try! ModelContainer(for: ReadingHistory.self, configurations: config)
        
        let history = ReadingHistory(
            spreadName: "圣三角",
            question: "我的感情发展如何？",
            cardPreviews: ["愚者", "魔术师", "女祭司"]
        )
        
        return NavigationStack {
            HistoryDetailView(history: history)
        }
        .modelContainer(container)
    }
} 