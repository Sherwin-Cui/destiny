import Foundation
import Combine

/// AI解读服务
/// 集成DeepSeek API，提供塔罗牌占卜的智能解读功能
class AIService: ObservableObject {
    
    // MARK: - 配置常量
    
    /// DeepSeek API配置
    private struct APIConfig {
        static let baseURL = "https://api.deepseek.com/v1/chat/completions"
        static let apiKey = "sk-4ecf5a2cf86e448bae2ccdf6a97bbc62"
        static let model = "deepseek-chat"
        static let maxTokens = 1500
        static let temperature: Double = 0.8
    }
    
    // MARK: - 状态管理
    
    /// 当前解读内容（支持流式更新）
    @Published var interpretationContent: String = ""
    
    /// 加载状态
    @Published var isLoading: Bool = false
    
    /// 错误状态
    @Published var errorMessage: String? = nil
    
    // MARK: - 私有属性
    
    private var cancellables = Set<AnyCancellable>()
    private let session = URLSession.shared
    
    // MARK: - 公共方法
    
    /// 获取AI塔罗牌解读
    /// - Parameters:
    ///   - divinationType: 占卜类型（感情/事业/健康/决策/运势）
    ///   - spreadName: 牌阵名称
    ///   - question: 用户问题
    ///   - drawnCards: 抽到的卡牌列表
    func getTarotInterpretation(
        divinationType: String,
        spreadName: String,
        question: String,
        drawnCards: [String]
    ) {
        print("🤖 [AI Service] 开始获取塔罗牌解读")
        print("📋 [AI Service] 参数 - 类型:\(divinationType), 牌阵:\(spreadName), 问题:\(question)")
        print("🃏 [AI Service] 卡牌:\(drawnCards)")
        
        // 重置状态
        isLoading = true
        errorMessage = nil
        interpretationContent = ""
        
        // 构建Prompt
        let prompt = buildPrompt(
            divinationType: divinationType,
            spreadName: spreadName,
            question: question,
            drawnCards: drawnCards
        )
        
        // 输出完整Prompt到Console（开发调试）
        print("📝 [AI Service] 构建的完整Prompt:")
        print(String(repeating: "=", count: 50))
        print(prompt)
        print(String(repeating: "=", count: 50))
        
        // 发送API请求
        sendAPIRequest(prompt: prompt)
    }
    
    // MARK: - 私有方法
    
    /// 构建AI Prompt
    private func buildPrompt(
        divinationType: String,
        spreadName: String,
        question: String,
        drawnCards: [String]
    ) -> String {
        // 获取牌阵解读方式
        let spreadInterpretation = TarotSpreadInterpretation.getInterpretationMethod(for: spreadName)
        
        // 格式化卡牌列表
        let cardsString = drawnCards.enumerated().map { index, card in
            "第\(index + 1)张牌：\(card)"
        }.joined(separator: "，")
        
        // 构建完整Prompt
        let prompt = """
        # 角色和任务
        你是一个专业的塔罗牌占卜师，现在根据给定的信息进行占卜。
        
        用户要占卜的类型是\(divinationType)，对应的牌阵是\(spreadName)，该牌阵的具体信息是：
        
        \(spreadInterpretation)
        
        用户的问题是：\(question)
        
        抽到的卡牌是：\(cardsString)
        
        请你根据以上信息输出专业的解读结果。解读应该：
        1. 结合牌阵的特色和每张牌的位置含义
        2. 针对用户的具体问题提供指导
        3. 语言温和、充满智慧，给人以启发
        4. 控制在300-500字之间
        5. 不要过于绝对化，要给用户留有思考空间
        
        请直接输出解读内容，不需要额外的格式标记。
        """
        
        return prompt
    }
    
