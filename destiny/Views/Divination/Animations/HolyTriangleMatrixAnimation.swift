import SwiftUI

/// 圣三角阵 - 极简卡片翻转矩阵动画
/// 优化版：iOS原生流畅动画 + 居中布局
struct HolyTriangleMatrixAnimation: View {
    let spread: Spread
    @Binding var isCompleted: Bool
    @Binding var drawnCards: [String]
    
    // MARK: - 动画状态管理
    @State private var animationPhase: AnimationPhase = .preparing
    @State private var animationProgress: Double = 0.0
    
    // MARK: - 卡片状态
    @State private var cardPositions: [CGPoint] = []
    @State private var cardRotations: [Double] = Array(repeating: 0, count: 9)
    @State private var cardOpacities: [Double] = Array(repeating: 0, count: 9)
    @State private var cardScales: [Double] = Array(repeating: 0.1, count: 9)
    @State private var selectedCardIndices: [Int] = []
    @State private var finalCards: [String] = []
    
    // MARK: - 文字状态
    @State private var statusText = "正在准备..."
    @State private var subText = "圣三角牌阵 - 探索过去现在未来"
    @State private var progressText = ""
    @State private var cardLabels: [String] = ["", "", ""]
    @State private var labelOpacities: [Double] = [0, 0, 0]
    
    // MARK: - 优化后的常量定义 (上移半张卡牌高度)
    private let screenCenter = CGPoint(x: 196.5, y: 426) // 屏幕真正中心
    private let animationCenter = CGPoint(x: 196.5, y: 252) // 动画中心再上移68pt
    private let cardSize = CGSize(width: 90, height: 135) // 1.5倍大小
    
    // 3x3矩阵，左右间距126pt，上下间距161pt，补偿透视投影重叠
    private let matrixPositions: [CGPoint] = [
        CGPoint(x: 70, y: 108), CGPoint(x: 196, y: 108), CGPoint(x: 322, y: 108),  // 上行
        CGPoint(x: 70, y: 269), CGPoint(x: 196, y: 269), CGPoint(x: 322, y: 269),  // 中行，间距161pt
        CGPoint(x: 70, y: 430), CGPoint(x: 196, y: 430), CGPoint(x: 322, y: 430)   // 下行，间距161pt
    ]
    
    // 最终三角位置 (调整到矩阵中心区域)
    private let finalPositions: [CGPoint] = [
        CGPoint(x: 196, y: 190), // 过去 - 顶点
        CGPoint(x: 136, y: 310), // 现在 - 左下
        CGPoint(x: 256, y: 310)  // 未来 - 右下
    ]
    
    private let cardNames = ["愚者", "魔术师", "女祭司", "女皇", "皇帝", "教皇", "恋人", "战车", "力量"]
    
    // MARK: - 动画阶段枚举
    enum AnimationPhase {
        case preparing
        case shuffling
        case selecting
        case completing
    }
    
    var body: some View {
        ZStack {
            // 动画卡片
            cardMatrix
            
            // 连接线（最终阶段）
            if animationPhase == .completing {
                triangleConnectionLines
            }
            
            // 状态文字 (移到下方)
            statusTextView
        }
        .onAppear {
            initializeAnimation()
        }
    }
    
    // MARK: - 卡片矩阵
    private var cardMatrix: some View {
        ZStack {
            ForEach(0..<9, id: \.self) { index in
                cardView(for: index)
            }
        }
    }
    
