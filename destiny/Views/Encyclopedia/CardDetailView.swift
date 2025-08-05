import SwiftUI
import SwiftData

/// 卡牌详情页面
struct CardDetailView: View {
    let card: EncyclopediaView.EncyclopediaCard
    
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    
    // 状态管理
    @State private var isFavorite: Bool = false
    @State private var showingShareSheet = false
    @State private var shareImage: UIImage?
    @State private var isImageZoomed = false
    @State private var selectedMeaning: MeaningType = .upright
    
    // 牌义类型枚举
    enum MeaningType: String, CaseIterable {
        case upright = "正位"
        case reversed = "逆位"
        
        var icon: String {
            switch self {
            case .upright: return "arrow.up.circle.fill"
            case .reversed: return "arrow.down.circle.fill"
            }
        }
        
        var color: String {
            switch self {
            case .upright: return "7B2CBF"  // 紫色
            case .reversed: return "FFD700"  // 金色
            }
        }
    }
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                // 卡牌图片区域
                cardImageSection
                    .frame(maxWidth: .infinity)
                
                // 卡牌基本信息（包含关键词）
                cardInfoSection
                
                // 牌义选择器
                meaningSelector
                
                // 牌义详细内容
                meaningContentSection
                
                Spacer(minLength: 100)
            }
            .padding(.horizontal, 20)
            .padding(.top, 20)
        }
        .background(backgroundGradient)
        .navigationTitle(card.name)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                HStack(spacing: 16) {
                    // 收藏按钮
                    favoriteButton
                    
                    // 分享按钮
                    shareButton
                }
            }
        }
        .sheet(isPresented: $showingShareSheet) {
            if let shareImage = shareImage {
                ShareSheet(activityItems: [shareImage])
            }
        }
        .onAppear {
            isFavorite = card.isFavorite
        }
        .toolbar(.hidden, for: .tabBar) // 隐藏底部TabBar
    }
    
    // MARK: - 视图组件
    
    /// 背景渐变
    private var backgroundGradient: some View {
        LinearGradient(
            gradient: Gradient(colors: [
                Color.hex("1A1A1A"),
                Color.hex("1A1A1A")
            ]),
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
        .ignoresSafeArea()
    }
    
    /// 卡牌图片区域
    private var cardImageSection: some View {
        VStack(alignment: .center, spacing: 16) {
            // 卡牌图片
            ZStack {
                // 卡片背景和边框
                RoundedRectangle(cornerRadius: 20)
                    .fill(cardImageGradient)
                    .overlay(
                        RoundedRectangle(cornerRadius: 20)
                            .stroke(
                                LinearGradient(
                                    colors: [Color(hex: "FFD700"), Color(hex: "7B2CBF")],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                ),
                                lineWidth: 1.5
                            )
                    )
                    .aspectRatio(0.7, contentMode: .fit)
                    // 添加紫色发光效果
                    .shadow(color: Color(hex: "9D4EDD"), radius: 8, x: 0, y: 0)
                
                // 占位图片内容
                VStack(spacing: 12) {
                    Image(systemName: "sparkles")
                        .font(.system(size: 40))
                        .foregroundStyle(
                            LinearGradient(
                                colors: [Color(hex: "FFD700"), Color(hex: "7B2CBF")],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                    
                    Text(card.name)
                        .font(.title2)
                        .fontWeight(.bold)
                        .foregroundColor(.white)
                        .multilineTextAlignment(.center)
                    
                    if let suit = card.suit {
                        Text(suit)
                            .font(.subheadline)
                            .foregroundColor(.white.opacity(0.7))
                    }
                }
            }
            .frame(maxWidth: 280)
            .scaleEffect(isImageZoomed ? 1.2 : 1.0)
            .offset(y: isImageZoomed ? 40 : 0)
            .animation(.spring(response: 0.6, dampingFraction: 0.8), value: isImageZoomed)
            .onTapGesture {
                withAnimation {
                    isImageZoomed.toggle()
                }
                
                // 触觉反馈
                let impactFeedback = UIImpactFeedbackGenerator(style: .medium)
                impactFeedback.impactOccurred()
            }
            
            // 图片提示
            Text(isImageZoomed ? "点击缩小" : "点击放大")
                .font(.caption)
                .foregroundColor(.white.opacity(0.6))
        }
    }
    
    /// 卡牌图片渐变
    private var cardImageGradient: LinearGradient {
        if card.category == .majorArcana {
            return LinearGradient(
                gradient: Gradient(colors: [
                    Color.hex("7B2CBF"),
                    Color.hex("9D4EDD")
                ]),
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        } else {
            // 小阿卡那根据花色设置不同颜色
            let suitColors = getSuitColors(card.suit ?? "")
            return LinearGradient(
                gradient: Gradient(colors: suitColors),
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        }
    }
    
    /// 卡牌基本信息
    private var cardInfoSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            // 卡牌名称和编号
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text(card.displayName)
                        .font(.title)
                        .fontWeight(.bold)
                        .foregroundColor(.white)
                }
                
                Spacer()
                
                // 类型标签
                categoryBadge
            }
            
            // 描述
            Text(card.description)
                .font(.body)
                .foregroundColor(.white.opacity(0.8))
                .lineLimit(nil)
                .multilineTextAlignment(.leading)
        }
        .padding(20)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color.hex("242424"))
        )
    }
    
    /// 类型标签
    private var categoryBadge: some View {
        HStack(spacing: 8) {
            Image(systemName: card.category == .majorArcana ? "sparkles" : "suit.club.fill")
                .font(.caption)
            
            Text(card.category == .majorArcana ? "大阿卡那" : "小阿卡那")
                .font(.caption)
                .fontWeight(.medium)
        }
        .foregroundColor(.white)
        .padding(.horizontal, 12)
        .padding(.vertical, 6)
        .background(
            Capsule()
                .fill(Color.hex("9D4EDD").opacity(0.8))
        )
    }
    
    /// 牌义选择器
    private var meaningSelector: some View {
        HStack(spacing: 0) {
            ForEach(MeaningType.allCases, id: \.self) { meaningType in
                Button(action: {
                    withAnimation(.easeInOut(duration: 0.3)) {
                        selectedMeaning = meaningType
                    }
                    
                    // 触觉反馈
                    let impactFeedback = UIImpactFeedbackGenerator(style: .light)
                    impactFeedback.impactOccurred()
                }) {
                    HStack(spacing: 8) {
                        Image(systemName: meaningType.icon)
                            .font(.caption)
                        
                        Text(meaningType.rawValue)
                            .font(.subheadline)
                            .fontWeight(.medium)
                    }
                    .foregroundColor(selectedMeaning == meaningType ? .white : .white.opacity(0.6))
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 12)
                    .background(
                        RoundedRectangle(cornerRadius: 12)
                            .fill(selectedMeaning == meaningType ? 
                                (meaningType == .upright ? Color.hex("7B2CBF") : Color.hex("FFD700")) : 
                                Color.clear
                            )
                    )
                }
                .buttonStyle(PlainButtonStyle())
            }
        }
        .padding(4)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color.hex("242424"))
        )
    }
    
    /// 牌义详细内容
    private var meaningContentSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Image(systemName: selectedMeaning.icon)
                    .foregroundColor(Color.hex(selectedMeaning.color))
                
                Text("\(selectedMeaning.rawValue)含义")
                    .font(.headline)
                    .fontWeight(.semibold)
                    .foregroundColor(.white)
                
                Spacer()
            }
            
            Text(getMeaningText())
                .font(.body)
                .foregroundColor(.white.opacity(0.85))
                .lineLimit(nil)
                .multilineTextAlignment(.leading)
                .lineSpacing(4)
        }
        .padding(20)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color.hex("242424"))
        )
    }
    
    /// 收藏按钮
    private var favoriteButton: some View {
        Button(action: {
            withAnimation(.spring(response: 0.3, dampingFraction: 0.6)) {
                isFavorite.toggle()
            }
            
            // 触觉反馈
            let impactFeedback = UIImpactFeedbackGenerator(style: .medium)
            impactFeedback.impactOccurred()
            
            // TODO: 更新数据库中的收藏状态
        }) {
            Image(systemName: isFavorite ? "heart.fill" : "heart")
                .font(.body)
                .foregroundColor(isFavorite ? Color.hex("FF69B4") : .white.opacity(0.7))
                .scaleEffect(isFavorite ? 1.1 : 1.0)
        }
        .buttonStyle(PlainButtonStyle())
    }
    
    /// 分享按钮
    private var shareButton: some View {
        Button(action: {
            generateShareImage()
        }) {
            Image(systemName: "square.and.arrow.up")
                .font(.body)
                .foregroundColor(.white.opacity(0.7))
        }
        .buttonStyle(PlainButtonStyle())
    }
    
    // MARK: - 辅助方法
    
    /// 获取花色对应的颜色
    private func getSuitColors(_ suit: String) -> [Color] {
        switch suit {
        case "权杖":
            return [Color.hex("FF6347"), Color.hex("FF8C00")]
        case "圣杯":
            return [Color.hex("4682B4"), Color.hex("87CEEB")]
        case "宝剑":
            return [Color.hex("708090"), Color.hex("B0C4DE")]
        case "金币":
            return [Color.hex("FFD700"), Color.hex("FFA500")]
        default:
            return [Color.hex("7B2CBF"), Color.hex("9D4EDD")]
        }
    }
    
    /// 获取牌义文本
    private func getMeaningText() -> String {
        switch selectedMeaning {
        case .upright:
            return card.upright
        case .reversed:
            return card.reversed
        }
    }
    
    /// 获取卡牌适用领域
    private func getCardDomain() -> String {
        if card.category == .majorArcana {
            switch card.number {
            case 0...7: return "个人成长"
            case 8...14: return "内在智慧"
            case 15...21: return "精神觉醒"
            default: return "综合指导"
            }
        } else {
            switch card.suit {
            case "权杖": return "事业工作"
            case "圣杯": return "情感关系"
            case "宝剑": return "思维决策"
            case "金币": return "物质财富"
            default: return "日常生活"
            }
        }
    }
    
    /// 生成分享图片
    private func generateShareImage() {
        // 创建分享图片视图
        let shareView = CardShareImageView(card: card, selectedMeaning: selectedMeaning)
        let controller = UIHostingController(rootView: shareView)
        controller.view.frame = CGRect(x: 0, y: 0, width: 400, height: 600)
        
        // 渲染图片
        let renderer = UIGraphicsImageRenderer(size: controller.view.frame.size)
        let image = renderer.image { _ in
            controller.view.drawHierarchy(in: controller.view.frame, afterScreenUpdates: true)
        }
        
        shareImage = image
        showingShareSheet = true
        
        // 触觉反馈
        let impactFeedback = UIImpactFeedbackGenerator(style: .medium)
        impactFeedback.impactOccurred()
    }
}