    /// 发送API请求
    private func sendAPIRequest(prompt: String) {
        print("📡 [AI Service] 准备发送API请求到DeepSeek")
        
        guard let url = URL(string: APIConfig.baseURL) else {
            handleError("API URL配置错误")
            return
        }
        
        // 构建请求
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.setValue("Bearer \(APIConfig.apiKey)", forHTTPHeaderField: "Authorization")
        
        // 构建请求体（先使用非流式获取完整响应）
        let requestBody: [String: Any] = [
            "model": APIConfig.model,
            "messages": [
                [
                    "role": "user",
                    "content": prompt
                ]
            ],
            "max_tokens": APIConfig.maxTokens,
            "temperature": APIConfig.temperature,
            "stream": false  // 暂时关闭流式，确保稳定性
        ]
        
        do {
            request.httpBody = try JSONSerialization.data(withJSONObject: requestBody)
            print("✅ [AI Service] 请求体构建成功，使用标准API请求")
        } catch {
            handleError("请求体序列化失败: \(error.localizedDescription)")
            return
        }
        
        // 发送标准API请求
        sendStandardRequest(request: request)
    }
    
    /// 发送标准API请求（然后模拟流式显示）
    private func sendStandardRequest(request: URLRequest) {
        print("🔄 [AI Service] 开始API请求...")
        
        let task = session.dataTask(with: request) { [weak self] data, response, error in
            DispatchQueue.main.async {
                guard let self = self else { return }
                
                if let error = error {
                    self.handleError("网络请求失败: \(error.localizedDescription)")
                    return
                }
                
                guard let httpResponse = response as? HTTPURLResponse else {
                    self.handleError("无效的响应格式")
                    return
                }
                
                print("📡 [AI Service] HTTP状态码: \(httpResponse.statusCode)")
                
                if httpResponse.statusCode != 200 {
                    if let data = data, let errorResponse = String(data: data, encoding: .utf8) {
                        print("❌ [AI Service] 错误响应: \(errorResponse)")
                    }
                    self.handleError("API请求失败，状态码: \(httpResponse.statusCode)")
                    return
                }
                
                guard let data = data else {
                    self.handleError("空响应数据")
                    return
                }
                
                // 解析完整响应并模拟流式显示
                self.parseCompleteResponse(data: data)
            }
        }
        
        task.resume()
    }
    
    /// 解析完整响应并模拟流式显示
    private func parseCompleteResponse(data: Data) {
        do {
            // 解析完整的JSON响应
            let jsonObject = try JSONSerialization.jsonObject(with: data, options: [])
            guard let jsonDict = jsonObject as? [String: Any],
                  let choices = jsonDict["choices"] as? [[String: Any]],
                  let firstChoice = choices.first,
                  let message = firstChoice["message"] as? [String: Any],
                  let content = message["content"] as? String else {
                print("❌ [AI Service] JSON解析失败")
                handleError("AI响应格式错误")
                return
            }
            
            print("✅ [AI Service] 获得完整AI响应 (\(content.count) 字符)")
            print("📄 [AI Service] AI响应内容: \(content.prefix(200))...")
            
            // 模拟打字机效果，逐词显示
            simulateTypingEffect(content: content)
            
        } catch {
            print("❌ [AI Service] JSON解析异常: \(error)")
            handleError("响应解析失败: \(error.localizedDescription)")
        }
    }
    
    /// 模拟打字机效果（逐词显示）
    private func simulateTypingEffect(content: String) {
        // 按句子分割，提供更自然的显示效果
        let sentences = content.components(separatedBy: CharacterSet(charactersIn: "。！？.!?"))
        var currentText = ""
        var delay = 0.0
        
        for sentence in sentences {
            if sentence.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty { continue }
            
            let words = sentence.components(separatedBy: " ")
            
            for word in words {
                DispatchQueue.main.asyncAfter(deadline: .now() + delay) {
                    currentText += (currentText.isEmpty ? "" : " ") + word
                    self.interpretationContent = currentText
                }
                delay += 0.08 // 每个词间隔80毫秒
            }
            
            // 句子结束后稍微停顿
            delay += 0.3
        }
        
        // 最后停止加载状态
        DispatchQueue.main.asyncAfter(deadline: .now() + delay + 0.5) {
            self.isLoading = false
            print("✅ [AI Service] 模拟流式显示完成")
        }
    }
    
