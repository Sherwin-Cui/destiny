import SwiftUI

/// 启动页视图
struct LaunchScreen: View {
    // 动画状态
    @State private var isAnimating = false
    @State private var fadeInOpacity = 0.0
    @State private var scale = 0.8
    @State private var rotation: Double = 0
    
    // 环境变量，用于控制启动页的显示状态
    @Environment(\.colorScheme) var colorScheme
    
    // 品牌名称动画的字母
    private let letters = Array("DESTINY")
    @State private var letterOpacities: [Double]
    
    // 初始化字母动画状态
    init() {
        _letterOpacities = State(initialValue: Array(repeating: 0, count: 7))
    }
    
    var body: some View {
        ZStack {
            // 背景
            background
            
            // 主要内容
            VStack(spacing: 20) {
                // 塔罗牌动画图标
                tarotCardSymbol
                
                // 品牌名称动画
                brandName
            }
        }
        .onAppear {
            startAnimations()
        }
    }
    
    // MARK: - 视图组件
    
    /// 背景渐变
    private var background: some View {
        LinearGradient(
            gradient: Gradient(colors: [
                Color(hex: "7B2CBF"),
                Color(hex: "9D4EDD")
            ]),
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
        .ignoresSafeArea()
        .opacity(fadeInOpacity)
    }
    
    /// 塔罗牌符号动画
    private var tarotCardSymbol: some View {
        Image(systemName: "sparkles")
            .font(.system(size: 80))
            .foregroundColor(.white)
            .opacity(isAnimating ? 1 : 0)
            .scaleEffect(isAnimating ? 1 : 0.5)
            .rotationEffect(.degrees(rotation))
            .shadow(color: .white.opacity(0.3), radius: 10, x: 0, y: 0)
    }
    
    /// 品牌名称动画
    private var brandName: some View {
        HStack(spacing: 2) {
            ForEach(Array(letters.enumerated()), id: \.offset) { index, letter in
                Text(String(letter))
                    .font(.custom("SFProDisplay-Bold", size: 32))
                    .foregroundColor(.white)
                    .opacity(letterOpacities[index])
            }
        }
    }
    
    // MARK: - 动画方法
    
    /// 开始所有动画
    private func startAnimations() {
        // 背景渐入动画
        withAnimation(.easeIn(duration: 1.0)) {
            fadeInOpacity = 1.0
        }
        
        // 符号动画
        withAnimation(.spring(response: 0.8, dampingFraction: 0.6)) {
            isAnimating = true
            scale = 1.0
        }
        
        // 持续旋转动画
        withAnimation(.linear(duration: 6).repeatForever(autoreverses: false)) {
            rotation = 360
        }
        
        // 字母依次渐入动画
        for (index, _) in letters.enumerated() {
            withAnimation(.easeIn.delay(1.0 + Double(index) * 0.1)) {
                letterOpacities[index] = 1.0
            }
        }
    }
}

// MARK: - 辅助扩展

extension Color {
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 3: // RGB (12-bit)
            (a, r, g, b) = (255, (int >> 8) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17)
        case 6: // RGB (24-bit)
            (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8: // ARGB (32-bit)
            (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default:
            (a, r, g, b) = (1, 1, 1, 0)
        }
        self.init(
            .sRGB,
            red: Double(r) / 255,
            green: Double(g) / 255,
            blue:  Double(b) / 255,
            opacity: Double(a) / 255
        )
    }
}

// MARK: - 预览
#Preview {
    LaunchScreen()
} 