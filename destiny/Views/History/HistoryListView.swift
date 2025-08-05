import SwiftUI
import SwiftData

/// 历史记录列表页面
struct HistoryListView: View {
    // 设置导航栏外观
    private func setupNavigationAppearance() {
        DispatchQueue.main.async {
            if let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
               let window = windowScene.windows.first {
                let appearance = UINavigationBarAppearance()
                appearance.configureWithTransparentBackground()
                appearance.backgroundColor = UIColor.clear
                appearance.shadowColor = UIColor.clear
                // 明确设置标题颜色为白色
                appearance.titleTextAttributes = [
                    .foregroundColor: UIColor.white
                ]
                appearance.largeTitleTextAttributes = [
                    .foregroundColor: UIColor.white
                ]
                
                if let navController = window.rootViewController as? UINavigationController {
                    navController.navigationBar.standardAppearance = appearance
                    navController.navigationBar.compactAppearance = appearance
                    navController.navigationBar.scrollEdgeAppearance = appearance
                    // 强制设置为透明，防止滚动时变色
                    navController.navigationBar.isTranslucent = true
                }
            }
        }
    }
    
    // MARK: - 数据查询
    @Query(sort: \ReadingHistory.date, order: .reverse) private var allReadings: [ReadingHistory]
    @Environment(\.modelContext) private var modelContext
    
    // MARK: - 状态管理
    @State private var searchText = ""
    @State private var selectedFilter: FilterType = .all
    @State private var showingDeleteAlert = false
    @State private var recordToDelete: ReadingHistory?
    @State private var isRefreshing = false
    
    // MARK: - 筛选类型
    enum FilterType: String, CaseIterable {
        case all = "全部"
        case favorite = "收藏"
        case recent = "最近7天"
        case feeling = "感情占卜"
        case career = "事业占卜"
        case health = "健康占卜"
        case decision = "决策占卜"
        case fortune = "运势占卜"
        
        var icon: String {
            switch self {
            case .all: return "list.bullet"
            case .favorite: return "heart.fill"
            case .recent: return "clock.fill"
            case .feeling: return "heart"
            case .career: return "briefcase.fill"
            case .health: return "cross.fill"
            case .decision: return "arrow.triangle.branch"
            case .fortune: return "sparkles"
            }
        }
    }
    
    // MARK: - 计算属性
    private var filteredReadings: [ReadingHistory] {
        var readings = allReadings
        
        // 搜索过滤
        if !searchText.isEmpty {
            readings = readings.filter { reading in
                reading.question.localizedCaseInsensitiveContains(searchText) ||
                reading.spreadName.localizedCaseInsensitiveContains(searchText)
            }
        }
        
        // 类型过滤
        switch selectedFilter {
        case .all:
            break
        case .favorite:
            readings = readings.filter { $0.isFavorite }
        case .recent:
            let weekAgo = Calendar.current.date(byAdding: .day, value: -7, to: Date()) ?? Date()
            readings = readings.filter { $0.date >= weekAgo }
        case .feeling:
            readings = readings.filter { $0.spreadName.contains("圣三角") }
        case .career:
            readings = readings.filter { $0.spreadName.contains("四元素") }
        case .health:
            readings = readings.filter { $0.spreadName.contains("七脉轮") }
        case .decision:
            readings = readings.filter { $0.spreadName.contains("二择一") }
        case .fortune:
            readings = readings.filter { $0.spreadName.contains("四季") }
        }
        
        return readings
    }
    