    // MARK: - 单个卡片视图
    private func cardView(for index: Int) -> some View {
        let position = index < cardPositions.count ? cardPositions[index] : animationCenter
        let isSelected = selectedCardIndices.contains(index)
        
        return RoundedRectangle(cornerRadius: 12) // 更大圆角适配大卡片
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
            .overlay(
                // 卡片内容 - 只在选中后显示文字
                Group {
                    if isSelected && animationPhase != .shuffling && selectedCardIndices.firstIndex(of: index) != nil {
                        // 只有选中状态且非翻转阶段才显示最终卡牌文字
                        let cardIndex = selectedCardIndices.firstIndex(of: index) ?? 0
                        Text(cardIndex < finalCards.count ? finalCards[cardIndex] : "")
                            .font(.system(size: 16, weight: .medium))
                            .foregroundColor(.white)
                            .opacity(animationPhase == .selecting ? 0.0 : 1.0) // 选择阶段先隐藏，完成阶段才显示
                            .animation(.easeIn(duration: 0.8).delay(0.5), value: animationPhase)
                    }
                }
            )
            .overlay(
                // 选中边框 - 基于缩放状态显示，而不是选中状态
                RoundedRectangle(cornerRadius: 12)
                    .stroke(Color.hex("FFD700"), lineWidth: cardScales[index] > 1.05 ? 4 : 0) // 当缩放>1.05时显示边框
                    .shadow(color: Color.hex("FFD700").opacity(0.6), radius: cardScales[index] > 1.05 ? 12 : 0)
            )
            .frame(width: cardSize.width, height: cardSize.height)
            .scaleEffect(cardScales[index])
            .opacity(cardOpacities[index])
            .rotation3DEffect(
                .degrees(cardRotations[index]),
                axis: (x: 0, y: 1, z: 0),
                perspective: 0.3
            )
            .position(position)
            .overlay(
                // 卡片标签
                cardLabelView(for: index)
            )
    }
    
    // MARK: - 卡片标签
    private func cardLabelView(for index: Int) -> some View {
        Group {
            if let selectedIndex = selectedCardIndices.firstIndex(of: index),
               selectedIndex < cardLabels.count,
               !cardLabels[selectedIndex].isEmpty {
                
                VStack(spacing: 4) {
                    Text(cardLabels[selectedIndex])
                        .font(.system(size: 14, weight: .medium)) // 放大标签字体
                        .foregroundColor(.hex("FFD700"))
                        .padding(.horizontal, 12)
                        .padding(.vertical, 6)
                        .background(
                            Color.hex("FFD700").opacity(0.15)
                                .cornerRadius(8)
                        )
                }
                .opacity(labelOpacities[selectedIndex])
                .scaleEffect(labelOpacities[selectedIndex])
                .position(x: cardPositions[index].x, y: cardPositions[index].y - 80) // 偏移距离保持不变
            }
        }
    }
    
    // MARK: - 三角连接线
    private var triangleConnectionLines: some View {
        ZStack {
            // 过去 -> 现在
            Line(from: finalPositions[0], to: finalPositions[1])
                .stroke(Color.hex("FFD700"), lineWidth: 3) // 增加线宽
                .opacity(0.4)
            
            // 现在 -> 未来
            Line(from: finalPositions[1], to: finalPositions[2])
                .stroke(Color.hex("FFD700"), lineWidth: 3)
                .opacity(0.4)
            
            // 未来 -> 过去
            Line(from: finalPositions[2], to: finalPositions[0])
                .stroke(Color.hex("FFD700"), lineWidth: 3)
                .opacity(0.4)
        }
        .transition(.opacity)
    }
    
    // MARK: - 状态文字视图 (下移10pt增加间距)
    private var statusTextView: some View {
        VStack(spacing: 8) {
            // 主状态文字
            Text(statusText)
                .font(.system(size: 18, weight: .medium)) // 增加字体大小和权重
                .foregroundColor(.white)
                .position(x: screenCenter.x, y: 522) // 下移10pt
            
            // 子状态文字
            Text(subText)
                .font(.system(size: 16, weight: .regular))
                .foregroundColor(.hex("9D4EDD"))
                .position(x: screenCenter.x, y: 552) // 下移10pt
            
            // 进度指示
            if !progressText.isEmpty {
                Text(progressText)
                    .font(.system(size: 16, weight: .medium))
                    .foregroundColor(.hex("FFD700")) // 改为金色
                    .position(x: screenCenter.x, y: 582) // 下移10pt
            }
        }
    }
    
    // MARK: - 初始化动画
    private func initializeAnimation() {
        setupInitialState()
        startAnimationSequence()
    }
    
    private func setupInitialState() {
        cardPositions = Array(repeating: animationCenter, count: 9)
        finalCards = TarotCardData.drawRandomCards(count: 3)
        print("🔺 [圣三角阵] 随机抽取的卡牌: \(finalCards)")
    }
    
