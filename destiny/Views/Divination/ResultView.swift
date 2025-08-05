import SwiftUI
import SwiftData
import UIKit

/// 塔罗牌数据模型
struct TarotCard: Identifiable, Hashable {
    let id = UUID()
    let name: String
    let meaning: String
    let keywords: [String]
    let position: String // 在牌阵中的位置含义
    
    func hash(into hasher: inout Hasher) {
        hasher.combine(id)
    }
    
    static func == (lhs: TarotCard, rhs: TarotCard) -> Bool {
        lhs.id == rhs.id
    }
}

/// 占卜记录模型
struct ReadingRecord: Identifiable, Hashable {
    let id = UUID()
    let date: Date
    let spread: Spread
    let cards: [TarotCard]
    var isFavorite: Bool
    let question: String
    
    func hash(into hasher: inout Hasher) {
        hasher.combine(id)
    }
    
    static func == (lhs: ReadingRecord, rhs: ReadingRecord) -> Bool {
        lhs.id == rhs.id
    }
}

/// 结果展示页面
struct ResultView: View {
    let spread: Spread
    let drawnCards: [String]
    let question: String // 新增：占卜问题参数
    let divinationType: String // AI服务：占卜类型
    
    @Environment(\.modelContext) private var modelContext // SwiftData上下文
    @Environment(\.dismiss) private var dismiss // 用于返回导航
    
    // 状态管理
    @State private var selectedCard: TarotCard?
    @State private var showingCardDetail = false
    @State private var showingShareSheet = false
    @State private var shareImage: UIImage?
    @State private var isFavorite = false
    @State private var animatedCards: Set<Int> = []
    
    // AI服务管理
    @StateObject private var aiService = AIService()
    
    // 历史记录引用（用于更新AI解读内容）
    @State private var currentHistoryRecord: ReadingHistory?
    
    // 生成完整的塔罗牌数据
    private var tarotCards: [TarotCard] {
        drawnCards.enumerated().map { index, cardName in
            TarotCard(
                name: cardName,
                meaning: getCardMeaning(for: cardName, in: spread, at: index),
                keywords: getCardKeywords(for: cardName),
                position: getPositionMeaning(for: spread, at: index)
            )
        }
    }
    
    // 动态网格列数（根据牌阵类型调整）
    private var gridColumns: [GridItem] {
        switch spread.name {
        case "圣三角":
            return [GridItem(.flexible()), GridItem(.flexible()), GridItem(.flexible())]
        case "四元素阵", "四季牌阵":
            return [GridItem(.flexible()), GridItem(.flexible())]
        case "二择一阵":
            return [GridItem(.flexible()), GridItem(.flexible())]
        case "七脉轮阵":
            return [GridItem(.flexible())]
        default:
            return [GridItem(.flexible()), GridItem(.flexible())]
        }
    }
    
