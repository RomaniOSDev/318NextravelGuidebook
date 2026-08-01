import SwiftUI

struct SideRailTabBar: View {
    @Binding var selection: MainTab

    var body: some View {
        VStack(spacing: 0) {
            Canvas { context, size in
                let radius: CGFloat = 4.5
                let spacing: CGFloat = 14
                var x: CGFloat = 10
                let y = size.height / 2
                while x < size.width - 10 {
                    let circle = Path(ellipseIn: CGRect(x: x - radius, y: y - radius, width: radius * 2, height: radius * 2))
                    context.fill(circle, with: .color(Color("AppBackground").opacity(0.95)))
                    context.stroke(circle, with: .color(Color.appAccent.opacity(0.35)), lineWidth: 0.8)
                    x += spacing
                }
                var dashPath = Path()
                dashPath.move(to: CGPoint(x: 8, y: y))
                dashPath.addLine(to: CGPoint(x: size.width - 8, y: y))
                context.stroke(
                    dashPath,
                    with: .color(Color.appAccent.opacity(0.25)),
                    style: StrokeStyle(lineWidth: 1, dash: [2, 6])
                )
            }
            .frame(height: 14)

            HStack(spacing: 0) {
                ForEach(MainTab.allCases) { tab in
                    Button {
                        HapticFeedback.light()
                        withAnimation(.spring(response: 0.34, dampingFraction: 0.78)) {
                            selection = tab
                        }
                    } label: {
                        VStack(spacing: 6) {
                            ZStack {
                                if selection == tab {
                                    RoundedRectangle(cornerRadius: 3, style: .continuous)
                                        .fill(Color.appPrimary.opacity(0.22))
                                        .overlay {
                                            RoundedRectangle(cornerRadius: 3, style: .continuous)
                                                .strokeBorder(Color.appAccent, lineWidth: 2)
                                        }
                                        .frame(width: 42, height: 34)
                                        .shadow(color: Color.black.opacity(0.35), radius: 0, x: 2, y: 3)
                                }
                                Image(systemName: tab.symbol)
                                    .font(.system(size: 15, weight: selection == tab ? .bold : .semibold))
                                    .foregroundStyle(
                                        selection == tab ? Color.appAccent : Color("AppTextSecondary")
                                    )
                            }
                            .frame(height: 34)

                            Text(tab.title.uppercased())
                                .font(.system(size: 9, weight: .bold, design: .serif))
                                .tracking(1.4)
                                .foregroundStyle(
                                    selection == tab ? Color("AppTextPrimary") : Color("AppTextSecondary")
                                )
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 8)
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.horizontal, 8)
            .padding(.bottom, 6)
        }
        .padding(.top, 2)
        .background {
            Rectangle()
                .fill(Color("AppSurface"))
                .overlay(alignment: .top) {
                    Rectangle()
                        .fill(Color.appAccent.opacity(0.45))
                        .frame(height: 2)
                }
                .shadow(color: Color.black.opacity(0.35), radius: 0, x: 0, y: -3)
                .ignoresSafeArea(edges: .bottom)
        }
    }
}
