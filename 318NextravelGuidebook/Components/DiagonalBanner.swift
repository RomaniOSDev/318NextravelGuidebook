import SwiftUI

struct DiagonalBanner: View {
    let imageName: String
    let title: String
    let subtitle: String

    var body: some View {
        ZStack(alignment: .bottomLeading) {
            Image(imageName)
                .resizable()
                .scaledToFill()
                .frame(height: 132)
                .clipped()
                .overlay {
                    LinearGradient(
                        colors: [
                            Color.appPrimary.opacity(0.55),
                            Color("AppBackground").opacity(0.15),
                            Color("AppBackground").opacity(0.92)
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                }
                .overlay(alignment: .topTrailing) {
                    GeometryReader { geo in
                        Path { path in
                            path.move(to: CGPoint(x: geo.size.width * 0.55, y: 0))
                            path.addLine(to: CGPoint(x: geo.size.width, y: 0))
                            path.addLine(to: CGPoint(x: geo.size.width, y: geo.size.height * 0.72))
                            path.closeSubpath()
                        }
                        .fill(Color.appAccent.opacity(0.22))
                    }
                }

            VStack(alignment: .leading, spacing: 5) {
                Text(title.uppercased())
                    .font(.system(size: 22, weight: .bold, design: .serif))
                    .tracking(1.5)
                    .foregroundStyle(Color("AppTextPrimary"))
                Text(subtitle)
                    .font(.system(size: 13, weight: .medium, design: .default))
                    .foregroundStyle(Color("AppTextSecondary"))
            }
            .padding(16)

            stampOverlay
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topTrailing)
                .padding(.trailing, 18)
                .padding(.top, 14)
        }
        .frame(maxWidth: .infinity)
        .frame(height: 132)
        .clipShape(RoundedRectangle(cornerRadius: 6, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 6, style: .continuous)
                .strokeBorder(
                    style: StrokeStyle(lineWidth: 1.6, dash: [6, 4])
                )
                .foregroundStyle(Color.appAccent.opacity(0.7))
        }
        .overlay {
            RoundedRectangle(cornerRadius: 2, style: .continuous)
                .strokeBorder(Color.appAccent.opacity(0.35), lineWidth: 1)
                .padding(5)
        }
        .shadow(color: Color.black.opacity(0.35), radius: 0, x: 2, y: 3)
        .padding(.horizontal, 16)
    }

    private var stampOverlay: some View {
        ZStack {
            Circle()
                .strokeBorder(Color.appAccent.opacity(0.85), lineWidth: 2.2)
                .frame(width: 58, height: 58)
            Circle()
                .strokeBorder(
                    Color.appAccent.opacity(0.55),
                    style: StrokeStyle(lineWidth: 1.2, dash: [3, 2])
                )
                .frame(width: 46, height: 46)
            Text("ENTRY")
                .font(.system(size: 9, weight: .bold, design: .serif))
                .tracking(1.5)
                .foregroundStyle(Color.appAccent)
        }
        .rotationEffect(.degrees(-18))
        .shadow(color: Color.black.opacity(0.35), radius: 0, x: 2, y: 3)
        .opacity(0.9)
    }
}
