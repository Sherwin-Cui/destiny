import Foundation

/// 牌阵模型
struct Spread: Identifiable, Hashable {
    let id = UUID()
    let name: String
    let cardCount: Int
    let description: String
    let structure: String
    let useCase: String
    
    // 实现 Hashable 协议
    func hash(into hasher: inout Hasher) {
        hasher.combine(id)
    }
    
    static func == (lhs: Spread, rhs: Spread) -> Bool {
        lhs.id == rhs.id
    }
} 