import SwiftUI

/// 牌阵详情页面
struct SpreadDetailView: View {
    let spread: EncyclopediaView.EncyclopediaSpread
    
    @Environment(\.dismiss) private var dismiss
    @State private var isFavorite: Bool = false
    @State private var showingShareSheet = false
    @State private var shareImage: UIImage?
    @State private var showingStartDivination = false
    
    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                // 牌阵布局图示
                spreadLayoutSection
                
                // 基本信息
                basicInfoSection
                
                // 使用场景介绍
                useCaseSection
                
                // 抽卡步骤说明
                drawingStepsSection
                
                // 解读方法指导
                interpretationGuideSection
                
                // 开始使用按钮
                startButton
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 30)
        }
        .background(
            LinearGradient(
                colors: [Color(hex: "2D2D2D"), Color(hex: "1A1A1A")],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        )
        .navigationTitle(spread.name)
        .navigationBarTitleDisplayMode(.inline)
        .navigationBarBackButtonHidden(false)
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                HStack(spacing: 16) {
                    // 收藏按钮
                    Button(action: toggleFavorite) {
                        Image(systemName: isFavorite ? "heart.fill" : "heart")
                            .font(.body)
                            .foregroundColor(isFavorite ? .red : Color(hex: "999999"))
                    }
                    
                    // 分享按钮
                    Button(action: shareSpread) {
                        Image(systemName: "square.and.arrow.up")
                            .font(.body)
                            .foregroundColor(Color(hex: "7B2CBF"))
                    }
                }
            }
        }
        .onAppear {
            isFavorite = spread.isFavorite
        }
        .sheet(isPresented: $showingShareSheet) {
            if let image = shareImage {
                ShareSheet(activityItems: [image])
            }
        }
        .navigationDestination(isPresented: $showingStartDivination) {
            CategorySelectionView()
        }
        .toolbar(.hidden, for: .tabBar) // 隐藏底部TabBar
    }
    
    /// 牌阵布局图示
    private var spreadLayoutSection: some View {
        VStack(spacing: 16) {
            Text("牌阵布局")
                .font(.title2)
                .fontWeight(.bold)
                .foregroundColor(.white)
                .frame(maxWidth: .infinity, alignment: .leading)
            
            // 牌阵可视化布局
            spreadVisualization
                .padding(20)
                .background(Color(hex: "333333"))
                .cornerRadius(16)
                .shadow(color: Color.black.opacity(0.3), radius: 8, x: 0, y: 4)
        }
    }
    
    /// 牌阵可视化展示
    private var spreadVisualization: some View {
        Group {
            switch spread.name {
            case "圣三角阵":
                triangleLayout
            case "四元素阵":
                fourElementLayout
            case "七脉轮阵":
                chakraLayout
            case "二择一阵":
                choiceLayout
            case "四季牌阵":
                seasonLayout
            default:
                defaultLayout
            }
        }
    }
    
    /// 圣三角阵布局
    private var triangleLayout: some View {
        VStack(spacing: 20) {
            // 未来
            cardPosition(1, label: "未来", color: "FFD700")
            
            HStack(spacing: 40) {
                // 过去
                cardPosition(2, label: "过去", color: "9D4EDD")
                // 现在
                cardPosition(3, label: "现在", color: "7B2CBF")
            }
        }
        .frame(height: 180)
    }
    
    /// 四元素阵布局
    private var fourElementLayout: some View {
        VStack(spacing: 20) {
            HStack(spacing: 40) {
                cardPosition(1, label: "风", color: "87CEEB")
                cardPosition(2, label: "火", color: "FF6B6B")
            }
            HStack(spacing: 40) {
                cardPosition(3, label: "土", color: "8FBC8F")
                cardPosition(4, label: "水", color: "4169E1")
            }
        }
        .frame(height: 180)
    }
    
    /// 七脉轮阵布局
    private var chakraLayout: some View {
        VStack(spacing: 12) {
            ForEach(0..<7) { index in
                let colors = ["FF0000", "FF8C00", "FFD700", "90EE90", "87CEEB", "4169E1", "8A2BE2"]
                let labels = ["顶轮", "眉心轮", "喉轮", "心轮", "太阳轮", "脐轮", "海底轮"]
                cardPosition(index + 1, label: labels[index], color: colors[index])
            }
        }
        .frame(height: 280)
    }
    
    /// 二择一阵布局
    private var choiceLayout: some View {
        HStack(spacing: 30) {
            VStack(spacing: 15) {
                Text("选择A")
                    .font(.caption)
                    .fontWeight(.medium)
                    .foregroundColor(Color(hex: "FFD700"))
                ForEach(1...3, id: \.self) { index in
                    cardPosition(index, label: "A\(index)", color: "FFD700")
                }
            }
            
            Rectangle()
                .fill(Color(hex: "666666"))
                .frame(width: 2, height: 120)
            
            VStack(spacing: 15) {
                Text("选择B")
                    .font(.caption)
                    .fontWeight(.medium)
                    .foregroundColor(Color(hex: "9D4EDD"))
                ForEach(4...6, id: \.self) { index in
                    cardPosition(index, label: "B\(index-3)", color: "9D4EDD")
                }
            }
        }
        .frame(height: 180)
    }
    
    /// 四季牌阵布局
    private var seasonLayout: some View {
        HStack(spacing: 20) {
            cardPosition(1, label: "春", color: "90EE90")
            cardPosition(2, label: "夏", color: "FF6B6B")
            cardPosition(3, label: "秋", color: "FFD700")
            cardPosition(4, label: "冬", color: "87CEEB")
        }
        .frame(height: 120)
    }
    
    /// 默认布局
    private var defaultLayout: some View {
        LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: min(spread.cardCount, 4)), spacing: 16) {
            ForEach(1...spread.cardCount, id: \.self) { index in
                cardPosition(index, label: "\(index)", color: "7B2CBF")
            }
        }
        .frame(height: 120)
    }
    
    /// 卡牌位置组件
    private func cardPosition(_ number: Int, label: String, color: String) -> some View {
        VStack(spacing: 4) {
            Rectangle()
                .fill(
                    LinearGradient(
                        colors: [Color(hex: color).opacity(0.3), Color(hex: color).opacity(0.1)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .frame(width: 50, height: 70)
                .cornerRadius(8)
                .overlay(
                    VStack {
                        Text("\(number)")
                            .font(.headline)
                            .fontWeight(.bold)
                            .foregroundColor(Color(hex: color))
                    }
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 8)
                        .stroke(Color(hex: color), lineWidth: 2)
                )
            
            Text(label)
                .font(.caption2)
                .fontWeight(.medium)
                .foregroundColor(Color(hex: color))
        }
    }
    
    /// 基本信息部分
    private var basicInfoSection: some View {
        VStack(spacing: 16) {
            Text("基本信息")
                .font(.title2)
                .fontWeight(.bold)
                .foregroundColor(.white)
                .frame(maxWidth: .infinity, alignment: .leading)
            
            VStack(spacing: 12) {
                infoRow("牌阵名称", spread.name)
                infoRow("卡牌数量", "\(spread.cardCount)张")
                infoRow("难度等级", spread.difficulty)
                infoRow("适用领域", spread.useCase)
            }
            .padding(16)
            .background(Color(hex: "333333"))
            .cornerRadius(12)
        }
    }
    
    /// 信息行组件
    private func infoRow(_ title: String, _ value: String) -> some View {
        HStack {
            Text(title)
                .font(.subheadline)
                .foregroundColor(Color(hex: "999999"))
            
            Spacer()
            
            Text(value)
                .font(.subheadline)
                .fontWeight(.medium)
                .foregroundColor(.white)
        }
    }
    
    /// 使用场景介绍
    private var useCaseSection: some View {
        VStack(spacing: 16) {
            Text("使用场景")
                .font(.title2)
                .fontWeight(.bold)
                .foregroundColor(.white)
                .frame(maxWidth: .infinity, alignment: .leading)
            
            VStack(alignment: .leading, spacing: 12) {
                Text(spread.description)
                    .font(.body)
                    .foregroundColor(Color(hex: "CCCCCC"))
                    .lineSpacing(4)
                
                Text("适合以下情况使用：")
                    .font(.subheadline)
                    .fontWeight(.semibold)
                    .foregroundColor(.white)
                    .padding(.top, 8)
                
                VStack(alignment: .leading, spacing: 8) {
                    ForEach(getUseCasePoints(), id: \.self) { point in
                        HStack(alignment: .top, spacing: 8) {
                            Circle()
                                .fill(Color(hex: "7B2CBF"))
                                .frame(width: 6, height: 6)
                                .padding(.top, 6)
                            
                            Text(point)
                                .font(.subheadline)
                                .foregroundColor(Color(hex: "CCCCCC"))
                        }
                    }
                }
            }
            .padding(16)
            .background(Color(hex: "333333"))
            .cornerRadius(12)
        }
    }
    
    /// 获取使用场景要点
    private func getUseCasePoints() -> [String] {
        switch spread.name {
        case "圣三角阵":
            return [
                "想了解感情关系的发展轨迹",
                "需要明确过去经历对现在的影响",
                "希望预测未来的情感走向",
                "适合新手入门练习"
            ]
        case "四元素阵":
            return [
                "事业发展遇到瓶颈需要突破",
                "想从多个角度分析工作状况",
                "需要平衡不同方面的职场因素",
                "适合重要决策前的深度分析"
            ]
        case "七脉轮阵":
            return [
                "身心健康状况需要全面了解",
                "能量失衡需要调整和修复",
                "想提升整体生命活力",
                "适合定期的身心状态检查"
            ]
        case "二择一阵":
            return [
                "面临重要选择需要指导",
                "两个选项都有利弊难以决定",
                "想客观比较不同路径的结果",
                "适合人生重大决策时使用"
            ]
        case "四季牌阵":
            return [
                "想了解一年四季的运势变化",
                "需要制定长期规划和目标",
                "希望把握时机顺势而为",
                "适合年初或重要时期占卜"
            ]
        default:
            return ["通用占卜指导", "日常问题咨询", "心灵探索和成长"]
        }
    }
    
    /// 抽卡步骤说明
    private var drawingStepsSection: some View {
        VStack(spacing: 16) {
            Text("抽卡步骤")
                .font(.title2)
                .fontWeight(.bold)
                .foregroundColor(.white)
                .frame(maxWidth: .infinity, alignment: .leading)
            
            VStack(spacing: 12) {
                ForEach(Array(getDrawingSteps().enumerated()), id: \.offset) { index, step in
                    HStack(alignment: .top, spacing: 12) {
                        Circle()
                            .fill(Color(hex: "7B2CBF"))
                            .frame(width: 24, height: 24)
                            .overlay(
                                Text("\(index + 1)")
                                    .font(.caption)
                                    .fontWeight(.bold)
                                    .foregroundColor(.white)
                            )
                        
                        Text(step)
                            .font(.subheadline)
                            .foregroundColor(Color(hex: "CCCCCC"))
                            .frame(maxWidth: .infinity, alignment: .leading)
                    }
                }
            }
            .padding(16)
            .background(Color(hex: "333333"))
            .cornerRadius(12)
        }
    }
    
    /// 获取抽卡步骤
    private func getDrawingSteps() -> [String] {
        switch spread.name {
        case "圣三角阵":
            return [
                "静心冥想，专注于想要了解的感情问题",
                "洗牌时在心中默念你的问题",
                "依次抽取3张牌，分别代表过去、现在、未来",
                "按照时间顺序放置卡牌",
                "逐一翻开卡牌进行解读"
            ]
        case "四元素阵":
            return [
                "明确你想咨询的事业或工作问题",
                "充分洗牌，让能量流动",
                "按照风、火、土、水的顺序抽取4张牌",
                "将卡牌按照四象限布局摆放",
                "从风元素开始，顺时针解读"
            ]
        case "七脉轮阵":
            return [
                "放松身心，关注自己的身体感受",
                "洗牌时想象能量在身体中流动",
                "从海底轮开始，依次向上抽取7张牌",
                "按照脉轮位置垂直排列卡牌",
                "从下到上逐一解读每个脉轮状态"
            ]
        case "二择一阵":
            return [
                "清晰地定义你面临的两个选择",
                "洗牌时保持对问题的专注",
                "为选择A抽取3张牌，为选择B抽取3张牌",
                "分别排列在左右两侧",
                "对比解读两个选择的优劣势"
            ]
        case "四季牌阵":
            return [
                "思考你想了解的时间周期和目标",
                "洗牌时想象四季的轮回变化",
                "按照春夏秋冬的顺序抽取4张牌",
                "水平排列代表时间的推进",
                "从春天开始，依次解读每个季节"
            ]
        default:
            return [
                "明确你的占卜问题",
                "充分洗牌混合能量",
                "专注意念抽取卡牌",
                "按照牌阵布局摆放",
                "依次解读每张卡牌含义"
            ]
        }
    }
    
    /// 解读方法指导
    private var interpretationGuideSection: some View {
        VStack(spacing: 16) {
            Text("解读方法")
                .font(.title2)
                .fontWeight(.bold)
                .foregroundColor(.white)
                .frame(maxWidth: .infinity, alignment: .leading)
            
            VStack(alignment: .leading, spacing: 16) {
                interpretationPoint("观察整体", "首先观察所有卡牌的整体印象，注意颜色、符号和图案的搭配")
                interpretationPoint("位置含义", "每个位置都有特定含义，结合位置意义解读卡牌")
                interpretationPoint("卡牌关系", "分析卡牌之间的关系和相互影响")
                interpretationPoint("直觉感受", "相信你的第一直觉，让内心的智慧指引解读")
                interpretationPoint("综合分析", "将所有信息整合，形成完整的指导建议")
            }
            .padding(16)
            .background(Color(hex: "333333"))
            .cornerRadius(12)
        }
    }
    
    /// 解读要点组件
    private func interpretationPoint(_ title: String, _ description: String) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(.subheadline)
                .fontWeight(.semibold)
                .foregroundColor(Color(hex: "FFD700"))
            
            Text(description)
                .font(.caption)
                .foregroundColor(Color(hex: "CCCCCC"))
                .lineSpacing(2)
        }
    }
    
    /// 开始使用按钮
    private var startButton: some View {
        Button(action: {
            showingStartDivination = true
        }) {
            HStack(spacing: 12) {
                Image(systemName: "sparkles")
                    .font(.title3)
                Text("开始使用此牌阵")
                    .font(.headline)
                    .fontWeight(.semibold)
            }
            .foregroundColor(.white)
            .frame(maxWidth: .infinity)
            .frame(height: 56)
            .background(
                LinearGradient(
                    colors: [Color(hex: "7B2CBF"), Color(hex: "9D4EDD")],
                    startPoint: .leading,
                    endPoint: .trailing
                )
            )
            .cornerRadius(16)
            .shadow(color: Color(hex: "7B2CBF").opacity(0.3), radius: 8, x: 0, y: 4)
        }
        .padding(.top, 16)
    }
    
    /// 收藏功能
    private func toggleFavorite() {
        withAnimation(.easeInOut(duration: 0.2)) {
            isFavorite.toggle()
        }
        
        // 触觉反馈
        let impactFeedback = UIImpactFeedbackGenerator(style: .medium)
        impactFeedback.impactOccurred()
        
        // TODO: 更新数据库中的收藏状态
    }
    
    /// 分享功能
    private func shareSpread() {
        generateShareImage { image in
            shareImage = image
            showingShareSheet = true
        }
    }
    
    /// 生成分享图片
    private func generateShareImage(completion: @escaping (UIImage?) -> Void) {
        let shareView = SpreadShareImageView(spread: spread)
        let controller = UIHostingController(rootView: shareView)
        controller.view.frame = CGRect(x: 0, y: 0, width: 400, height: 600)
        
        DispatchQueue.main.async {
            let renderer = UIGraphicsImageRenderer(size: controller.view.bounds.size)
            let image = renderer.image { _ in
                controller.view.drawHierarchy(in: controller.view.bounds, afterScreenUpdates: true)
            }
            completion(image)
        }
    }
}

