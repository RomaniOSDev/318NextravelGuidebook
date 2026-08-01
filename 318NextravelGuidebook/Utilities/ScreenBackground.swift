import SwiftUI

struct ScreenBackground: ViewModifier {
    func body(content: Content) -> some View {
        content
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background {
                Color("AppBackground")
                    .overlay {
                        Image("bgTravel")
                            .resizable()
                            .scaledToFill()
                    }
                    .overlay {
                        Canvas { context, size in
                            let verticalStep: CGFloat = 36
                            let horizontalStep: CGFloat = 48
                            var x: CGFloat = 0
                            while x <= size.width {
                                var path = Path()
                                path.move(to: CGPoint(x: x, y: 0))
                                path.addLine(to: CGPoint(x: x, y: size.height))
                                context.stroke(
                                    path,
                                    with: .color(Color.appAccent.opacity(0.08)),
                                    lineWidth: 0.6
                                )
                                x += verticalStep
                            }
                            var y: CGFloat = 0
                            while y <= size.height {
                                var path = Path()
                                path.move(to: CGPoint(x: 0, y: y))
                                path.addLine(to: CGPoint(x: size.width, y: y))
                                context.stroke(
                                    path,
                                    with: .color(Color("AppTextPrimary").opacity(0.05)),
                                    lineWidth: 0.5
                                )
                                y += horizontalStep
                            }
                            let equatorY = size.height * 0.42
                            var equator = Path()
                            equator.move(to: CGPoint(x: 0, y: equatorY))
                            equator.addLine(to: CGPoint(x: size.width, y: equatorY))
                            context.stroke(
                                equator,
                                with: .color(Color.appAccent.opacity(0.12)),
                                style: StrokeStyle(lineWidth: 1, dash: [8, 6])
                            )
                        }
                        .allowsHitTesting(false)
                    }
                    .clipped()
                    .ignoresSafeArea()
            }
    }
}

extension View {
    func screenBackground() -> some View {
        modifier(ScreenBackground())
    }
}
