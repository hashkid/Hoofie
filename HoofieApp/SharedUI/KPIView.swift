import SwiftUI

struct KPIView: View {
    let title: String
    let value: String
    let delta: String?

    init(title: String, value: String, delta: String? = nil) {
        self.title = title
        self.value = value
        self.delta = delta
    }

    var body: some View {
        CardView {
            VStack(alignment: .leading, spacing: 12) {
                Text(title)
                    .font(Theme.Typography.caption())
                    .foregroundStyle(Color.secondary)
                Text(value)
                    .font(Theme.Typography.title2())
                    .foregroundStyle(Color.primary)
                if let delta {
                    Label(delta, systemImage: delta.contains("-") ? "arrow.down" : "arrow.up")
                        .font(.caption)
                        .foregroundStyle(delta.contains("-") ? Theme.Colors.danger : Theme.Colors.success)
                }
            }
        }
    }
}

struct KPIView_Previews: PreviewProvider {
    static var previews: some View {
        KPIView(title: "On-time rate", value: "92%", delta: "+4% vs last week")
            .padding()
            .background(Color.black)
            .previewLayout(.sizeThatFits)
    }
}
