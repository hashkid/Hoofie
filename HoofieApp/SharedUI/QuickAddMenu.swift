import SwiftUI

struct QuickAddMenu: View {
    @Binding var selectedTab: RootView.Tab
    @State private var isExpanded = false

    var body: some View {
        Menu {
            Button {
                selectedTab = .appointments
            } label: {
                Label("New Appointment", systemImage: "calendar.badge.plus")
            }

            Button {
                selectedTab = .clients
            } label: {
                Label("New Client", systemImage: "person.crop.circle.badge.plus")
            }

            Button {
                selectedTab = .horses
            } label: {
                Label("New Horse", systemImage: "hare")
            }
        } label: {
            ZStack {
                Circle()
                    .fill(Theme.Colors.gradientHighlight)
                    .frame(width: 64, height: 64)
                    .shadow(color: Color.black.opacity(0.2), radius: 12, x: 0, y: 8)
                Image(systemName: "plus")
                    .font(.system(size: 28, weight: .bold))
                    .foregroundStyle(Color.white)
            }
            .contentShape(Circle())
        }
        .menuStyle(.button)
        .accessibilityLabel("Quick add menu")
        .hoverEffect(.lift)
    }
}

struct QuickAddMenu_Previews: PreviewProvider {
    static var previews: some View {
        QuickAddMenu(selectedTab: .constant(.dashboard))
            .padding()
            .background(Color.black)
            .previewLayout(.sizeThatFits)
    }
}
