import SwiftUI

/// 四元素阵动画视图 - 基于圣三角阵验证架构
/// 复用核心技术：3×3矩阵、三段式旋转、Spring动画系统
/// 四元素十字布局：风(北)、火(东)、土(南)、水(西)
struct FourElementsMatrixAnimation: View {
    
    // MARK: - 接口参数（与圣三角阵保持一致）
    let spread: Spread
    @Binding var isCompleted: Bool
    @Binding var drawnCards: [String]
    
    // MARK: - 动画状态管理（继承圣三角阵）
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
    
    // MARK: - 坐标系统（基于圣三角阵验证坐标）
    private let animationCenter = CGPoint(x: 196.5, y: 252)  // 动画中心点
    private let cardSize = CGSize(width: 90, height: 135)    // 1.5倍卡片尺寸
    
    // 3×3矩阵布局（上下间距161pt，左右间距126pt - 含透视修复）
    private let matrixPositions: [CGPoint] = [
        CGPoint(x: 70, y: 108),   CGPoint(x: 196, y: 108),  CGPoint(x: 322, y: 108),   // Row 0
        CGPoint(x: 70, y: 269),   CGPoint(x: 196, y: 269),  CGPoint(x: 322, y: 269),   // Row 1  
        CGPoint(x: 70, y: 430),   CGPoint(x: 196, y: 430),  CGPoint(x: 322, y: 430)    // Row 2
    ]
    
    // 四元素选择位置：1(上中), 3(左中), 5(右中), 7(下中)
    private let selectedPositions: Set<Int> = [1, 3, 5, 7]
    
    // 四元素最终十字布局（调整间距确保不重叠）
    private let finalElementPositions: [CGPoint] = [
        CGPoint(x: 196.5, y: 160),  // 风(北) - 位置1
        CGPoint(x: 106.5, y: 252),  // 水(西) - 位置3  
        CGPoint(x: 286.5, y: 252),  // 火(东) - 位置5
        CGPoint(x: 196.5, y: 344)   // 土(南) - 位置7
    ]
    
    // MARK: - 四元素配置
    private let elementNames = ["风", "水", "火", "土"]
    private let elementColors: [Color] = [
        Color.hex("87CEEB"),  // 风元素：天空蓝
        Color.hex("4682B4"),  // 水元素：海洋蓝
        Color.hex("FF6B47"),  // 火元素：火焰红
        Color.hex("8B4513")   // 土元素：大地棕
    ]
    
    // MARK: - 文字状态管理
    @State private var mainStatusText = "正在准备..."
    @State private var subStatusText = "四元素牌阵 - 探索自然平衡"
    @State private var progressText = "风●火○土○水○"
    
    var body: some View {
        ZStack {
            // 背景色统一
            Color.hex("1A1A1A")
                .ignoresSafeArea()
            
            // 动画容器
            ZStack {
                // 卡片矩阵显示
                cardMatrix
                
                // 四元素连接线（十字形）
                if currentPhase == .completing && showBorders {
                    elementConnectionLines()
                }
            }
            
            // 状态文字显示
            VStack {
                Spacer()
                statusTextView()
                    .padding(.bottom, 100)
            }
        }
        .onAppear {
            setupInitialState()
            startAnimation()
        }
    }
    
    private var cardMatrix: some View {
        ZStack {
            ForEach(0..<9, id: \.self) { index in
                cardView(at: index)
                    .animation(
                        .spring(response: 0.6, dampingFraction: 0.8),
                        value: cardScales[index]
                    )
                    .animation(
                        .spring(response: 0.6, dampingFraction: 0.8),
                        value: cardOpacities[index]
                    )
                    .animation(
                        .spring(response: 0.6, dampingFraction: 0.8),
                        value: cardPositions[safe: index] ?? animationCenter
                    )
            }
        }
    }
    
