import SwiftUI

/// 抽卡动画页面 - 极简卡片翻转矩阵
/// 新版Material Design风格，专注圣三角阵
struct CardDrawingView: View {
    let spread: Spread
    let question: String
    let divinationType: String
    
    // 状态管理
    @State private var showQuestionDialog = true
    @State private var userQuestion = ""
    @State private var canStartAnimation = false
    @State private var isAnimationCompleted = false
    @State private var drawnCards: [String] = []
    
    // 导航管理器
    @EnvironmentObject var navigationManager: DivinationNavigationManager
    
    var body: some View {
        GeometryReader { geometry in
            ZStack {
                // 简洁背景
                backgroundView
                
                VStack(spacing: 0) {
                    // 顶部信息区 
                    headerView
                        .frame(height: geometry.size.height * 0.25)
                    
                    // 动画区域
                    if canStartAnimation {
                    animationArea
                        .frame(height: geometry.size.height * 0.55)
                    }
                    
                    // 底部状态区
                    bottomStatusView
                        .frame(height: geometry.size.height * 0.2)
                }
            }
            .overlay {
                if showQuestionDialog {
                    Color.black.opacity(0.5)
                        .ignoresSafeArea()
                        .transition(.opacity)
                    
                    QuestionDialog(
                        isShowing: $showQuestionDialog,
                        question: $userQuestion,
                        canStartAnimation: $canStartAnimation
                    )
                    .transition(.asymmetric(
                        insertion: .scale(scale: 1.0).combined(with: .opacity),
                        removal: .opacity
                    ))
                }
            }
        }
        .onChange(of: isAnimationCompleted) { _, completed in
            if completed && canStartAnimation {
                print("🎬 动画完成，准备跳转到结果页面")
                DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
                    navigationManager.navigateToResult(
                        spread: spread,
                        drawnCards: drawnCards,
                        question: userQuestion,
                        divinationType: divinationType
                    )
                    print("✅ 触发跳转到结果页面")
                }
            }
        }
        .toolbar(.hidden, for: .tabBar)
        .navigationBarTitleDisplayMode(.inline)
        .toolbarBackground(.hidden, for: .navigationBar)
    }
    
    // MARK: - 视图组件
    
    /// 简洁深色背景
    private var backgroundView: some View {
        LinearGradient(
            gradient: Gradient(colors: [
                Color.hex("1A1A1A"),
                Color.hex("2D2D2D")
            ]),
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
        .ignoresSafeArea()
    }
    
    /// 顶部信息区
    private var headerView: some View {
        VStack(spacing: 20) {
            // 牌阵名称
            Text(spread.name)
                .font(.system(size: 28, weight: .bold))
                .foregroundColor(.white)
            
            // 副标题 - 根据牌阵类型显示不同内容
            Text(getSubtitle(for: spread.name))
                .font(.system(size: 16, weight: .medium))
                .foregroundColor(.white.opacity(0.8))
        }
        .padding(.horizontal, 32)
        .padding(.top, 20)
    }
    
    /// 动画区域 - 集成动画组件
    private var animationArea: some View {
        ZStack {
            animationContent
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
    
    /// 动画内容视图
    private var animationContent: some View {
        Group {
            switch spread.name {
            case "圣三角":
                HolyTriangleMatrixAnimation(
                    spread: spread,
                    isCompleted: $isAnimationCompleted,
                    drawnCards: $drawnCards
                )
            case "四元素阵":
                FourElementsMatrixAnimation(
                    spread: spread,
                    isCompleted: $isAnimationCompleted,
                    drawnCards: $drawnCards
                )
            case "二择一阵":
                BinaryChoiceMatrixAnimation(
                    spread: spread,
                    isCompleted: $isAnimationCompleted,
                    drawnCards: $drawnCards
                )
            case "七脉轮阵":
                ChakraMatrixAnimation(
                    spread: spread,
                    isCompleted: $isAnimationCompleted,
                    drawnCards: $drawnCards
                )
            case "四季牌阵":
                SeasonalSpreadAnimation(
                    spread: spread,
                    isCompleted: $isAnimationCompleted,
                    drawnCards: $drawnCards
                )
            default:
                Text("暂不支持该牌阵")
                    .foregroundColor(.white)
            }
        }
    }
    
    /// 底部状态区（简化 - 状态文字由动画组件管理）
    private var bottomStatusView: some View {
        VStack(spacing: 16) {
            // 动画组件会管理状态文字，这里保持空白
            Spacer()
        }
        .padding(.bottom, 30)
    }
    
    // MARK: - 辅助函数
    
    /// 根据牌阵类型获取对应的副标题
    private func getSubtitle(for spreadName: String) -> String {
        switch spreadName {
        case "圣三角":
            return "探索过去现在未来"
        case "四元素阵":
            return "探索自然平衡"
        case "七脉轮阵":
            return "能量觉醒之旅"
        case "二择一阵":
            return "抉择的智慧"
        case "四季牌阵":
            return "时光流转的智慧"
        default:
            return "命运的指引"
        }
    }
}

/// 问题输入对话框
struct QuestionDialog: View {
    @Binding var isShowing: Bool
    @Binding var question: String
    @Binding var canStartAnimation: Bool
    @FocusState private var isInputFocused: Bool
    
    // 触觉反馈生成器
    private let impactFeedback = UIImpactFeedbackGenerator(style: .medium)
    
    var body: some View {
        ZStack {
            // 深色背景
            Color.hex("1A1A1A")
                .ignoresSafeArea()
                .onTapGesture {
                    // 点击背景收起键盘
                    isInputFocused = false
                }
            
            // 对话框内容
            VStack(spacing: 24) {
                // 标题
                Text("请输入您的问题✨")
                    .font(.system(size: 24, weight: .bold))
                    .foregroundColor(.white)
                
                // 输入框
                TextField("", text: $question, prompt: Text("在此输入您想问的问题...")
                    .foregroundColor(Color.white.opacity(0.6)))
                    .font(.system(size: 16))
                    .foregroundColor(.white)
                    .padding(16)
                    .background(Color.hex("242424"))
                    .cornerRadius(12)
                    .textFieldStyle(PlainTextFieldStyle())
                    .multilineTextAlignment(.center)
                    .focused($isInputFocused)
                    .submitLabel(.done)
                    .onSubmit {
                        // 防止回车键触发跳转
                        isInputFocused = false
                    }
                
                // 完成按钮
                Button(action: {
                    completeInput()
                }) {
                    Text("完成√")
                        .font(.system(size: 16, weight: .medium))
                        .foregroundColor(.white)
                        .frame(width: 200, height: 44)
                        .background(
                            LinearGradient(
                                colors: [
                                    Color.hex("7B2CBF"), 
                                    Color.hex("9A4DE8"),
                                    Color.hex("FFD700").opacity(0.8)
                                ],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .cornerRadius(12)
                        .shadow(color: Color.hex("7B2CBF").opacity(0.4), radius: 8, x: 0, y: 4)
                }
                .buttonStyle(ScaleButtonStyle())
                .disabled(question.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
            }
            .padding(32)
            .frame(width: 300)
            .background(
                RoundedRectangle(cornerRadius: 16)
                    .fill(Color.hex("1A1A1A"))
                    .background(
                        RoundedRectangle(cornerRadius: 16)
                            .fill(.ultraThinMaterial)
                    )
            )
        }
        .transition(.opacity.combined(with: .scale))
    }
    
    // 完成输入的统一处理函数
    private func completeInput() {
        // 先收起键盘
        isInputFocused = false
        
        // 检查输入是否有效
        let trimmedQuestion = question.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedQuestion.isEmpty else { return }
        
        // 触觉反馈
        impactFeedback.impactOccurred()
        
        // 关闭对话框并开始动画
        withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) {
            isShowing = false
            canStartAnimation = true
        }
    }
}

// MARK: - 预览
struct CardDrawingView_Previews: PreviewProvider {
    static var previews: some View {
        NavigationStack {
            CardDrawingView(spread: sampleSpread, question: "今日占卜", divinationType: "感情")
        }
    }
}

/// 示例牌阵数据
private let sampleSpread = Spread(
    name: "圣三角",
    cardCount: 3,
    description: "三角形牌阵，探索过去、现在、未来的时间流向，适合爱情、感情相关问题的占卜。",
    structure: "过去 - 现在 - 未来",
    useCase: "适合感情、爱情相关问题的占卜，通过时间维度分析情感发展"
)