/// 牌阵分享图片视图
struct SpreadShareImageView: View {
    let spread: EncyclopediaView.EncyclopediaSpread
    
    var body: some View {
        VStack(spacing: 20) {
            // 应用标识
            VStack(spacing: 8) {
                Image(systemName: "sparkles")
                    .font(.system(size: 40))
                    .foregroundColor(Color(hex: "7B2CBF"))
                
                Text("Destiny")
                    .font(.title)
                    .fontWeight(.bold)
                    .foregroundColor(Color(hex: "333333"))
            }
            
            Divider()
                .background(Color.hex("3A3A3A"))
            
            // 牌阵信息
            VStack(spacing: 16) {
                Text(spread.name)
                    .font(.title2)
                    .fontWeight(.bold)
                    .foregroundColor(Color(hex: "333333"))
                
                Text(spread.description)
                    .font(.body)
                    .foregroundColor(Color(hex: "666666"))
                    .multilineTextAlignment(.center)
                    .lineSpacing(4)
                
                HStack(spacing: 20) {
                    VStack {
                        Text("\(spread.cardCount)")
                            .font(.title3)
                            .fontWeight(.bold)
                            .foregroundColor(Color(hex: "7B2CBF"))
                        Text("张卡牌")
                            .font(.caption)
                            .foregroundColor(Color(hex: "999999"))
                    }
                    
                    Rectangle()
                        .fill(Color.hex("3A3A3A"))
                        .frame(width: 1, height: 40)
                    
                    VStack {
                        Text(spread.difficulty)
                            .font(.title3)
                            .fontWeight(.bold)
                            .foregroundColor(Color(hex: "7B2CBF"))
                        Text("难度")
                            .font(.caption)
                            .foregroundColor(Color(hex: "999999"))
                    }
                }
                .padding(16)
                .background(Color(hex: "F8F8F8"))
                .cornerRadius(12)
            }
            
            Spacer()
            
            // 底部标识
            Text("来自 Destiny 塔罗占卜")
                .font(.caption)
                .foregroundColor(Color(hex: "999999"))
        }
        .padding(30)
                        .background(Color.hex("2D2D2D"))
    }
}



// MARK: - 预览
struct SpreadDetailView_Previews: PreviewProvider {
    static var previews: some View {
        NavigationStack {
            SpreadDetailView(
                spread: EncyclopediaView.EncyclopediaSpread(
                    name: "圣三角阵",
                    cardCount: 3,
                    description: "通过过去、现在、未来三个时间维度，洞察情感发展脉络",
                    useCase: "感情占卜、关系咨询",
                    difficulty: "入门"
                )
            )
        }
    }
} 