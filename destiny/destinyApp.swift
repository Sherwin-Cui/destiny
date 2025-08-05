//
//  destinyApp.swift
//  destiny
//
//  Created by ByteDance on 2025/7/1.
//

import SwiftUI
import FirebaseCore

// Firebase配置的AppDelegate
class AppDelegate: NSObject, UIApplicationDelegate {
    func application(_ application: UIApplication,
                    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey : Any]? = nil) -> Bool {
        FirebaseApp.configure()
        return true
    }
}

@main
struct destinyApp: App {
    // register app delegate for Firebase setup
    @UIApplicationDelegateAdaptor(AppDelegate.self) var delegate
    
    // 控制启动页显示状态
    @State private var isShowingLaunchScreen = true
    
    var body: some Scene {
        WindowGroup {
            ZStack {
            ContentView()
                    .opacity(isShowingLaunchScreen ? 0 : 1)
                
                if isShowingLaunchScreen {
                    LaunchScreen()
                        .transition(.opacity)
                }
            }
            .preferredColorScheme(.dark) // 全局强制深色模式
            .tint(Color.hex("7B2CBF")) // 全局设置为主题色紫色，影响返回按钮等
            .onAppear {
                // 3秒后隐藏启动页
                DispatchQueue.main.asyncAfter(deadline: .now() + 3) {
                    withAnimation(.easeOut(duration: 0.5)) {
                        isShowingLaunchScreen = false
                    }
                }
            }
        }
    }
}
