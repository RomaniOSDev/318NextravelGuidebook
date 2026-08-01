import SwiftUI

struct TornTicketButtonShape: Shape {
    func path(in rect: CGRect) -> Path {
        let notch: CGFloat = 9
        var path = Path()
        path.move(to: CGPoint(x: rect.minX + 10, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.maxX - 10, y: rect.minY))
        path.addQuadCurve(
            to: CGPoint(x: rect.maxX, y: rect.minY + 10),
            control: CGPoint(x: rect.maxX, y: rect.minY)
        )
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.midY - notch))
        path.addArc(
            center: CGPoint(x: rect.maxX, y: rect.midY),
            radius: notch,
            startAngle: .degrees(-90),
            endAngle: .degrees(90),
            clockwise: true
        )
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY - 10))
        path.addQuadCurve(
            to: CGPoint(x: rect.maxX - 10, y: rect.maxY),
            control: CGPoint(x: rect.maxX, y: rect.maxY)
        )
        path.addLine(to: CGPoint(x: rect.minX + 10, y: rect.maxY))
        path.addQuadCurve(
            to: CGPoint(x: rect.minX, y: rect.maxY - 10),
            control: CGPoint(x: rect.minX, y: rect.maxY)
        )
        path.addLine(to: CGPoint(x: rect.minX, y: rect.midY + notch))
        path.addArc(
            center: CGPoint(x: rect.minX, y: rect.midY),
            radius: notch,
            startAngle: .degrees(90),
            endAngle: .degrees(-90),
            clockwise: true
        )
        path.addLine(to: CGPoint(x: rect.minX, y: rect.minY + 10))
        path.addQuadCurve(
            to: CGPoint(x: rect.minX + 10, y: rect.minY),
            control: CGPoint(x: rect.minX, y: rect.minY)
        )
        path.closeSubpath()
        return path
    }
}

struct OnboardingView: View {
    @ObservedObject var store: AppDataStore
    @State private var page = 0

    private let pages: [(title: String, detail: String, symbol: String, code: String)] = [
        (
            "Plan Your Trip",
            "Keep track of your travel destinations with ease.",
            "map.fill",
            "PLT"
        ),
        (
            "Pack Efficiently",
            "Create detailed checklists to ensure no essential is left behind.",
            "suitcase.fill",
            "PKG"
        ),
        (
            "Get Started Now",
            "Add your first destination to begin your journey planning.",
            "airplane.departure",
            "GO!"
        )
    ]

    var body: some View {
        VStack(spacing: 0) {
            TabView(selection: $page) {
                ForEach(pages.indices, id: \.self) { index in
                    onboardingPage(pages[index], index: index)
                        .tag(index)
                }
            }
            .tabViewStyle(.page(indexDisplayMode: .always))
            .animation(.easeInOut, value: page)

            Button {
                if page < pages.count - 1 {
                    withAnimation { page += 1 }
                    HapticFeedback.light()
                } else {
                    store.completeOnboarding()
                }
            } label: {
                Text(page < pages.count - 1 ? "CONTINUE" : "BEGIN")
                    .font(.system(size: 16, weight: .bold, design: .serif))
                    .tracking(2.2)
                    .foregroundStyle(Color("AppTextPrimary"))
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 18)
                    .background(
                        TornTicketButtonShape()
                            .fill(Color.appPrimary)
                            .shadow(color: Color.black.opacity(0.35), radius: 0, x: 2, y: 3)
                    )
                    .overlay {
                        TornTicketButtonShape()
                            .stroke(Color.appAccent.opacity(0.7), lineWidth: 1.4)
                    }
            }
            .buttonStyle(.plain)
            .padding(.horizontal, 28)
            .padding(.bottom, 36)
        }
        .screenBackground()
    }

    private func onboardingPage(
        _ item: (title: String, detail: String, symbol: String, code: String),
        index: Int
    ) -> some View {
        VStack(spacing: 24) {
            Spacer()

            HStack(spacing: 0) {
                ZStack {
                    Color.appPrimary
                    Text(item.code)
                        .font(.system(size: 12, weight: .bold, design: .monospaced))
                        .tracking(1.5)
                        .foregroundStyle(Color("AppTextPrimary"))
                        .rotationEffect(.degrees(-90))
                        .fixedSize()
                }
                .frame(width: 34)

                VStack(alignment: .leading, spacing: 14) {
                    Text("GATE \(index + 1)")
                        .font(.system(size: 10, weight: .bold, design: .monospaced))
                        .tracking(1.8)
                        .foregroundStyle(Color.appAccent)

                    Image("bannerPassport")
                        .resizable()
                        .scaledToFill()
                        .frame(height: 110)
                        .clipped()
                        .overlay {
                            Color("AppBackground").opacity(0.25)
                        }
                        .overlay {
                            Image(systemName: item.symbol)
                                .font(.system(size: 36, weight: .semibold))
                                .foregroundStyle(Color("AppTextPrimary"))
                                .shadow(color: Color.black.opacity(0.35), radius: 0, x: 2, y: 3)
                        }

                    Text(item.title.uppercased())
                        .font(.system(size: 22, weight: .bold, design: .serif))
                        .tracking(1.2)
                        .foregroundStyle(Color("AppTextPrimary"))

                    Text(item.detail)
                        .font(.system(size: 14, weight: .medium, design: .default))
                        .foregroundStyle(Color("AppTextSecondary"))
                        .fixedSize(horizontal: false, vertical: true)

                    Canvas { context, size in
                        var x: CGFloat = 0
                        var i = 0
                        while x < size.width {
                            let w: CGFloat = (i % 4 == 0) ? 2.2 : 1.1
                            let gap: CGFloat = (i % 3 == 0) ? 2.0 : 1.3
                            context.fill(
                                Path(CGRect(x: x, y: 0, width: w, height: size.height)),
                                with: .color(Color("AppTextPrimary").opacity(0.7))
                            )
                            x += w + gap
                            i += 1
                        }
                    }
                    .frame(height: 18)
                }
                .padding(16)
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            .background(Color("AppSurface"))
            .clipShape(TornTicketButtonShape())
            .overlay {
                TornTicketButtonShape()
                    .stroke(
                        Color.appAccent.opacity(0.55),
                        style: StrokeStyle(lineWidth: 1.4, dash: [5, 3])
                    )
            }
            .shadow(color: Color.black.opacity(0.35), radius: 0, x: 2, y: 3)
            .padding(.horizontal, 28)
            .rotationEffect(.degrees(index == 1 ? 1.5 : (index == 2 ? -1.2 : 0)))

            Spacer()
            Spacer()
        }
    }
}