    var body: some View {
        ZStack(alignment: .bottom) { // 使用ZStack来实现按钮悬浮
        ScrollView {
            VStack(spacing: 24) {
                // 顶部信息区域
                headerSection
                
                // 卡牌展示区域
                cardsSection
                
                // 整体解读区域
                interpretationSection
                
                    // 添加底部空间以防止按钮遮挡内容
                    Spacer(minLength: 100)
            }
            .padding(.horizontal, 20)
            }
            
            // 操作按钮区域，固定在底部
            VStack(spacing: 0) {
                // 渐变背景，创造融合效果
                LinearGradient(
                    gradient: Gradient(
                        colors: [
                            Color.hex("1A1A1A").opacity(0),
                            Color.hex("1A1A1A")
                        ]
                    ),
                    startPoint: .top,
                    endPoint: .bottom
                )
                .frame(height: 20)
                
                // 按钮区域
                actionButtonsSection
                    .padding(.horizontal, 20)
                    .padding(.bottom, 20)
                    .background(Color.hex("1A1A1A"))
            }
        }
        .navigationTitle("占卜结果")
        .navigationBarTitleDisplayMode(.inline)
        .navigationBarBackButtonHidden(true)
        .toolbar {
            ToolbarItem(placement: .navigationBarLeading) {
                Button(action: {
                    print("🔘 返回按钮被点击")
                    returnToHome()
                }) {
                    HStack(spacing: 4) {
                        Image(systemName: "chevron.left")
                            .font(.system(size: 16, weight: .medium))
                        Text("返回首页")
                            .font(.system(size: 16, weight: .medium))
                    }
                    .foregroundColor(Color.hex("7B2CBF"))
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(Color.clear)
                    .contentShape(Rectangle())
                }
                .buttonStyle(PlainButtonStyle())
            }
            
            ToolbarItem(placement: .navigationBarTrailing) {
                Button(action: toggleFavorite) {
                    Image(systemName: isFavorite ? "heart.fill" : "heart")
                        .foregroundColor(isFavorite ? Color.hex("FF69B4") : Color.hex("666666"))
                        .scaleEffect(isFavorite ? 1.2 : 1.0)
                        .animation(.spring(response: 0.3, dampingFraction: 0.6), value: isFavorite)
                }
            }
        }
        .onAppear {
            initializeAnimations()
            saveToHistory()
            requestAIInterpretation()
        }
        .onReceive(aiService.$isLoading) { isLoading in
            // 当AI解读完成时，自动更新历史记录
            if !isLoading && !aiService.interpretationContent.isEmpty {
                updateHistoryWithAIInterpretation(aiService.interpretationContent)
            }
        }
        .sheet(isPresented: $showingCardDetail) {
            if let card = selectedCard {
                CardDetailModal(card: card, spread: spread)
            }
        }
        .sheet(isPresented: $showingShareSheet) {
            if let image = shareImage {
                ShareSheet(activityItems: [image])
            }
        }
        .toolbar(.hidden, for: .tabBar)
    }
    
    // MARK: - 视图组件
    
    /// 顶部信息区域
    private var headerSection: some View {
        VStack(spacing: 16) {
            // 删除牌阵名称、描述和占卜时间，保持VStack以维持结构
            Spacer()
                .frame(height: 0) // 最小化空间占用
        }
    }
    
    /// 卡牌展示区域
    private var cardsSection: some View {
            LazyVGrid(columns: gridColumns, spacing: 16) {
                ForEach(Array(tarotCards.enumerated()), id: \.offset) { index, card in
                    CardView(
                        card: card,
                        index: index,
                        isAnimating: animatedCards.contains(index)
                    ) {
                        selectCard(card)
                }
            }
        }
    }
    
    /// 整体解读区域（AI智能解读）
    private var interpretationSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("整体解读")
                .font(.headline)
                .foregroundColor(Color.hex("FFFFFF"))
            
