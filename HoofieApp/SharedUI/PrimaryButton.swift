import SwiftUI

struct PrimaryButton: View {
    let title: String
    let icon: String?
    let action: () -> Void

    init(_ title: String, icon: String? = nil, action: @escaping () -> Void) {
        self.title = title
        self.icon = icon
        self.action = action
    }

    var body: some View {
        Button(action: action) {
            HStack(spacing: 12) {
                if let icon {
                    Image(systemName: icon)
                        .font(.headline)
                }
                Text(title)
                    .font(.headline)
                    .fontWeight(.bold)
            }
            .padding(.vertical, 16)
            .frame(maxWidth: .infinity)
            .background(Theme.Colors.gradientHighlight)
            .foregroundStyle(Color.white)
            .clipShape(RoundedRectangle(cornerRadius: Theme.Metrics.cornerRadius, style: .continuous))
            .shadow(color: Color.black.opacity(0.2), radius: 12, x: 0, y: 8)
        }
        .buttonStyle(.plain)
        .contentShape(Rectangle())
        .frame(minHeight: Theme.Metrics.minTapSize)
    }
}

struct PrimaryButton_Previews: PreviewProvider {
    static var previews: some View {
        PrimaryButton("Schedule", icon: "calendar.badge.plus") {}
            .padding()
            .background(Color.black)
            .previewLayout(.sizeThatFits)
    }
}
