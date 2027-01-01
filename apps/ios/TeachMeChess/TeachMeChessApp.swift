import SwiftUI

@main
struct TeachMeChessApp: App {
    init() {
        // Installs that predate onboarding (a saved student profile exists)
        // skip the pitch — they've long since made these choices.
        if !UserDefaults.standard.bool(forKey: OnboardingFlow.completedKey),
           GameViewModel.hasSavedProfile {
            UserDefaults.standard.set(true, forKey: OnboardingFlow.completedKey)
        }
    }

    var body: some Scene {
        WindowGroup {
            RootView()
        }
    }
}

/// Root gate: onboarding first, the game after. `OnboardingFlow.finish`
/// persists the flag, and the game screen (with its coach session) is only
/// CONSTRUCTED after that, so the level and provider chosen in onboarding are
/// already saved when the session starts.
///
/// Plain @State seeded from the saved flag, not @AppStorage on the App: on
/// iOS 27 that write reached UserDefaults but never redrew the scene, which
/// left new users stuck on the level page until they relaunched.
private struct RootView: View {
    @State private var onboardingComplete =
        UserDefaults.standard.bool(forKey: OnboardingFlow.completedKey)

    var body: some View {
        ZStack {
            if onboardingComplete {
                GameScreen()
                    .transition(.opacity)
            } else {
                OnboardingFlow {
                    onboardingComplete = true
                }
                .transition(.asymmetric(
                    insertion: .identity,
                    removal: .move(edge: .top).combined(with: .opacity)))
            }
        }
        .animation(.easeInOut(duration: 0.45), value: onboardingComplete)
    }
}
