import SwiftUI

/// 二择一阵动画视图 - 基于圣三角阵验证架构
/// 复用核心技术：3×3矩阵、三段式旋转、Spring动画系统
/// 左右对称布局：A方案(左) vs B方案(右)
struct BinaryChoiceMatrixAnimation: View {
    
    // MARK: - 接口参数（与前两个动画保持一致）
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
    
    // 最终布局位置
    private let finalPositions: [CGPoint] = [
        // 左侧A组
        CGPoint(x: 126.5, y: 187),  // 影响1
        CGPoint(x: 126.5, y: 252),  // 现状
        CGPoint(x: 126.5, y: 317),  // 结果1
        // 右侧B组
        CGPoint(x: 266.5, y: 187),  // 影响2
        CGPoint(x: 266.5, y: 252),  // 对策
        CGPoint(x: 266.5, y: 317)   // 结果2
    ]
    
    // 标签配置
    private let choiceLabels = [
        // 左侧A组标签
        "影响", "现状", "结果A",
        // 右侧B组标签
        "影响", "对策", "结果B"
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
                    choiceLabelsView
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
            // 左侧垂直连接线
            Rectangle()
                .fill(Color.hex("9D4EDD").opacity(0.6))
                .frame(width: 2, height: 80)
                .position(x: 126.5, y: 252)
            
            // 右侧垂直连接线
            Rectangle()
                .fill(Color.hex("9D4EDD").opacity(0.6))
                .frame(width: 2, height: 80)
                .position(x: 266.5, y: 252)
            
            // 中央水平连接线
            Rectangle()
                .fill(Color.hex("9D4EDD").opacity(0.6))
                .frame(width: 140, height: 2)
                .position(x: 196.5, y: 252)
        }
        .opacity(showBorders ? 1 : 0)
        .animation(.easeInOut(duration: 0.5), value: showBorders)
    }
    
    // MARK: - 标签视图
    private var choiceLabelsView: some View {
        ZStack {
            // 左侧标签
            ForEach(0..<3) { index in
                Text(choiceLabels[index])
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(.white)
                    .opacity(showLabels ? 1 : 0)
                    .position(x: 56.5, y: finalPositions[index].y)
            }
            
            // 右侧标签
            ForEach(3..<6) { index in
                Text(choiceLabels[index])
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(.white)
                    .opacity(showLabels ? 1 : 0)
                    .position(x: 336.5, y: finalPositions[index].y)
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
        mainStatusText = "感受两种可能..."
        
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
        
        // 选择左侧三张卡片
        for i in 0..<3 {
            let delay = Double(i) * 0.3
            DispatchQueue.main.asyncAfter(deadline: .now() + delay) {
                withAnimation(.spring(response: 0.6, dampingFraction: 0.8)) {
                    selectedCards.insert(i)
                    cardScales[i] = 1.05
                    cardPositions[i] = finalPositions[i]
                    cardRotations[i] = 0
                }
            }
        }
        
        // 选择右侧三张卡片
        for i in 3..<6 {
            let delay = Double(i) * 0.3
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
                for i in 6..<9 {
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
        
        // 🎴 修复抽卡机制：从78张塔罗牌中随机抽取6张
        drawnCards = TarotCardData.drawRandomCards(count: 6)
        print("⚖️ [二择一阵] 随机抽取的卡牌: \(drawnCards)")
        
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
    BinaryChoiceMatrixAnimation(
        spread: Spread(
            name: "二择一阵",
            cardCount: 6,
            description: "探索两种可能性的占卜方式",
            structure: "左右对称：A方案 vs B方案",
            useCase: "适合需要在两个选择之间做决定时使用"
        ),
        isCompleted: .constant(false),
        drawnCards: .constant([])
    )
} 