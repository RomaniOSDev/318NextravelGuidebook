import SwiftUI

struct EmptyStateView: View {
    let title: String
    let systemImage: String
    var artImage: String = "artGlobe"

    var body: some View {
        VStack(spacing: 18) {
            ZStack {
                RoundedRectangle(cornerRadius: 4, style: .continuous)
                    .strokeBorder(
                        Color.appAccent.opacity(0.65),
                        style: StrokeStyle(lineWidth: 1.6, dash: [6, 4])
                    )
                    .frame(width: 148, height: 148)
                    .shadow(color: Color.black.opacity(0.35), radius: 0, x: 2, y: 3)

                RoundedRectangle(cornerRadius: 2, style: .continuous)
                    .strokeBorder(Color.appAccent.opacity(0.3), lineWidth: 1)
                    .frame(width: 132, height: 132)

                Image(artImage)
                    .resizable()
                    .scaledToFit()
                    .frame(width: 96, height: 96)
                    .opacity(0.85)
                    .overlay {
                        Image(systemName: systemImage)
                            .font(.system(size: 32, weight: .semibold))
                            .foregroundStyle(Color.appAccent)
                            .shadow(color: Color.black.opacity(0.35), radius: 0, x: 2, y: 3)
                    }
            }

            Text(title.uppercased())
                .font(.system(size: 14, weight: .bold, design: .serif))
                .tracking(1.2)
                .foregroundStyle(Color("AppTextSecondary"))
                .multilineTextAlignment(.center)
                .padding(.horizontal, 28)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 44)
    }
}

struct PassportSectionHeader: View {
    let title: String

    var body: some View {
        HStack(spacing: 10) {
            Text(title.uppercased())
                .font(.system(size: 11, weight: .bold, design: .serif))
                .tracking(2.0)
                .foregroundStyle(Color.appAccent)
            Rectangle()
                .fill(Color.appAccent.opacity(0.45))
                .frame(height: 1)
        }
        .padding(.horizontal, 20)
        .padding(.top, 8)
        .padding(.bottom, 4)
    }
}

struct EmbossedCard<Content: View>: View {
    @ViewBuilder var content: Content

    var body: some View {
        content
            .padding(14)
            .background(
                RoundedRectangle(cornerRadius: 4, style: .continuous)
                    .fill(Color("AppSurface"))
                    .shadow(color: Color.black.opacity(0.35), radius: 0, x: 2, y: 3)
            )
            .overlay {
                RoundedRectangle(cornerRadius: 4, style: .continuous)
                    .strokeBorder(
                        Color.appAccent.opacity(0.45),
                        style: StrokeStyle(lineWidth: 1.2, dash: [5, 3])
                    )
            }
    }
}