            VStack(alignment: .leading, spacing: 12) {
                if aiService.isLoading {
                    // AI加载状态
                    loadingView
                } else if !aiService.interpretationContent.isEmpty {
                    // AI解读内容
                    aiInterpretationView
                } else {
                    // 备用内容（网络异常时）
                    fallbackInterpretationView
                }
            }
            .padding(16)
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(Color.hex("242424"))
            )
        }
    }
    
    /// AI加载视图
    private var loadingView: some View {
        HStack(spacing: 12) {
            // 旋转加载图标
            Image(systemName: "sparkles")
                .font(.title2)
                .foregroundColor(Color.hex("7B2CBF"))
                .rotationEffect(.degrees(aiService.isLoading ? 360 : 0))
                .animation(.linear(duration: 2).repeatForever(autoreverses: false), value: aiService.isLoading)
            
            VStack(alignment: .leading, spacing: 4) {
                Text("正在解读......")
                    .font(.body)
                    .foregroundColor(.white)
                
                Text("AI正在分析您的塔罗牌")
                    .font(.caption)
                    .foregroundColor(Color.hex("B0B0B0"))
            }
            
            Spacer()
        }
    }
    
    /// AI解读内容视图
    private var aiInterpretationView: some View {
        VStack(alignment: .leading, spacing: 12) {
            // AI解读内容（支持流式更新）
            HStack(alignment: .top, spacing: 0) {
                Text(aiService.interpretationContent)
                    .font(.body)
                    .foregroundColor(.white)
                    .lineSpacing(4)
                    .multilineTextAlignment(.leading)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .animation(.easeIn(duration: 0.1), value: aiService.interpretationContent)
                
                // 流式输入光标（仅在AI还在加载时显示）
                if aiService.isLoading && !aiService.interpretationContent.isEmpty {
                    Text("▋")
                        .font(.body)
                        .foregroundColor(Color.hex("FFD700"))
                        .opacity(aiService.isLoading ? 1 : 0)
                        .animation(.easeInOut(duration: 0.8).repeatForever(autoreverses: true), value: aiService.isLoading)
                }
            }
            
            // AI标识
            HStack {
                Image(systemName: "brain")
                    .font(.caption)
                    .foregroundColor(Color.hex("7B2CBF"))
                
                Text("AI智能解读")
                    .font(.caption)
                    .foregroundColor(Color.hex("7B2CBF"))
                
                Spacer()
                
                // 如果还在加载，显示加载状态
                if aiService.isLoading {
                    HStack(spacing: 4) {
                        Text("解读中")
                            .font(.caption)
                            .foregroundColor(Color.hex("9D4EDD"))
                        
                        Image(systemName: "ellipsis")
                            .font(.caption)
                            .foregroundColor(Color.hex("9D4EDD"))
                            .opacity(aiService.isLoading ? 0.3 : 1)
                            .animation(.easeInOut(duration: 1.2).repeatForever(autoreverses: true), value: aiService.isLoading)
                    }
                }
            }
            .padding(.top, 8)
        }
    }
    
    /// 备用解读内容视图
    private var fallbackInterpretationView: some View {
            VStack(alignment: .leading, spacing: 12) {
                Text(getOverallInterpretation())
                    .font(.body)
                    .foregroundColor(.white)
                    .lineSpacing(4)
                
                Text("建议与启示")
                    .font(.subheadline)
                    .fontWeight(.semibold)
                    .foregroundColor(Color.hex("7B2CBF"))
                    .padding(.top, 8)
                
                Text(getAdvice())
                    .font(.body)
                    .foregroundColor(.white)
                    .lineSpacing(4)
        }
    }
    
    /// 操作按钮区域
    private var actionButtonsSection: some View {
        VStack(spacing: 16) {
            HStack(spacing: 16) {
                shareButton
                saveButton
            }
            // 返回功能已移至导航栏左上角按钮
        }
    }
    
    // 分享按钮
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
    
    // 保存按钮
    private var saveButton: some View {
        Button(action: saveToPhotos) {
            HStack {
                Image(systemName: "photo.badge.plus")
                Text("保存图片")
            }
            .frame(maxWidth: .infinity)
            .frame(height: 50)
            .foregroundColor(Color.hex("7B2CBF"))
            .background(saveButtonBackground)
        }
        .buttonStyle(ScaleButtonStyle())
    }
    
    // 注意：返回功能已移至导航栏，无需重新占卜按钮避免重复触发动画
    
    // 按钮背景样式
    private var shareButtonGradient: some View {
        LinearGradient(
            gradient: Gradient(colors: [
                Color.hex("7B2CBF"),
                Color.hex("9D4EDD")
            ]),
            startPoint: .leading,
            endPoint: .trailing
        )
    }
    
    private var saveButtonBackground: some View {
        RoundedRectangle(cornerRadius: 12)
            .stroke(Color.hex("7B2CBF"), lineWidth: 2)
    }
    
    // 注意：保持简洁的按钮样式设计
    
    // MARK: - 方法实现
    
    /// 初始化动画状态
    private func initializeAnimations() {
        // 延迟启动卡牌出现动画
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
            for index in 0..<self.drawnCards.count {
                DispatchQueue.main.asyncAfter(deadline: .now() + Double(index) * 0.2) {
                    withAnimation(.spring(response: 0.6, dampingFraction: 0.8)) {
                        _ = self.animatedCards.insert(index)
                    }
                }
            }
        }
    }
    
    /// 选择卡牌
    private func selectCard(_ card: TarotCard) {
        selectedCard = card
        showingCardDetail = true
        
        // 触觉反馈
        let impactFeedback = UIImpactFeedbackGenerator(style: .medium)
        impactFeedback.impactOccurred()
    }
    
    /// 切换收藏状态
    private func toggleFavorite() {
        withAnimation(.spring(response: 0.3, dampingFraction: 0.6)) {
            isFavorite.toggle()
        }
        
        // 触觉反馈
        let impactFeedback = UIImpactFeedbackGenerator(style: .light)
        impactFeedback.impactOccurred()
    }
    
    /// 分享占卜结果
    private func shareReading() {
        generateShareImage { image in
            shareImage = image
            showingShareSheet = true
        }
    }
    
    /// 保存到相册
    private func saveToPhotos() {
        generateShareImage { image in
            UIImageWriteToSavedPhotosAlbum(image, nil, nil, nil)
            
            // 显示保存成功提示（这里可以添加Toast提示）
            let impactFeedback = UIImpactFeedbackGenerator(style: .medium)
            impactFeedback.impactOccurred()
        }
    }
    
    /// 返回到占卜首页
    private func returnToHome() {
        // 触觉反馈
        let impactFeedback = UIImpactFeedbackGenerator(style: .medium)
        impactFeedback.impactOccurred()
        
        // 先重置所有动画状态
        withAnimation(.easeOut(duration: 0.2)) {
            animatedCards.removeAll()
        }
        
        // 延迟一帧再清空导航路径
        DispatchQueue.main.async {
            NotificationCenter.default.post(name: .returnToDivinationHome, object: nil)
        }
    }
    
    /// 保存到历史记录
    private func saveToHistory() {
        // 创建历史记录对象（先保存基础信息）
        let historyRecord = ReadingHistory(
            spreadName: spread.name,
            question: question,
            cardPreviews: drawnCards,
            isFavorite: isFavorite,
            aiInterpretation: nil, // AI解读内容待后续更新
            divinationType: divinationType
        )
        
        // 插入到SwiftData上下文
        modelContext.insert(historyRecord)
        
        // 保存当前记录引用
        currentHistoryRecord = historyRecord
        
        // 保存数据到持久化存储
        do {
            try modelContext.save()
            print("✅ 历史记录保存成功: \(spread.name) - \(question)")
        } catch {
            print("❌ 保存历史记录失败: \(error.localizedDescription)")
        }
    }
    
    /// 更新历史记录的AI解读内容
    private func updateHistoryWithAIInterpretation(_ interpretation: String) {
        guard let historyRecord = currentHistoryRecord else {
            print("⚠️ [ResultView] 无法找到当前历史记录引用")
            return
        }
        
        // 更新AI解读内容
        historyRecord.aiInterpretation = interpretation
        
        // 保存更新
        do {
            try modelContext.save()
            print("✅ [ResultView] AI解读内容已更新到历史记录")
        } catch {
            print("❌ [ResultView] 更新历史记录失败: \(error.localizedDescription)")
        }
    }
    
    /// 请求AI解读
    private func requestAIInterpretation() {
        print("🤖 [ResultView] 开始请求AI解读")
        print("📋 [ResultView] 占卜类型: \(divinationType)")
        print("🃏 [ResultView] 牌阵: \(spread.name)")
        print("❓ [ResultView] 问题: \(question)")
        print("🎴 [ResultView] 卡牌: \(drawnCards)")
        
        // 调用AI服务
        aiService.getTarotInterpretation(
            divinationType: divinationType,
            spreadName: spread.name,
            question: question,
            drawnCards: drawnCards
        )
    }
    
    /// 生成分享图片
    private func generateShareImage(completion: @escaping (UIImage) -> Void) {
        let renderer = ImageRenderer(content: ShareImageView(spread: spread, cards: tarotCards))
        renderer.scale = 3.0
        
        if let image = renderer.uiImage {
            completion(image)
        }
    }
    
    // MARK: - 数据处理方法
    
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

