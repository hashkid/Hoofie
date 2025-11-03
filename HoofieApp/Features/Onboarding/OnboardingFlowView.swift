import SwiftUI

struct OnboardingFlowView: View {
    @Binding var isPresented: Bool
    @State private var pageIndex = 0

    private let pages: [OnboardingPage] = [
        OnboardingPage(title: "Schedule faster", message: "Drag-and-drop calendar with smart suggestions keeps your barn running on time.", icon: "calendar.badge.clock"),
        OnboardingPage(title: "Keep horses on-cycle", message: "Automatic due dates and reminders mean no hoof is ever overdue.", icon: "hare"),
        OnboardingPage(title: "See your numbers", message: "On-device analytics highlight revenue, cycle health, and retention trends.", icon: "chart.bar.xaxis")
    ]

    var body: some View {
        VStack(spacing: 32) {
            Spacer()
            TabView(selection: $pageIndex) {
                ForEach(Array(pages.enumerated()), id: \.offset) { index, page in
                    VStack(spacing: 24) {
                        Image(systemName: page.icon)
                            .font(.system(size: 56))
                            .foregroundStyle(Theme.Colors.gradientHighlight)
                        Text(page.title)
                            .font(Theme.Typography.largeTitle())
                        Text(page.message)
                            .font(Theme.Typography.body())
                            .multilineTextAlignment(.center)
                            .foregroundStyle(.secondary)
                    }
                    .padding(.horizontal, 32)
                    .tag(index)
                }
            }
            .tabViewStyle(.page)
            .indexViewStyle(.page(backgroundDisplayMode: .interactive))
            .frame(height: 300)

            PrimaryButton(pageIndex == pages.count - 1 ? "Get started" : "Continue", icon: "arrow.right") {
                if pageIndex == pages.count - 1 {
                    isPresented = false
                    UserDefaults.standard.set(true, forKey: "hasCompletedOnboarding")
                } else {
                    withAnimation(.spring()) {
                        pageIndex += 1
                    }
                }
            }
            .padding(.horizontal, 24)

            Button("Load sample barn") {
                NotificationCenter.default.post(name: .loadSampleBarn, object: nil)
                isPresented = false
            }
            .buttonStyle(.plain)
            .padding(.bottom, 12)
        }
        .padding(.vertical, 48)
        .background(Theme.Colors.paper)
    }
}

struct OnboardingPage {
    let title: String
    let message: String
    let icon: String
}

extension Notification.Name {
    static let loadSampleBarn = Notification.Name("com.hoofie.load-sample-barn")
}

struct OnboardingFlowView_Previews: PreviewProvider {
    static var previews: some View {
        OnboardingFlowView(isPresented: .constant(true))
    }
}
