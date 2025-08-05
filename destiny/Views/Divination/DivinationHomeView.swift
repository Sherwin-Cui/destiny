import SwiftUI

/// 占卜主页视图
struct DivinationHomeView: View {
    // 移除旧的导航状态
    // @State private var showingCategorySelection = false
    
    var body: some View {
        ZStack {
            // 背景渐变 - 与历史页面保持一致
            LinearGradient(
                colors: [
                    Color.hex("1A1A1A"),
                    Color.hex("1A1A1A")
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()
            
            VStack(spacing: 30) {
                // 品牌Logo
                Image(systemName: "sparkles")
                    .font(.system(size: 48))
                    .foregroundColor(.hex("7B2CBF"))
                    .padding(.top, 60)
                
                Text("Destiny")
                    .font(.custom("SFProDisplay-Bold", size: 32))
                    .foregroundColor(Color.hex("FFFFFF"))
                
                Spacer()
                
                // 开始占卜按钮
                NavigationLink(value: DivinationDestination.categorySelection) {
                    HStack {
                        Image(systemName: "sparkles")
                            .font(.title2)
                        Text("开始占卜")
                            .font(.title3.bold())
                    }
                    .frame(width: 280, height: 56)
                    .foregroundColor(.white)
                    .background(
                        LinearGradient(
                            gradient: Gradient(colors: [
                                Color.hex("7B2CBF"),
                                Color.hex("9A4DE8"),
                                Color.hex("FFD700")
                            ]),
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                    .cornerRadius(28)
                    .shadow(color: Color.hex("7B2CBF").opacity(0.4),
                            radius: 8, x: 0, y: 4)
                }
                .buttonStyle(ScaleButtonStyle())
                
                Spacer()
            }
        }
        .toolbarBackground(.hidden, for: .navigationBar)
        .toolbarColorScheme(.dark, for: .navigationBar)
        // 移除旧的导航目标
        // .navigationDestination(isPresented: $showingCategorySelection) {
        //     CategorySelectionView()
        // }
    }
}

/// 自定义按钮样式
struct ScaleButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.95 : 1)
            .animation(.easeInOut(duration: 0.2), value: configuration.isPressed)
    }
}

// MARK: - 预览
#Preview {
    DivinationHomeView()
} 