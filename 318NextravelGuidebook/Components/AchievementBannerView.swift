import SwiftUI

struct AchievementBannerView: View {
    let achievement: AchievementID
    let onDismiss: () -> Void

    @State private var visible = false

    var body: some View {
        VStack {
            HStack(spacing: 14) {
                ZStack {
                    Circle()
                        .strokeBorder(Color.appAccent, lineWidth: 2)
                        .frame(width: 48, height: 48)
                    Circle()
                        .strokeBorder(
                            Color.appPrimary.opacity(0.7),
                            style: StrokeStyle(lineWidth: 1.2, dash: [3, 2])
                        )
                        .frame(width: 38, height: 38)
                    Image(systemName: achievement.symbolName)
                        .font(.system(size: 18, weight: .bold))
                        .foregroundStyle(Color.appPrimary)
                }
                .rotationEffect(.degrees(-8))
                .shadow(color: Color.black.opacity(0.35), radius: 0, x: 2, y: 3)

                VStack(alignment: .leading, spacing: 4) {
                    Text("PASSPORT STAMP")
                        .font(.system(size: 10, weight: .bold, design: .serif))
                        .tracking(1.6)
                        .foregroundStyle(Color.appAccent)
                    Text(achievement.title.uppercased())
                        .font(.system(size: 15, weight: .bold, design: .serif))
                        .tracking(0.8)
                        .foregroundStyle(Color("AppTextPrimary"))
                    Text(achievement.detail)
                        .font(.system(size: 12, weight: .regular, design: .default))
                        .foregroundStyle(Color("AppTextSecondary"))
                }

                Spacer(minLength: 0)
            }
            .padding(16)
            .background(
                RoundedRectangle(cornerRadius: 4, style: .continuous)
                    .fill(Color("AppSurface"))
                    .shadow(color: Color.black.opacity(0.35), radius: 0, x: 2, y: 3)
            )
            .overlay {
                RoundedRectangle(cornerRadius: 4, style: .continuous)
                    .strokeBorder(
                        style: StrokeStyle(lineWidth: 1.6, dash: [6, 4])
                    )
                    .foregroundStyle(Color.appAccent.opacity(0.7))
            }
            .overlay {
                RoundedRectangle(cornerRadius: 2, style: .continuous)
                    .strokeBorder(Color.appAccent.opacity(0.3), lineWidth: 1)
                    .padding(4)
            }
            .padding(.horizontal, 16)
            .offset(y: visible ? 0 : -120)
            .opacity(visible ? 1 : 0)

            Spacer()
        }
        .padding(.top, 8)
        .onAppear {
            HapticFeedback.success()
            withAnimation(.spring(response: 0.45, dampingFraction: 0.78)) {
                visible = true
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 2.6) {
                withAnimation(.easeInOut(duration: 0.25)) {
                    visible = false
                }
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                    onDismiss()
                }
            }
        }
    }
}