// MARK: - 卡牌视图组件

/// 单张卡牌视图
struct CardView: View {
    let card: TarotCard
    let index: Int
    let isAnimating: Bool
    let onTap: () -> Void
    
    var body: some View {
        VStack(spacing: 8) {
            cardBody
            cardPositionLabel
        }
        .onTapGesture {
            onTap()
        }
    }
    
    // 卡牌主体
    private var cardBody: some View {
        RoundedRectangle(cornerRadius: 16)
            .fill(Color.hex("242424"))
            .frame(width: 100, height: 150)
            .overlay(cardContent)
            .shadow(color: Color(hex: "9D4EDD"), radius: 8, x: 0, y: 0)
            .scaleEffect(isAnimating ? 1.0 : 0.8)
            .opacity(isAnimating ? 1.0 : 0.0)
            .animation(.spring(response: 0.6, dampingFraction: 0.8), value: isAnimating)
    }
    
    // 卡牌内容
    private var cardContent: some View {
        VStack(spacing: 8) {
            Image(systemName: "sparkles")
                .font(.title)
                .foregroundColor(.white)
            
            Text(card.name)
                .font(.system(size: 14, weight: .semibold))
                .foregroundColor(Color.hex("FFFFFF"))
                .multilineTextAlignment(.center)
                .lineLimit(2)
        }
        .padding(8)
    }
    
