import SwiftUI

/// 七脉轮阵动画视图 - 基于圣三角阵验证架构
/// 复用核心技术：3×3矩阵、三段式旋转、Spring动画系统
/// 七脉轮垂直布局：从下到上依次觉醒
struct ChakraMatrixAnimation: View {
    
    // MARK: - 接口参数（与前两个动画保持一致）
    let spread: Spread
    @Binding var isCompleted: Bool
    @Binding var drawnCards: [String]
    
    // MARK: - 动画状态管理
    enum AnimationPhase {
        case preparing     // 准备阶段
        case shuffling     // 洗牌阶段
        case selecting     // 选择阶段
        case completing    // 完成阶段
    }
    
    @State private var currentPhase: AnimationPhase = .preparing
    
    // MARK: - 卡片状态数组（9张卡片的3×3矩阵）
    @State private var cardPositions: [CGPoint] = []
    @State private var cardRotations: [Double] = Array(repeating: 0, count: 9)
    @State private var cardOpacities: [Double] = Array(repeating: 0, count: 9)
    @State private var cardScales: [Double] = Array(repeating: 0.1, count: 9)
    @State private var selectedCards: Set<Int> = []
    @State private var showLabels = false
    @State private var showBorders = false
    
    // MARK: - 坐标系统（基于验证坐标）
    private let animationCenter = CGPoint(x: 196.5, y: 212)  // 动画中心点上移40pt
    private let cardSize = CGSize(width: 90, height: 135)    // 卡片尺寸
    
    // 3×3矩阵布局（整体上移40pt）
    private let matrixPositions: [CGPoint] = [
        CGPoint(x: 70, y: 68),   CGPoint(x: 196, y: 68),  CGPoint(x: 322, y: 68),   // Row 0
        CGPoint(x: 70, y: 229),   CGPoint(x: 196, y: 229),  CGPoint(x: 322, y: 229),   // Row 1  
        CGPoint(x: 70, y: 390),   CGPoint(x: 196, y: 390),  CGPoint(x: 322, y: 390)    // Row 2
    ]
    
    // 七脉轮最终位置（整体上移40pt）
    private let finalPositions: [CGPoint] = [
        CGPoint(x: 196.5, y: 390),  // 海底轮
        CGPoint(x: 196.5, y: 340),  // 骶轮
        CGPoint(x: 196.5, y: 290),  // 太阳轮
        CGPoint(x: 196.5, y: 240),  // 心轮
        CGPoint(x: 196.5, y: 190),  // 喉轮
        CGPoint(x: 196.5, y: 140),  // 眉心轮
        CGPoint(x: 196.5, y: 90)    // 顶轮
    ]
    
    // MARK: - 文本标签位置（左右交错分布）
    private let chakraLabels = [
        "海底轮", "骶轮", "太阳轮", "心轮", "喉轮", "眉心轮", "顶轮"
    ]

    private let labelPositions: [CGPoint] = [
        CGPoint(x: 300, y: 390),  // 海底轮（右）
        CGPoint(x: 93, y: 340),   // 骶轮（左）
        CGPoint(x: 300, y: 290),  // 太阳轮（右）
        CGPoint(x: 93, y: 240),   // 心轮（左）
        CGPoint(x: 300, y: 190),  // 喉轮（右）
        CGPoint(x: 93, y: 140),   // 眉心轮（左）
        CGPoint(x: 300, y: 90)    // 顶轮（右）
    ]
    
    // MARK: - 文字状态管理
    @State private var mainStatusText = "正在准备..."
    @State private var subStatusText = "七脉轮阵 - 能量觉醒之旅"
    @State private var progressText = "能量觉醒中..."
    
    // MARK: - 链接线视图
    private var connectionLinesView: some View {
        ForEach(0..<7) { index in
            if selectedCards.contains(index) {
                chakraConnectionLine(from: finalPositions[index], to: labelPositions[index])
                    .opacity(showBorders ? 1 : 0)
                    .animation(.easeInOut(duration: 0.3), value: showBorders)
            }
        }
    }
    