    // MARK: - 动画序列
    private func startAnimationSequence() {
        // T=0-1500ms: 矩阵展开阶段
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
            matrixExpansionPhase()
        }
        
        // T=1500-5000ms: 缓慢翻转阶段  
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
            shufflingPhase()
        }
        
        // T=5800-8800ms: 逐个锁定阶段（确保三段式旋转完全结束后0.5秒）
        DispatchQueue.main.asyncAfter(deadline: .now() + 5.8) {
            selectionPhase()
        }
        
        // 注意：completionPhase现在由showSelectedCardsBorderAndLabels自动调用
    }
    
    // MARK: - 阶段1：矩阵展开 (T=0-1500ms) - 使用iOS原生spring动画
    private func matrixExpansionPhase() {
        animationPhase = .preparing
        statusText = "正在准备..."
        subText = "圣三角牌阵 - 探索过去现在未来"
        
        // 使用spring动画替代生硬的timingCurve
        withAnimation(.spring(response: 1.2, dampingFraction: 0.75, blendDuration: 0.5)) {
            for i in 0..<9 {
                cardPositions[i] = matrixPositions[i]
                cardOpacities[i] = 1.0
                cardScales[i] = 1.0
            }
        }
    }
    
    // MARK: - 阶段2：高速翻转 (T=1500-4000ms) - 三段式缓动旋转
    private func shufflingPhase() {
        animationPhase = .shuffling
        statusText = "正在洗牌..."
        subText = "命运之轮正在转动..."
        progressText = "●○○"
        
        // 启动三段式缓动旋转：缓动进入→连续转动→缓动停止
        startThreePhaseRotation()
        
        // 进度更新
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.8) {
            progressText = "●●○"
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.6) {
            progressText = "●●●"
        }
    }
    
    private func startThreePhaseRotation() {
        // 为每个卡片启动独立的三段式旋转动画
        for i in 0..<9 {
            startCardThreePhaseRotation(index: i)
        }
    }
    
    private func startCardThreePhaseRotation(index: Int) {
        // 为每个卡片添加随机延迟，让开始更自然
        let randomDelay = Double.random(in: 0...0.2)
        
        DispatchQueue.main.asyncAfter(deadline: .now() + randomDelay) {
            // 新的三段式速度曲线：加速→最高速→预减速
            // 阶段1：缓动加速 (0.6秒) - 从静止加速到中等速度
            withAnimation(.easeIn(duration: 0.6)) {
                cardRotations[index] += 360 // 1圈缓动加速
            }
            
            // 阶段2：高速转动 (2.4秒) - 在第1阶段完全结束后开始最高速度
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.6) {
                withAnimation(.linear(duration: 2.4)) {
                    cardRotations[index] += 1440 // 4圈高速匀速转动
                }
            }
            
            // 阶段3：缓动减速 (1.0秒) - 在第2阶段完全结束后开始减速
            DispatchQueue.main.asyncAfter(deadline: .now() + 3.0) {
                withAnimation(.easeOut(duration: 1.0)) {
                    cardRotations[index] += 360 // 1圈缓动减速
                }
            }
        }
    }
    
    // MARK: - 阶段3：逐个锁定 (T=5800-6800ms) - 使用弹性动画
    private func selectionPhase() {
        animationPhase = .selecting
        statusText = "选择中..."
        progressText = ""
        
        // T=5800: 锁定位置4 (中心位置)
        selectCardWithLabel(index: 4, label: "过去", delay: 0.0)
        
        // T=6133: 锁定位置0 (左上)
        selectCardWithLabel(index: 0, label: "现在", delay: 0.4)
        
        // T=6466: 锁定位置8 (右下)
        selectCardWithLabel(index: 8, label: "未来", delay: 0.8)
        
        // 未选中卡片淡出
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.2) {
            fadeOutUnselectedCards()
        }
    }
    
    private func selectCardWithLabel(index: Int, label: String, delay: Double) {
        DispatchQueue.main.asyncAfter(deadline: .now() + delay) {
            selectedCardIndices.append(index)
            
            let labelIndex = selectedCardIndices.count - 1
            if labelIndex < cardLabels.count {
                cardLabels[labelIndex] = label
            }
            
            // 优化角度对齐算法
            withAnimation(.easeOut(duration: 1.0)) {
                let currentRotation = cardRotations[index]
                // 确保最终旋转角度是360的整数倍
                let rotationCycles = ceil(currentRotation / 360)
                cardRotations[index] = rotationCycles * 360
            }
        }
    }
    
    private func fadeOutUnselectedCards() {
        // 第一步：让未选中的卡片精确停止旋转到0度
        for i in 0..<9 {
            if !selectedCardIndices.contains(i) {
                withAnimation(.easeOut(duration: 0.8)) {
                    let currentRotation = cardRotations[i]
                    // 精确角度对齐：确保停止在0度位置
                    let rotationCycles = round(currentRotation / 360)
                    let finalRotation = rotationCycles * 360
                    cardRotations[i] = finalRotation
                }
            }
        }
        
        // 第二步：延迟0.3秒后开始淡出动画
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
            withAnimation(.easeOut(duration: 0.8)) {
                for i in 0..<9 {
                    if !selectedCardIndices.contains(i) {
                        cardOpacities[i] = 0
                        cardScales[i] = 0.6 // 稍微缩小
                    }
                }
            }
        }
        
        // 第三步：淡出完成后，立即显示标签
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.1) { // 0.3 + 0.8 = 1.1秒淡出完成
            showLabelsAfterFadeOut()
        }
        
        // 第四步：标签显示后，再显示边框并进入完成阶段
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.6) { // 淡出完成0.5秒后显示边框
            showSelectedCardsBorders()
        }
    }
    
    // 淡出完成后立即显示标签
    private func showLabelsAfterFadeOut() {
        for index in 0..<selectedCardIndices.count {
            withAnimation(.spring(response: 0.5, dampingFraction: 0.8, blendDuration: 0.2).delay(Double(index) * 0.15)) {
                if index < labelOpacities.count {
                    labelOpacities[index] = 1.0
                }
            }
        }
    }
    
    // 显示选中卡片的边框（标签已经在淡出后显示）
    private func showSelectedCardsBorders() {
        // 显示边框（通过缩放效果）
        for (index, selectedIndex) in selectedCardIndices.enumerated() {
            withAnimation(.spring(response: 0.6, dampingFraction: 0.75, blendDuration: 0.3).delay(Double(index) * 0.2)) {
                cardScales[selectedIndex] = 1.1 // 轻微放大显示选中状态
            }
        }
        
        // 边框显示完成后进入完成阶段
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.8) { // 等待所有边框显示完成
            completionPhase()
        }
    }
    
    // MARK: - 阶段4：三角重组 (T=5000-6000ms) - 流畅的重组动画
    private func completionPhase() {
        animationPhase = .completing
        statusText = "占卜完成"
        subText = "点击查看详细解读"
        
        // 移动到最终三角位置 - 使用优化的弹性动画
        withAnimation(.spring(response: 1.4, dampingFraction: 0.7, blendDuration: 0.6)) {
            for (i, selectedIndex) in selectedCardIndices.enumerated() {
                if i < finalPositions.count {
                    cardPositions[selectedIndex] = finalPositions[i]
                    // 恢复到正常尺寸，避免选中时的1.1倍缩放影响
                    cardScales[selectedIndex] = 1.0
                }
            }
        }
        
        // 显示连接线 - 延迟让重组完成
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.8) {
            // 连接线通过 triangleConnectionLines 视图自动显示
        }
        
        // 完成动画
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
            drawnCards = finalCards
            isCompleted = true
        }
    }
}

// MARK: - 辅助视图：直线
struct Line: Shape {
    let from: CGPoint
    let to: CGPoint
    
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: from)
        path.addLine(to: to)
        return path
    }
}

// MARK: - 预览
struct HolyTriangleMatrixAnimation_Previews: PreviewProvider {
    static var previews: some View {
        ZStack {
            Color.hex("1A1A1A").ignoresSafeArea()
            HolyTriangleMatrixAnimation(
                spread: Spread(
                    name: "圣三角", 
                    cardCount: 3, 
                    description: "test", 
                    structure: "test", 
                    useCase: "test"
                ),
                isCompleted: .constant(false),
                drawnCards: .constant([])
            )
        }
    }
} 