    // MARK: - 卡片视图组件
    private func cardView(at index: Int) -> some View {
        let isSelected = selectedCards.contains(index)
        let elementIndex = getElementIndex(for: index)
        let position = cardPositions[safe: index] ?? animationCenter
        let rotation = index < cardRotations.count ? cardRotations[index] : 0
        let scale = index < cardScales.count ? cardScales[index] : 0.1
        let opacity = index < cardOpacities.count ? cardOpacities[index] : 0
        
        return ZStack {
            // 卡片背景
            RoundedRectangle(cornerRadius: 12)
                .fill(LinearGradient(
                    gradient: Gradient(colors: [Color.hex("9D4EDD"), Color.hex("7B2CBF")]),
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                ))
                .frame(width: cardSize.width, height: cardSize.height)
                // 边框动画优化 - 使用主题色
                .overlay(
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(Color.hex("9D4EDD"), lineWidth: 4)
                        .opacity(isSelected && showBorders ? 1 : 0)
                        .animation(.spring(response: 0.8, dampingFraction: 0.7).delay(0.2), value: showBorders)
                )
                // 阴影动画优化 - 使用主题色
                .shadow(
                    color: Color.hex("9D4EDD").opacity(isSelected && showBorders ? 0.6 : 0),
                    radius: isSelected && showBorders ? 12 : 0,
                    x: 0,
                    y: isSelected && showBorders ? 4 : 0
                )
                .animation(.spring(response: 0.8, dampingFraction: 0.7).delay(0.3), value: showBorders)
        }
        .scaleEffect(scale)
        .opacity(opacity)
        .rotation3DEffect(
            .degrees(rotation),
            axis: (x: 0, y: 1, z: 0),
            perspective: 0.3
        )
        .position(position)
        .overlay(
            // 简化的元素标签显示
            Group {
                if isSelected && elementIndex >= 0 {
                    let labelOffset = getLabelOffset(for: elementIndex)
                    Text(elementNames[elementIndex])
                        .font(.system(size: 14, weight: .medium))
                        .foregroundColor(.white)
                        .offset(x: labelOffset.x, y: labelOffset.y)
                        .opacity(showLabels ? 1 : 0)
                        .scaleEffect(showLabels ? 1 : 0.8)
                        .animation(.spring(response: 0.6, dampingFraction: 0.7).delay(0.1), value: showLabels)
                }
            }
        )
    }
    
    // MARK: - 获取标签偏移量
    private func getLabelOffset(for elementIndex: Int) -> CGPoint {
        switch elementIndex {
        case 0: // 风（上）
            return CGPoint(x: 0, y: -85)
        case 1: // 水（左）
            return CGPoint(x: -85, y: 0)
        case 2: // 火（右）
            return CGPoint(x: 85, y: 0)
        case 3: // 土（下）
            return CGPoint(x: 0, y: 85)
        default:
            return .zero
        }
    }
    
    // MARK: - 四元素连接线优化
    private func elementConnectionLines() -> some View {
        ZStack {
            // 水平线（水-火）
            Rectangle()
                .fill(LinearGradient(
                    gradient: Gradient(colors: [Color.hex("9D4EDD"), Color.hex("9D4EDD")]),
                    startPoint: .leading,
                    endPoint: .trailing
                ))
                .frame(width: 180, height: 2)
                .position(CGPoint(x: 196.5, y: 252))
                .opacity(showBorders ? 0.6 : 0)
                .scaleEffect(x: showBorders ? 1 : 0, y: 1, anchor: .center)
                .animation(.spring(response: 0.8, dampingFraction: 0.7).delay(0.2), value: showBorders)
            
            // 垂直线（风-土）
            Rectangle()
                .fill(LinearGradient(
                    gradient: Gradient(colors: [Color.hex("9D4EDD"), Color.hex("9D4EDD")]),
                    startPoint: .top,
                    endPoint: .bottom
                ))
                .frame(width: 2, height: 184)
                .position(CGPoint(x: 196.5, y: 252))
                .opacity(showBorders ? 0.6 : 0)
                .scaleEffect(x: 1, y: showBorders ? 1 : 0, anchor: .center)
                .animation(.spring(response: 0.8, dampingFraction: 0.7).delay(0.3), value: showBorders)
        }
    }
    
