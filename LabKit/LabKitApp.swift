import SwiftUI

@main
struct LabKitApp: App {
    @StateObject private var i18n = I18n.shared

    var body: some Scene {
        WindowGroup {
            RootView()
                .environmentObject(i18n)
                .preferredColorScheme(.dark)
        }
    }
}

struct RootView: View {
    @AppStorage("labkit.intro") private var introDone = false
    @State private var showSplash = true

    var body: some View {
        ZStack {
            Theme.bg.ignoresSafeArea()

            if showSplash {
                SplashView()
                    .transition(.opacity)
            } else if !introDone {
                IntroView(onFinish: {
                    withAnimation(.easeInOut(duration: 0.3)) { introDone = true }
                })
                .transition(.opacity)
            } else {
                HomeView()
                    .transition(.opacity)
            }
        }
        .onAppear {
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.7) {
                withAnimation(.easeInOut(duration: 0.45)) { showSplash = false }
            }
        }
    }
}