// MARK: - 分享图片视图

/// 卡牌分享图片视图
struct CardShareImageView: View {
    let card: EncyclopediaView.EncyclopediaCard
    let selectedMeaning: CardDetailView.MeaningType
    
    var body: some View {
        VStack(spacing: 20) {
            // 标题区域
            VStack(spacing: 8) {
                Text("塔罗牌图鉴")
                    .font(.headline)
                    .fontWeight(.bold)
                    .foregroundColor(.white)
                
                Text("Destiny")
                    .font(.subheadline)
                    .foregroundColor(.white.opacity(0.7))
            }
            
            // 卡牌信息
            VStack(spacing: 16) {
                // 卡牌名称
                Text(card.displayName)
                    .font(.title)
                    .fontWeight(.bold)
                    .foregroundColor(.white)
                    .multilineTextAlignment(.center)
                
                // 卡牌图片占位
                RoundedRectangle(cornerRadius: 16)
                    .fill(
                        LinearGradient(
                            gradient: Gradient(colors: [
                                Color.hex("7B2CBF"),
                                Color.hex("9D4EDD")
                            ]),
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: 200, height: 280)
                    .overlay(
                        VStack(spacing: 8) {
                            Image(systemName: "sparkles")
                                .font(.system(size: 32))
                                .foregroundColor(.white.opacity(0.8))
                            
                            Text(card.name)
                                .font(.title3)
                                .fontWeight(.semibold)
                                .foregroundColor(.white)
                                .multilineTextAlignment(.center)
                        }
                    )
                
                // 选中的牌义
                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        Image(systemName: selectedMeaning.icon)
                            .foregroundColor(Color.hex(selectedMeaning.color))
                        
                        Text(selectedMeaning.rawValue)
                            .font(.headline)
                            .fontWeight(.semibold)
                            .foregroundColor(.white)
                    }
                    
                    Text(selectedMeaning == .upright ? card.upright : card.reversed)
                        .font(.body)
                        .foregroundColor(.white.opacity(0.85))
                        .lineLimit(4)
                        .multilineTextAlignment(.leading)
                }
                .padding(16)
                .background(
                    RoundedRectangle(cornerRadius: 12)
                        .fill(Color.white.opacity(0.1))
                )
            }
            
            Spacer()
        }
        .padding(24)
        .frame(width: 400, height: 600)
        .background(
            LinearGradient(
                gradient: Gradient(colors: [
                    Color.hex("2D2D2D"),
                    Color.hex("1A1A1A")
                ]),
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        )
    }
}

// MARK: - ShareSheet
// ShareSheet已在ResultView中定义，此处无需重复

// MARK: - Preview

struct CardDetailView_Previews: PreviewProvider {
    static var previews: some View {
        NavigationView {
            CardDetailView(card: EncyclopediaView.EncyclopediaCard(
                number: 0,
                name: "愚者",
                suit: nil,
                category: .majorArcana,
                description: "新开始、纯真、冒险精神",
                keywords: ["新开始", "纯真", "冒险", "信任", "无限可能"],
                upright: "愚者代表新的开始和纯真的心灵。这张牌鼓励你以开放的心态迎接新的机会，相信直觉的指引。愚者提醒我们，有时候最大的智慧来自于保持一颗纯真的心，敢于踏出第一步。",
                reversed: "逆位的愚者可能表示鲁莽行事或缺乏深思熟虑。可能需要更多的计划和准备，避免冲动的决定。也可能表示对新事物的恐惧或过度谨慎。"
            ))
        }
        .preferredColorScheme(.dark)
    }
} 