    /// 处理错误
    private func handleError(_ message: String) {
        print("❌ [AI Service] 错误: \(message)")
        isLoading = false
        errorMessage = message
        
        // 设置备用解读内容
        interpretationContent = getFallbackInterpretation()
    }
    
    /// 获取备用解读内容（网络失败时使用）
    private func getFallbackInterpretation() -> String {
        return """
        由于网络连接问题，暂时无法获取AI解读。但请不要担心，塔罗牌的智慧依然可以指引您。
        
        请仔细观察您抽到的卡牌，相信您的直觉感受。每张牌都承载着深刻的象征意义，结合您的问题和当前的生活状况，内心的声音会给您最好的答案。
        
        塔罗牌只是一面镜子，真正的智慧来自您内在的觉知。请用心感受，相信自己的判断力。
        """
    }
}

// MARK: - 流式响应代理

class StreamDelegate: NSObject, URLSessionDataDelegate {
    private let onDataReceived: (Data) -> Void
    private let onComplete: (Error?) -> Void
    private var buffer = Data()
    
    init(onDataReceived: @escaping (Data) -> Void, onComplete: @escaping (Error?) -> Void) {
        self.onDataReceived = onDataReceived
        self.onComplete = onComplete
    }
    
    func urlSession(_ session: URLSession, dataTask: URLSessionDataTask, didReceive data: Data) {
        buffer.append(data)
        onDataReceived(data)
    }
    
    func urlSession(_ session: URLSession, dataTask: URLSessionDataTask, didCompleteWithError error: Error?) {
        onComplete(error)
    }
    
    func urlSession(_ session: URLSession, dataTask: URLSessionDataTask, didReceive response: URLResponse, completionHandler: @escaping (URLSession.ResponseDisposition) -> Void) {
        if let httpResponse = response as? HTTPURLResponse {
            print("📡 [AI Service] HTTP状态码: \(httpResponse.statusCode)")
            if httpResponse.statusCode == 200 {
                completionHandler(.allow)
            } else {
                completionHandler(.cancel)
            }
        } else {
            completionHandler(.allow)
        }
    }
}

// MARK: - 流式响应优化

extension AIService {
    /// 创建更好的类型化处理方式
    private func handleStreamData(_ data: Data) {
        // 流式数据处理的辅助方法
        guard !data.isEmpty else { return }
        processStreamResponse(data: data)
    }
    
    /// 处理流式响应数据
    private func processStreamResponse(data: Data) {
        guard let dataString = String(data: data, encoding: .utf8) else {
            print("❌ [AI Service] 无法解码流式数据")
            return
        }
        
        // 处理 Server-Sent Events 格式的数据
        let lines = dataString.components(separatedBy: .newlines)
        
        for line in lines {
            if line.hasPrefix("data: ") {
                let jsonString = String(line.dropFirst(6)) // 移除 "data: " 前缀
                
                // 检查是否是结束标志
                if jsonString.trimmingCharacters(in: .whitespacesAndNewlines) == "[DONE]" {
                    DispatchQueue.main.async {
                        self.isLoading = false
                        print("✅ [AI Service] 流式响应完成")
                    }
                    return
                }
                
                // 尝试解析JSON数据
                if let jsonData = jsonString.data(using: .utf8) {
                    parseStreamChunk(jsonData: jsonData)
                }
            }
        }
    }
    
    /// 解析流式响应的JSON块
    private func parseStreamChunk(jsonData: Data) {
        do {
            let jsonObject = try JSONSerialization.jsonObject(with: jsonData, options: [])
            guard let jsonDict = jsonObject as? [String: Any],
                  let choices = jsonDict["choices"] as? [[String: Any]],
                  let firstChoice = choices.first,
                  let delta = firstChoice["delta"] as? [String: Any],
                  let content = delta["content"] as? String else {
                return
            }
            
            // 更新UI内容
            DispatchQueue.main.async {
                self.interpretationContent += content
            }
            
        } catch {
            print("⚠️ [AI Service] 流式响应块解析失败: \(error)")
        }
    }
} 