    // MARK: - 单个链接线
    private func chakraConnectionLine(from: CGPoint, to: CGPoint) -> some View {
        let path = Path { p in
            p.move(to: from)
            p.addLine(to: to)
        }
        
        return path
            .stroke(
                LinearGradient(
                    colors: [
                        Color.hex("9D4EDD").opacity(0.8),
                        Color.hex("7B2CBF").opacity(0.4)
                    ],
                    startPoint: .leading,
                    endPoint: .trailing
                ),
                lineWidth: 1
            )
            .shadow(color: Color.hex("9D4EDD").opacity(0.3), radius: 2)
    }
    
    // MARK: - 垂直连接线
    private var verticalChakraLine: some View {
        LinearGradient(
            colors: [
                Color.hex("7B2CBF"),
                Color.hex("9D4EDD").opacity(0.7),
                Color.hex("7B2CBF")
            ],
            startPoint: .bottom,
            endPoint: .top
        )
        .frame(width: 2, height: 300)
        .offset(x: 0, y: 240)
        .opacity(0.6)
    }
    
    var body: some View {
        ZStack {
            // 动画容器
            ZStack {
                // 卡片矩阵显示
                cardMatrix
                
                // 脉轮垂直连接线（完成阶段显示）
                if currentPhase == .completing && showBorders {
                    verticalChakraLine
                }
                
                // 标签连接线
                if currentPhase == .completing {
                    connectionLinesView
                }
                
                // 脉轮标签
                if currentPhase == .completing {
                    chakraLabelsView
                }
            }
            
            // 状态文字显示
            VStack {
                Spacer()
                statusTextView
                    .padding(.bottom, 100)
            }
        }
        .onAppear {
            setupInitialState()
            startAnimation()
        }
    }
    
    // MARK: - 卡片矩阵
    private var cardMatrix: some View {
        ZStack {
            ForEach(0..<9) { index in
                cardView(for: index)
            }
        }
    }
    
    // MARK: - 单个卡片视图
    private func cardView(for index: Int) -> some View {
        let position = index < cardPositions.count ? cardPositions[index] : animationCenter
        let isSelected = selectedCards.contains(index)
        
        return RoundedRectangle(cornerRadius: 12)
            .fill(
                LinearGradient(
                    gradient: Gradient(colors: [
                        Color.hex("9D4EDD"),
                        Color.hex("7B2CBF")
                    ]),
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            )
            .frame(width: cardSize.width, height: cardSize.height)
            .overlay(
                // 选中边框效果
                RoundedRectangle(cornerRadius: 12)
                    .stroke(Color.hex("9D4EDD"), lineWidth: isSelected && showBorders ? 2 : 0)
                    .shadow(color: Color.hex("9D4EDD").opacity(0.3), radius: isSelected && showBorders ? 8 : 0)
            )
            .scaleEffect(cardScales[index])
            .opacity(cardOpacities[index])
            .rotation3DEffect(
                .degrees(cardRotations[index]),
                axis: (x: 0, y: 1, z: 0),
                perspective: 0.3
            )
            .position(position)
    }
    
    // MARK: - 脉轮标签
    private var chakraLabelsView: some View {
        ForEach(0..<7) { index in
            Text(chakraLabels[index])
                .font(.system(size: 14, weight: .medium))
                .foregroundColor(.white)
                .opacity(selectedCards.contains(index) ? 1 : 0)
                .position(labelPositions[index])
                .animation(.easeInOut(duration: 0.3).delay(Double(index) * 0.1), value: selectedCards.contains(index))
        }
    }
    
    // MARK: - 状态文字视图
    private var statusTextView: some View {
        Text(mainStatusText)
            .font(.system(size: 18, weight: .medium))
            .foregroundColor(.white)
            .position(CGPoint(x: 196, y: 522))  // 固定位置，与其他动画一致
    }
    
    // MARK: - 初始化设置
    private func setupInitialState() {
        // 所有卡片初始位置在动画中心
        cardPositions = Array(repeating: animationCenter, count: 9)
        
        // 初始状态：透明度0，缩放0.1，旋转角度0
        cardOpacities = Array(repeating: 0, count: 9)
        cardScales = Array(repeating: 0.1, count: 9)
        cardRotations = Array(repeating: 0, count: 9)
        
        selectedCards = []
        showLabels = false
        showBorders = false
    }
    
    // MARK: - 动画主流程
    private func startAnimation() {
        // 准备阶段（0-2秒）
        animatePreparingPhase()
        
        // 洗牌阶段（2-4秒）
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
            animateShufflingPhase()
        }
        
        // 选择阶段（4-7秒）
        DispatchQueue.main.asyncAfter(deadline: .now() + 4.0) {
            animateSelectingPhase()
        }
        
        // 完成阶段（7-9秒）
        DispatchQueue.main.asyncAfter(deadline: .now() + 7.0) {
            animateCompletingPhase()
        }
    }
    
