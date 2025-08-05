import SwiftUI

/// 四季牌阵动画视图 - 基于已验证的动画架构
/// 复用核心技术：3×3矩阵、三段式旋转、Spring动画系统
/// 正方形布局：春(上)夏(右)秋(下)冬(左)，象征四季轮回
struct SeasonalSpreadAnimation: View {
    
    // MARK: - 接口参数
    let spread: Spread
    @Binding var isCompleted: Bool
    @Binding var drawnCards: [String]
    
    // MARK: - 动画状态管理
    enum AnimationPhase {
        case preparing     // 准备阶段
        case shuffling     // 洗牌阶段
        case selecting    // 选择阶段
        case completing   // 完成阶段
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
    
    // MARK: - 坐标系统
    private let animationCenter = CGPoint(x: 196.5, y: 252)  // 动画中心点
    private let cardSize = CGSize(width: 90, height: 135)    // 卡片尺寸
    
    // 3×3矩阵布局
    private let matrixPositions: [CGPoint] = [
        CGPoint(x: 70, y: 108),   CGPoint(x: 196, y: 108),  CGPoint(x: 322, y: 108),   // Row 0
        CGPoint(x: 70, y: 269),   CGPoint(x: 196, y: 269),  CGPoint(x: 322, y: 269),   // Row 1  
        CGPoint(x: 70, y: 430),   CGPoint(x: 196, y: 430),  CGPoint(x: 322, y: 430)    // Row 2
    ]
    
    // 最终布局位置（四季牌位）
    private let finalPositions: [CGPoint] = [
        CGPoint(x: 196.5, y: 162),  // 春 (上移20pt)
        CGPoint(x: 281.5, y: 252),  // 夏 (右移15pt)
        CGPoint(x: 196.5, y: 342),  // 秋 (下移20pt)
        CGPoint(x: 111.5, y: 252)   // 冬 (左移15pt)
    ]
    
    // 标签配置
    private let seasonLabels = ["春", "夏", "秋", "冬"]
    private let labelPositions: [CGPoint] = [
        CGPoint(x: 196.5, y: 107),  // 春 (卡片上方15pt)
        CGPoint(x: 336.5, y: 252),  // 夏 (卡片右侧15pt)
        CGPoint(x: 196.5, y: 397),  // 秋 (卡片下方15pt)
        CGPoint(x: 56.5, y: 252)    // 冬 (卡片左侧15pt)
    ]
    
    // MARK: - 文字状态管理
    @State private var mainStatusText = "正在准备..."
    
    var body: some View {
        ZStack {
            // 背景色
            Color.hex("1A1A1A")
                .ignoresSafeArea()
            
            // 动画容器
            ZStack {
                // 卡片矩阵显示
                cardMatrix
                
                // 连接线（完成阶段显示）
                if currentPhase == .completing && showBorders {
                    connectionLinesView
                }
                
                // 标签
                if currentPhase == .completing {
                    seasonLabelsView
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
                RoundedRectangle(cornerRadius: 12)
                    .stroke(Color.hex("9D4EDD"), lineWidth: 2)
                    .opacity(isSelected && showBorders ? 1 : 0)
            )
            .shadow(
                color: Color.hex("9D4EDD").opacity(isSelected && showBorders ? 0.6 : 0),
                radius: isSelected && showBorders ? 8 : 0,
                x: 0,
                y: isSelected && showBorders ? 4 : 0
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
    
    // MARK: - 连接线视图
    private var connectionLinesView: some View {
        ZStack {
            // 上方连接线
            Rectangle()
                .fill(Color.hex("9D4EDD").opacity(0.6))
                .frame(width: 170, height: 2)
                .position(x: 196.5, y: 162)
            
            // 右侧连接线
            Rectangle()
                .fill(Color.hex("9D4EDD").opacity(0.6))
                .frame(width: 2, height: 180)
                .position(x: 281.5, y: 252)
            
            // 下方连接线
            Rectangle()
                .fill(Color.hex("9D4EDD").opacity(0.6))
                .frame(width: 170, height: 2)
                .position(x: 196.5, y: 342)
            
            // 左侧连接线
            Rectangle()
                .fill(Color.hex("9D4EDD").opacity(0.6))
                .frame(width: 2, height: 180)
                .position(x: 111.5, y: 252)
        }
        .opacity(showBorders ? 1 : 0)
        .animation(.easeInOut(duration: 0.5), value: showBorders)
    }
    
    // MARK: - 标签视图
    private var seasonLabelsView: some View {
        ZStack {
            ForEach(0..<4) { index in
                Text(seasonLabels[index])
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(.white)
                    .opacity(showLabels ? 1 : 0)
                    .position(labelPositions[index])
            }
        }
        .animation(.spring(response: 0.6, dampingFraction: 0.7).delay(0.1), value: showLabels)
    }
    
    // MARK: - 状态文字视图
    private var statusTextView: some View {
        Text(mainStatusText)
            .font(.system(size: 18, weight: .medium))
            .foregroundColor(.white)
            .position(CGPoint(x: 196, y: 522))
    }
    
    // MARK: - 初始化设置
    private func setupInitialState() {
        cardPositions = Array(repeating: animationCenter, count: 9)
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
        mainStatusText = "感受四季轮回..."
        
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
        mainStatusText = "选择进行中..."
        
        // 顺时针选择四张牌
        for i in 0..<4 {
            let delay = Double(i) * 0.5
            DispatchQueue.main.asyncAfter(deadline: .now() + delay) {
                withAnimation(.spring(response: 0.6, dampingFraction: 0.8)) {
                    selectedCards.insert(i)
                    cardScales[i] = 1.05
                    cardPositions[i] = finalPositions[i]
                    cardRotations[i] = 0
                }
            }
        }
        
        // 未选中卡片淡出
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
            withAnimation(.easeOut(duration: 0.5)) {
                for i in 4..<9 {
                    cardOpacities[i] = 0
                    cardScales[i] = 0.6
                }
            }
        }
    }
    
    private func animateCompletingPhase() {
        currentPhase = .completing
        mainStatusText = "选择完成"
        
        // 显示连接线
        withAnimation(.easeInOut(duration: 0.5)) {
            showBorders = true
        }
        
        // 显示标签
        withAnimation(.easeInOut(duration: 0.5).delay(0.3)) {
            showLabels = true
        }
        
        // 🎴 修复抽卡机制：从78张塔罗牌中随机抽取4张
        drawnCards = TarotCardData.drawRandomCards(count: 4)
        print("🍂 [四季牌阵] 随机抽取的卡牌: \(drawnCards)")
        
        // 标记动画完成
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
            isCompleted = true
        }
    }
    
    // MARK: - 安全数组访问
    private subscript(safe index: Int) -> CGPoint? {
        guard index >= 0, index < cardPositions.count else { return nil }
        return cardPositions[index]
    }
}

// MARK: - 预览
#Preview {
    SeasonalSpreadAnimation(
        spread: Spread(
            name: "四季牌阵",
            cardCount: 4,
            description: "探索四季轮回的占卜方式",
            structure: "正方形布局：春夏秋冬",
            useCase: "适合需要了解事物发展规律和周期性变化时使用"
        ),
        isCompleted: .constant(false),
        drawnCards: .constant([])
    )
} 