    var body: some View {
        NavigationStack {
            ZStack {
                // 背景渐变
                LinearGradient(
                    colors: [
                        Color.hex("1A1A1A"),
                        Color.hex("1A1A1A")
                    ],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                .ignoresSafeArea()
                
                VStack(spacing: 0) {
                    // 搜索栏
                    searchSection
                    
                    // 筛选栏
                    filterSection
                    
                    // 历史记录列表
                    if filteredReadings.isEmpty {
                        emptyStateView
                    } else {
                        historyListContent
                    }
                }
                    }
        .navigationTitle("历史记录")
        .navigationBarTitleDisplayMode(.large)
        .toolbarBackground(.hidden, for: .navigationBar)
        .toolbarColorScheme(.dark, for: .navigationBar)
        .onAppear {
            setupNavigationAppearance()
        }
            .refreshable {
                await refreshData()
            }
            .alert("删除记录", isPresented: $showingDeleteAlert) {
                Button("取消", role: .cancel) { }
                Button("删除", role: .destructive) {
                    if let record = recordToDelete {
                        deleteReading(record)
                    }
                }
            } message: {
                Text("确定要删除这条占卜记录吗？此操作无法撤销。")
            }
        }
    }
    
    // MARK: - 搜索栏
    private var searchSection: some View {
        HStack {
            HStack {
                Image(systemName: "magnifyingglass")
                    .foregroundColor(.hex("999999"))
                
                TextField("搜索问题或牌阵", text: $searchText)
                    .textFieldStyle(PlainTextFieldStyle())
                
                if !searchText.isEmpty {
                    Button {
                        searchText = ""
                    } label: {
                        Image(systemName: "xmark.circle.fill")
                            .foregroundColor(.hex("999999"))
                    }
                }
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .background(Color.hex("2D2D2D"))
            .cornerRadius(10)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 8)
    }
    
    // MARK: - 筛选栏
    private var filterSection: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 12) {
                ForEach(FilterType.allCases, id: \.rawValue) { filter in
                    filterButton(filter)
                }
            }
            .padding(.horizontal, 16)
        }
        .padding(.vertical, 8)
    }
    
    private func filterButton(_ filter: FilterType) -> some View {
        Button {
            withAnimation(.easeInOut(duration: 0.2)) {
                selectedFilter = filter
            }
        } label: {
            HStack(spacing: 6) {
                Image(systemName: filter.icon)
                    .font(.system(size: 14, weight: .medium))
                
                Text(filter.rawValue)
                    .font(.system(size: 14, weight: .medium))
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 6)
            .background(
                RoundedRectangle(cornerRadius: 16)
                    .fill(selectedFilter == filter ? Color.hex("7B2CBF") : Color.hex("2D2D2D"))
            )
            .foregroundColor(selectedFilter == filter ? .white : .hex("CCCCCC"))
        }
        .buttonStyle(PlainButtonStyle())
    }
    
    // MARK: - 历史记录列表
    private var historyListContent: some View {
        List {
            ForEach(filteredReadings) { reading in
                historyRowView(reading)
                    .listRowBackground(Color.clear)
                    .listRowSeparator(.hidden)
                    .swipeActions(edge: .trailing, allowsFullSwipe: false) {
                        // 删除按钮
                        Button {
                            recordToDelete = reading
                            showingDeleteAlert = true
                        } label: {
                            Label("删除", systemImage: "trash")
                        }
                        .tint(.red)
                    }
                    .swipeActions(edge: .leading, allowsFullSwipe: false) {
                        // 重新解读按钮
                        NavigationLink {
                            CategorySelectionView()
                        } label: {
                            Label("重新解读", systemImage: "arrow.clockwise")
                        }
                        .tint(.hex("FFD700"))
                    }
            }
        }
        .listStyle(PlainListStyle())
        .scrollContentBackground(.hidden)
    }
    
    // MARK: - 历史记录行视图
    private func historyRowView(_ reading: ReadingHistory) -> some View {
        NavigationLink {
            HistoryDetailView(history: reading)
        } label: {
            VStack(alignment: .leading, spacing: 0) {
                HStack {
                    // 牌阵信息
                    VStack(alignment: .leading, spacing: 4) {
                        HStack {
                            Text(reading.spreadName)
                                .font(.system(size: 16, weight: .semibold))
                                .foregroundColor(.white)
                            
                            if reading.isFavorite {
                                Image(systemName: "heart.fill")
                                    .font(.system(size: 12))
                                    .foregroundColor(.hex("FFD700"))
                            }
                        }
                        
                        Text(reading.question)
                            .font(.system(size: 14))
                            .foregroundColor(.hex("CCCCCC"))
                            .lineLimit(2)
                            .multilineTextAlignment(.leading)
                    }
                    
                    Spacer()
                    
                    // 时间信息
                    VStack(alignment: .trailing, spacing: 4) {
                        Text(reading.date, style: .date)
                            .font(.system(size: 12, weight: .medium))
                            .foregroundColor(.hex("B0B0B0"))
                        
                        Text(reading.date, style: .time)
                            .font(.system(size: 12))
                            .foregroundColor(.hex("B0B0B0"))
                    }
                }
                .padding(.bottom, 8)
                
                // 卡牌预览
                HStack(spacing: 8) {
                    ForEach(Array(reading.drawnCards.enumerated()), id: \.offset) { index, cardName in
                        if index < 3 { // 只显示前3张卡牌
                            cardPreviewView(cardName, index: index)
                        }
                    }
                    
                    if reading.drawnCards.count > 3 {
                        Text("+\(reading.drawnCards.count - 3)")
                            .font(.system(size: 12, weight: .medium))
                            .foregroundColor(.hex("B0B0B0"))
                            .padding(.horizontal, 8)
                            .padding(.vertical, 4)
                            .background(
                                RoundedRectangle(cornerRadius: 6)
                                    .fill(Color.hex("3D3D3D"))
                            )
                    }
                    
                    Spacer()
                }
            }
            .padding(16)
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(Color.hex("2D2D2D"))
                    .shadow(color: .black.opacity(0.3), radius: 4, x: 0, y: 2)
            )
            .padding(.horizontal, 16)
            .padding(.vertical, 4)
        }
        .buttonStyle(PlainButtonStyle())
    }
    
    // MARK: - 卡牌预览视图
    private func cardPreviewView(_ cardName: String, index: Int) -> some View {
        VStack(spacing: 2) {
            RoundedRectangle(cornerRadius: 4)
                .fill(
                    LinearGradient(
                        colors: [Color.hex("7B2CBF"), Color.hex("9D4EDD")],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .frame(width: 24, height: 36)
                .overlay(
                    Text("\(index + 1)")
                        .font(.system(size: 10, weight: .bold))
                        .foregroundColor(.white)
                )
            
            Text(cardName)
                .font(.system(size: 8))
                .foregroundColor(.hex("CCCCCC"))
                .lineLimit(1)
                .frame(width: 24)
        }
    }
    
    // MARK: - 空状态视图
    private var emptyStateView: some View {
        VStack(spacing: 16) {
            Image(systemName: "clock.arrow.circlepath")
                .font(.system(size: 60))
                .foregroundColor(.hex("E0E0E0"))
            
            Text("暂无历史记录")
                .font(.system(size: 18, weight: .medium))
                .foregroundColor(.hex("B0B0B0"))
            
            Text("开始您的第一次占卜吧")
                .font(.system(size: 14))
                .foregroundColor(.hex("E0E0E0"))
            
            NavigationLink {
                CategorySelectionView()
            } label: {
                Text("开始占卜")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(.white)
                    .padding(.horizontal, 24)
                    .padding(.vertical, 12)
                    .background(
                        LinearGradient(
                            colors: [Color.hex("FFD700"), Color.hex("7B2CBF")],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                    .cornerRadius(20)
            }
            .buttonStyle(PlainButtonStyle())
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .padding(32)
    }
    
    // MARK: - 数据操作方法
    
    /// 删除历史记录
    private func deleteReading(_ reading: ReadingHistory) {
        withAnimation {
            modelContext.delete(reading)
            try? modelContext.save()
        }
    }
    
    /// 刷新数据
    private func refreshData() async {
        isRefreshing = true
        // 模拟网络延迟
        try? await Task.sleep(nanoseconds: 1_000_000_000)
        isRefreshing = false
    }
}

// MARK: - 预览
struct HistoryListView_Previews: PreviewProvider {
    static var previews: some View {
        NavigationStack {
            HistoryListView()
        }
        .modelContainer(for: ReadingHistory.self, inMemory: true)
    }
} 