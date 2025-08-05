import Foundation
import SwiftData

/// 历史记录数据模型
@Model
final class ReadingHistory {
    /// 唯一标识符
    @Attribute(.unique) var id: String
    /// 记录创建时间
    var date: Date
    /// 牌阵名称
    var spreadName: String
    /// 占卜问题
    var question: String
    /// 卡牌预览（卡牌名称数组）
    var cardPreviews: [String]
    /// 是否收藏
    var isFavorite: Bool
    /// AI解读内容（新增）
    var aiInterpretation: String?
    /// 占卜类型（新增，用于历史筛选）
    var divinationType: String?
    
    /// 便利属性：兼容drawnCards
    var drawnCards: [String] {
        return cardPreviews
    }
    
    /// 初始化方法
    init(
        id: String = UUID().uuidString,
        date: Date = Date(),
        spreadName: String,
        question: String,
        cardPreviews: [String],
        isFavorite: Bool = false,
        aiInterpretation: String? = nil,
        divinationType: String? = nil
    ) {
        self.id = id
        self.date = date
        self.spreadName = spreadName
        self.question = question
        self.cardPreviews = cardPreviews
        self.isFavorite = isFavorite
        self.aiInterpretation = aiInterpretation
        self.divinationType = divinationType
    }
} 