    // MARK: - 动画阶段实现
    private func animatePreparingPhase() {
        currentPhase = .preparing
        mainStatusText = "正在准备..."
        
        // 卡片从中心点展开到3×3矩阵
        withAnimation(.spring(response: 0.6, dampingFraction: 0.8)) {
            for i in 0..<9 {
                cardPositions[i] = matrixPositions[i]
                cardOpacities[i] = 1
                cardScales[i] = 1
            }
        }
    }
    
    private func animateShufflingPhase() {
        currentPhase = .shuffling
        mainStatusText = "能量流动中..."
        
        // 随机洗牌动画
        withAnimation(.easeInOut(duration: 2.0)) {
            for i in 0..<9 {
                cardRotations[i] = Double.random(in: -360...360)
                cardPositions[i] = CGPoint(
                    x: matrixPositions[i].x + CGFloat.random(in: -20...20),
                    y: matrixPositions[i].y + CGFloat.random(in: -20...20)
                )
            }
        }
    }
    
    private func animateSelectingPhase() {
        currentPhase = .selecting
        mainStatusText = "脉轮觉醒中..."
        
        // 从下到上依次选择7张卡片
        for i in 0..<7 {
            let delay = Double(i) * 0.4
            DispatchQueue.main.asyncAfter(deadline: .now() + delay) {
                withAnimation(.spring(response: 0.6, dampingFraction: 0.8)) {
                    selectedCards.insert(i)
                    cardScales[i] = 1.1
                    cardPositions[i] = finalPositions[i]
                    cardRotations[i] = 0
                    
                    // 如果是最后一张卡片，让剩余的卡片渐隐
                    if i == 6 {
                        for j in 7..<9 {
                            cardOpacities[j] = 0
                            cardScales[j] = 0.5
                        }
                    }
                }
            }
        }
    }
    
    private func animateCompletingPhase() {
        currentPhase = .completing
        mainStatusText = "觉醒完成"
        
        // 显示连接线和标签
        withAnimation(.easeInOut(duration: 0.5)) {
            showBorders = true
        }
        
        withAnimation(.easeInOut(duration: 0.5).delay(0.3)) {
            showLabels = true
        }
        
        // 🎴 修复抽卡机制：从78张塔罗牌中随机抽取7张
        drawnCards = TarotCardData.drawRandomCards(count: 7)
        print("🌈 [七脉轮阵] 随机抽取的卡牌: \(drawnCards)")
        
        // 标记动画完成
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
            isCompleted = true
        }
    }
}

// MARK: - 预览
#Preview {
    ChakraMatrixAnimation(
        spread: Spread(
            name: "七脉轮阵",
            cardCount: 7,
            description: "七脉轮阵 - 能量觉醒之旅",
            structure: "从下到上：海底轮→顶轮",
            useCase: "适合灵性成长、能量平衡的占卜"
        ),
        isCompleted: .constant(false),
        drawnCards: .constant([])
    )
} 