    // 位置说明
    private var cardPositionLabel: some View {
        Text(card.position)
            .font(.caption)
            .foregroundColor(Color.hex("E0E0E0"))
            .multilineTextAlignment(.center)
            .opacity(isAnimating ? 1.0 : 0.0)
            .animation(.easeInOut(duration: 0.5).delay(0.2), value: isAnimating)
    }
}

// MARK: - 卡牌详情弹窗

/// 卡牌详情弹窗
struct CardDetailModal: View {
    let card: TarotCard
    let spread: Spread
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 24) {
                    cardLargeImage
                    
                    // 位置说明
                    VStack(spacing: 8) {
                        Text("在牌阵中的位置")
                            .font(.headline)
                            .foregroundColor(Color.hex("FFFFFF"))
                        
                        Text(card.position)
                            .font(.subheadline)
                            .foregroundColor(Color.hex("7B2CBF"))
                            .padding(.horizontal, 16)
                            .padding(.vertical, 8)
                            .background(
                                RoundedRectangle(cornerRadius: 12)
                                    .fill(Color.hex("7B2CBF").opacity(0.1))
                            )
                    }
                    
                    // 牌义解释
                    VStack(alignment: .leading, spacing: 12) {
                        Text("牌义解释")
                            .font(.headline)
                            .foregroundColor(Color.hex("FFFFFF"))
                        
                        Text(card.meaning)
                            .font(.body)
                            .foregroundColor(Color.hex("E0E0E0"))
                            .lineSpacing(4)
                            .padding(16)
                            .background(
                                RoundedRectangle(cornerRadius: 12)
                                    .fill(Color.hex("3A3A3A"))
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 12)
                                            .stroke(Color.hex("4A4A4A"), lineWidth: 1)
                                    )
                            )
                    }
                    
                    // 关键词
                    keywordsSection(for: card)
                    
                    Spacer(minLength: 50)
                }
                .padding(20)
            }
            .navigationTitle("卡牌详情")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("完成") {
                        dismiss()
                    }
                    .foregroundColor(Color.hex("7B2CBF"))
                }
            }
        }
    }
    
    // 卡牌大图
    private var cardLargeImage: some View {
        RoundedRectangle(cornerRadius: 20)
            .fill(cardDetailGradient)
            .frame(width: 200, height: 300)
            .overlay(cardLargeContent)
            .shadow(color: Color.black.opacity(0.1), radius: 12, x: 0, y: 6)
    }
    
    // 卡牌详情渐变
    private var cardDetailGradient: LinearGradient {
        LinearGradient(
            gradient: Gradient(colors: [
                Color.hex("7B2CBF").opacity(0.1),
                Color.hex("9D4EDD").opacity(0.1)
            ]),
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }
    
    // 卡牌大图内容
    private var cardLargeContent: some View {
        VStack(spacing: 16) {
            Image(systemName: "sparkles")
                .font(.system(size: 48))
                .foregroundColor(Color.hex("7B2CBF"))
            
            Text(card.name)
                .font(.title2)
                .fontWeight(.bold)
                .foregroundColor(Color.hex("FFFFFF"))
        }
    }
    
    // 关键词部分
    private func keywordsSection(for card: TarotCard) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("关键词")
                .font(.headline)
                .foregroundColor(Color.hex("FFFFFF"))
            
            keywordsGrid(for: card)
        }
    }
    
    private func keywordsGrid(for card: TarotCard) -> some View {
        let keywordColumns = [
            GridItem(.flexible()),
            GridItem(.flexible()),
            GridItem(.flexible())
        ]
        
        return LazyVGrid(columns: keywordColumns, spacing: 8) {
            ForEach(card.keywords, id: \.self) { keyword in
                keywordTag(keyword)
            }
        }
    }
    
    private func keywordTag(_ keyword: String) -> some View {
        Text(keyword)
            .font(.caption)
            .fontWeight(.medium)
            .foregroundColor(Color.hex("7B2CBF"))
            .padding(.horizontal, 12)
            .padding(.vertical, 6)
            .background(keywordTagBackground)
    }
    
    private var keywordTagBackground: some View {
        RoundedRectangle(cornerRadius: 16)
            .stroke(Color.hex("7B2CBF"), lineWidth: 1)
    }
}