    // MARK: - 状态文字显示
    private func statusTextView() -> some View {
        VStack(spacing: 10) {
            // 主状态文字
            Text(mainStatusText)
                .font(.system(size: 18, weight: .medium))
                .foregroundColor(.white)
                .position(CGPoint(x: 196, y: 522))
            
            // 副状态文字
            Text(subStatusText)
                .font(.system(size: 16, weight: .regular))
                .foregroundColor(Color.hex("9D4EDD"))
                .position(CGPoint(x: 196, y: 552))
            
            // 进度显示
            Text(progressText)
                .font(.system(size: 16, weight: .medium))
                .foregroundColor(Color.hex("FFD700"))
                .position(CGPoint(x: 196, y: 582))
        }
    }
    
    // MARK: - 初始化设置（复用圣三角阵）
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
    
    // MARK: - 动画主流程（9秒时序，基于圣三角阵）
    private func startAnimation() {
        // 阶段1: 矩阵展开 (T=0-1500ms)
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
            currentPhase = .shuffling
            expandMatrix()
        }
        
        // 阶段2: 三段式翻转 (T=1500-5000ms)
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
            startThreePhaseRotation()
        }
        
        // 阶段3: 四元素觉醒 (T=5800-7000ms)
        DispatchQueue.main.asyncAfter(deadline: .now() + 5.8) {
            currentPhase = .selecting
            startElementAwakening()
        }
        
        // 阶段4: 十字重组 (T=7600-9000ms)
        DispatchQueue.main.asyncAfter(deadline: .now() + 7.6) {
            currentPhase = .completing
            finalCrossArrangement()
        }
        
        // 动画完成 (T=9000ms)
        DispatchQueue.main.asyncAfter(deadline: .now() + 9.0) {
            // 🎴 修复抽卡机制：从78张塔罗牌中随机抽取4张
            drawnCards = TarotCardData.drawRandomCards(count: 4)
            isCompleted = true
            print("🔥 [四元素阵] 随机抽取的卡牌: \(drawnCards)")
        }
    }
    
    // MARK: - 阶段1: 矩阵展开（Spring动画）
    private func expandMatrix() {
        mainStatusText = "四元素汇聚中..."
        
        withAnimation(.spring(response: 1.2, dampingFraction: 0.75)) {
            cardPositions = matrixPositions
            cardOpacities = Array(repeating: 1.0, count: 9)
            cardScales = Array(repeating: 1.0, count: 9)
        }
    }
    
    // MARK: - 阶段2: 三段式翻转
    private func startThreePhaseRotation() {
        mainStatusText = "感受自然的力量..."
        subStatusText = "元素之力正在觉醒..."
        
        // 启动所有卡片的三段式旋转
        for i in 0..<9 {
            startCardRotation(for: i)
        }
        
        // 更新进度文字
        progressText = "风○火○土○水○"
    }
    
    private func startCardRotation(for index: Int) {
        let randomDelay = Double.random(in: 0...0.2)
            
            DispatchQueue.main.asyncAfter(deadline: .now() + randomDelay) {
            withAnimation(.timingCurve(0.4, 0, 0.2, 1, duration: 0.6)) {
                cardRotations[index] += 360
                }
                
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.6) {
                withAnimation(.timingCurve(0.1, 0, 0.9, 1, duration: 2.4)) {
                    cardRotations[index] += 1440
                    }
                
                DispatchQueue.main.asyncAfter(deadline: .now() + 2.4) {
                    withAnimation(.timingCurve(0.4, 0, 0.2, 1, duration: 1.0)) {
                        cardRotations[index] += 360
                    }
                }
            }
        }
    }
    
    // MARK: - 阶段3: 四元素觉醒
    private func startElementAwakening() {
        mainStatusText = "元素选择中..."
        subStatusText = "感受四元素的共鸣..."
        
        // 定义元素觉醒顺序：风→火→土→水
        let awakingOrder = [1, 5, 7, 3] // 上、右、下、左
        
        // 逐个选中元素位置
        for (index, position) in awakingOrder.enumerated() {
            DispatchQueue.main.asyncAfter(deadline: .now() + Double(index) * 0.25) {
                selectCard(position, elementIndex: index)
            }
        }
        
        // 未选中卡片淡出
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.2) {
            fadeOutUnselectedCards()
        }
        
        // 显示最终效果
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.2) {
            showFinalBordersAndLabels()
        }
    }
    
    private func selectCard(_ index: Int, elementIndex: Int) {
        selectedCards.insert(index)
        
        withAnimation(.spring(response: 0.6, dampingFraction: 0.7)) {
            let currentRotation = cardRotations[index]
            let rotationCycles = ceil(currentRotation / 360)
            cardRotations[index] = rotationCycles * 360
            cardScales[index] = 1.05
        }
        
        updateProgressText(elementIndex: elementIndex)
    }
    
    // MARK: - 卡片淡出动画
    private func fadeOutUnselectedCards() {
        for i in 0..<9 {
            if !selectedCards.contains(i) {
                withAnimation(.easeOut(duration: 0.8)) {
                    let currentRotation = cardRotations[i]
                let rotationCycles = round(currentRotation / 360)
                    cardRotations[i] = rotationCycles * 360
                }
            }
        }
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
            withAnimation(.easeOut(duration: 0.8)) {
                for i in 0..<9 {
                    if !selectedCards.contains(i) {
                        cardOpacities[i] = 0
                        cardScales[i] = 0.6
                    }
                }
            }
        }
    }
    
    // MARK: - 优化边框显示动画
    private func showFinalBordersAndLabels() {
        // 先显示标签
        withAnimation(.spring(response: 0.6, dampingFraction: 0.7)) {
            showLabels = true
        }
        
        // 延迟显示边框，创造层次感
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
            withAnimation(.spring(response: 0.8, dampingFraction: 0.7)) {
                showBorders = true
            }
        }
    }
    
    // MARK: - 阶段4: 十字重组（Spring动画）
    private func finalCrossArrangement() {
        mainStatusText = "四元素平衡达成"
        subStatusText = "四大元素已为你指引方向"
        progressText = "风●火●土●水●"
        
        withAnimation(.spring(response: 1.4, dampingFraction: 0.7)) {
            // 移动到最终十字布局
            let elementOrder = [1, 3, 5, 7]  // 对应风、水、火、土
            for (index, position) in elementOrder.enumerated() {
                if selectedCards.contains(position) {
                    cardPositions[position] = finalElementPositions[index]
                    cardScales[position] = 1.0  // 恢复正常大小
                }
            }
        }
        
        // 显示连接线
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
            showBorders = true
        }
    }
    
    // MARK: - 辅助函数
    private func getElementIndex(for position: Int) -> Int {
        switch position {
        case 1: return 0  // 风
        case 3: return 1  // 水
        case 5: return 2  // 火
        case 7: return 3  // 土
        default: return -1
        }
    }
    
    private func updateProgressText(elementIndex: Int) {
        let progressStates = [
            "风●火○土○水○",
            "风●火●土○水○", 
            "风●火●土●水○",
            "风●火●土●水●"
        ]
        
        if elementIndex < progressStates.count {
            progressText = progressStates[elementIndex]
        }
    }
    
    // MARK: - 安全数组访问扩展
    private subscript(safe index: Int) -> CGPoint? {
        guard index >= 0, index < cardPositions.count else { return nil }
        return cardPositions[index]
    }
}

// MARK: - 预览
#Preview {
    @Previewable @State var isCompleted = false
    @Previewable @State var drawnCards: [String] = []
    
    return FourElementsMatrixAnimation(
        spread: sampleFourElementsSpread,
        isCompleted: $isCompleted,
        drawnCards: $drawnCards
    )
}

/// 示例四元素牌阵数据
private let sampleFourElementsSpread = Spread(
    name: "四元素",
    cardCount: 4,
    description: "十字形牌阵，探索风、火、土、水四大元素的平衡与指引。",
    structure: "风(北) - 火(东) - 土(南) - 水(西)",
    useCase: "适合探索自然平衡、内在力量和环境能量的占卜"
) 