// MARK: - 分享图片视图

/// 分享图片视图
struct ShareImageView: View {
    let spread: Spread
    let cards: [TarotCard]
    
    private let shareGridColumns = [
        GridItem(.flexible()),
        GridItem(.flexible()),
        GridItem(.flexible())
    ]
    
    var body: some View {
        VStack(spacing: 20) {
            shareImageHeader
            shareImageCards
            shareImageFooter
        }
        .padding(20)
                    .background(Color.hex("2D2D2D"))
        .frame(width: 300, height: 400)
    }
    
    // 顶部信息
    private var shareImageHeader: some View {
        VStack(spacing: 12) {
            Text("塔罗占卜结果")
                .font(.title)
                .fontWeight(.bold)
                .foregroundColor(Color.hex("FFFFFF"))
            
            Text(spread.name)
                .font(.title2)
                .foregroundColor(Color.hex("7B2CBF"))
            
            Text(currentDateString)
                .font(.caption)
                .foregroundColor(Color.hex("B0B0B0"))
        }
    }
    
    // 卡牌展示
    private var shareImageCards: some View {
        LazyVGrid(columns: shareGridColumns, spacing: 12) {
            ForEach(Array(cards.enumerated()), id: \.offset) { index, card in
                ShareCardView(card: card)
            }
        }
    }
    
    // 底部标识
    private var shareImageFooter: some View {
        Text("Destiny 塔罗占卜")
            .font(.caption)
            .foregroundColor(Color.hex("B0B0B0"))
    }
    
    private var currentDateString: String {
        Date().formatted(.dateTime.locale(.init(identifier: "zh_CN")))
    }
}

// 分享图片中的单张卡牌视图
struct ShareCardView: View {
    let card: TarotCard
    
    var body: some View {
        VStack(spacing: 6) {
            cardImageView
            cardPositionText
        }
    }
    
    private var cardImageView: some View {
        RoundedRectangle(cornerRadius: 8)
            .fill(Color.hex("3A3A3A"))
            .frame(width: 60, height: 90)
            .overlay(cardImageContent)
    }
    
    private var cardImageContent: some View {
        VStack(spacing: 4) {
            Image(systemName: "sparkles")
                .font(.caption)
                .foregroundColor(Color.hex("7B2CBF"))
            
            Text(card.name)
                .font(.system(size: 8))
                .foregroundColor(Color.hex("FFFFFF"))
                .multilineTextAlignment(.center)
        }
    }
    
    private var cardPositionText: some View {
        Text(card.position)
            .font(.system(size: 8))
            .foregroundColor(Color.hex("E0E0E0"))
            .multilineTextAlignment(.center)
    }
}

// MARK: - 分享功能

/// 分享功能封装
struct ShareSheet: UIViewControllerRepresentable {
    let activityItems: [Any]
    
    func makeUIViewController(context: Context) -> UIActivityViewController {
        UIActivityViewController(activityItems: activityItems, applicationActivities: nil)
    }
    
    func updateUIViewController(_ uiViewController: UIActivityViewController, context: Context) {}
}

// MARK: - 数组安全访问扩展

extension Array {
    subscript(safe index: Int) -> Element? {
        return index >= 0 && index < count ? self[index] : nil
    }
}



// MARK: - 预览
struct ResultView_Previews: PreviewProvider {
    static var previews: some View {
        NavigationStack {
            ResultView(
                spread: Spread(
                    name: "圣三角",
                    cardCount: 3,
                    description: "简单而深入的感情分析",
                    structure: "过去 - 现在 - 未来",
                    useCase: "适合快速查看感情发展阶段"
                ),
                drawnCards: ["愚者", "魔术师", "女祭司"],
                question: "今日占卜",
                divinationType: "感情"
            )
        }
    }
} 