import SwiftUI

struct TicketStubShape: Shape {
    func path(in rect: CGRect) -> Path {
        let notch: CGFloat = 11
        var path = Path()
        path.move(to: CGPoint(x: rect.minX + 14, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.maxX - 14, y: rect.minY))
        path.addQuadCurve(
            to: CGPoint(x: rect.maxX, y: rect.minY + 14),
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
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY - 14))
        path.addQuadCurve(
            to: CGPoint(x: rect.maxX - 14, y: rect.maxY),
            control: CGPoint(x: rect.maxX, y: rect.maxY)
        )
        path.addLine(to: CGPoint(x: rect.minX + 14, y: rect.maxY))
        path.addQuadCurve(
            to: CGPoint(x: rect.minX, y: rect.maxY - 14),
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
        path.addLine(to: CGPoint(x: rect.minX, y: rect.minY + 14))
        path.addQuadCurve(
            to: CGPoint(x: rect.minX + 14, y: rect.minY),
            control: CGPoint(x: rect.minX, y: rect.minY)
        )
        path.closeSubpath()
        return path
    }
}

struct TicketStubCard: View {
    let destination: Destination
    var totalSpend: Double = 0
    var onOpenSpendLog: (() -> Void)? = nil
    let onCreatePackingList: () -> Void

    private static let dateFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateFormat = "dd MMM yyyy"
        return formatter
    }()

    private var destinationCode: String {
        let letters = destination.name
            .uppercased()
            .filter { $0.isLetter }
        let code = String(letters.prefix(3))
        return code.isEmpty ? "XXX" : code.padding(toLength: 3, withPad: "X", startingAt: 0)
    }

    var body: some View {
        HStack(spacing: 0) {
            ZStack {
                Color.appPrimary
                Text(destinationCode)
                    .font(.system(size: 13, weight: .bold, design: .monospaced))
                    .tracking(2)
                    .foregroundStyle(Color("AppTextPrimary"))
                    .rotationEffect(.degrees(-90))
                    .fixedSize()
            }
            .frame(width: 36)

            VStack(alignment: .leading, spacing: 0) {
                HStack(alignment: .top) {
                    VStack(alignment: .leading, spacing: 5) {
                        Text("BOARDING PASS")
                            .font(.system(size: 8, weight: .bold, design: .monospaced))
                            .tracking(1.6)
                            .foregroundStyle(Color.appAccent)
                        Text(destination.name)
                            .font(.system(size: 18, weight: .bold, design: .serif))
                            .foregroundStyle(Color("AppTextPrimary"))
                        Text(destination.country.uppercased())
                            .font(.system(size: 11, weight: .bold, design: .serif))
                            .tracking(1.4)
                            .foregroundStyle(Color("AppTextSecondary"))
                    }
                    Spacer(minLength: 8)
                    stampBadge
                }
                .padding(.horizontal, 14)
                .padding(.top, 14)
                .padding(.bottom, 10)

                Canvas { context, size in
                    var path = Path()
                    path.move(to: CGPoint(x: 10, y: size.height / 2))
                    path.addLine(to: CGPoint(x: size.width - 10, y: size.height / 2))
                    context.stroke(
                        path,
                        with: .color(Color.appAccent.opacity(0.55)),
                        style: StrokeStyle(lineWidth: 1.2, dash: [4, 4])
                    )
                }
                .frame(height: 10)

                VStack(alignment: .leading, spacing: 8) {
                    if let planned = destination.plannedDate {
                        HStack(spacing: 8) {
                            Text(Self.dateFormatter.string(from: planned).uppercased())
                                .font(.system(size: 11, weight: .medium, design: .monospaced))
                                .foregroundStyle(Color("AppTextSecondary"))
                            if let countdown = destination.countdownLabel {
                                Text(countdown)
                                    .font(.system(size: 10, weight: .bold, design: .monospaced))
                                    .tracking(0.6)
                                    .foregroundStyle(Color.appPrimary)
                                    .padding(.horizontal, 6)
                                    .padding(.vertical, 3)
                                    .background(
                                        RoundedRectangle(cornerRadius: 2, style: .continuous)
                                            .strokeBorder(Color.appPrimary.opacity(0.7), lineWidth: 1)
                                    )
                            }
                        }
                    }
                    Button {
                        onOpenSpendLog?()
                    } label: {
                        if totalSpend > 0 || destination.spendLimit != nil {
                            HStack(spacing: 6) {
                                Text("SPEND \(AmountFormat.string(totalSpend))")
                                    .font(.system(size: 10, weight: .bold, design: .monospaced))
                                    .foregroundStyle(Color("AppTextSecondary"))
                                if let limit = destination.spendLimit {
                                    Text("/ \(AmountFormat.string(limit))")
                                        .font(.system(size: 10, weight: .medium, design: .monospaced))
                                        .foregroundStyle(Color("AppTextSecondary"))
                                }
                                Text("· OPEN LOG")
                                    .font(.system(size: 10, weight: .bold, design: .serif))
                                    .foregroundStyle(Color.appAccent)
                            }
                        } else {
                            Text("OPEN SPEND LOG")
                                .font(.system(size: 10, weight: .bold, design: .serif))
                                .tracking(0.8)
                                .foregroundStyle(Color.appAccent)
                        }
                    }
                    .buttonStyle(.plain)
                    if !destination.note.isEmpty {
                        Text(destination.note)
                            .font(.system(size: 13, weight: .regular, design: .default))
                            .foregroundStyle(Color("AppTextSecondary"))
                            .lineLimit(2)
                    }
                    Button(action: onCreatePackingList) {
                        Text("CREATE PACKING LIST")
                            .font(.system(size: 10, weight: .bold, design: .serif))
                            .tracking(1.2)
                            .foregroundStyle(Color.appPrimary)
                    }
                    .buttonStyle(.plain)
                }
                .padding(.horizontal, 14)
                .padding(.top, 4)

                barcodeStrip
                    .padding(.horizontal, 12)
                    .padding(.top, 10)
                    .padding(.bottom, 12)
            }
        }
        .background(
            TicketStubShape()
                .fill(Color("AppSurface"))
                .shadow(color: Color.black.opacity(0.35), radius: 0, x: 2, y: 3)
        )
        .overlay {
            TicketStubShape()
                .stroke(Color.appAccent.opacity(0.5), lineWidth: 1.2)
        }
        .overlay {
            GeometryReader { geo in
                punchHole(at: CGPoint(x: 18, y: 14))
                punchHole(at: CGPoint(x: geo.size.width - 18, y: 14))
                punchHole(at: CGPoint(x: 18, y: geo.size.height - 14))
                punchHole(at: CGPoint(x: geo.size.width - 18, y: geo.size.height - 14))
            }
        }
        .clipShape(TicketStubShape())
        .padding(.horizontal, 16)
        .contentShape(TicketStubShape())
    }

    private var stampBadge: some View {
        ZStack {
            Circle()
                .strokeBorder(
                    (destination.visited ? Color.appPrimary : Color.appAccent).opacity(0.85),
                    style: StrokeStyle(lineWidth: 2, dash: [3, 2])
                )
                .frame(width: 52, height: 52)
                .rotationEffect(.degrees(-12))
            VStack(spacing: 1) {
                Image(systemName: destination.visited ? "checkmark.seal.fill" : "airplane")
                    .font(.system(size: 14, weight: .bold))
                Text(destination.visited ? "STAMPED" : "OPEN")
                    .font(.system(size: 7, weight: .bold, design: .serif))
                    .tracking(0.8)
            }
            .foregroundStyle(destination.visited ? Color.appPrimary : Color("AppTextSecondary"))
            .rotationEffect(.degrees(-12))
        }
        .shadow(color: Color.black.opacity(0.35), radius: 0, x: 2, y: 3)
    }

    private var barcodeStrip: some View {
        Canvas { context, size in
            var x: CGFloat = 0
            var index = 0
            while x < size.width {
                let width: CGFloat = (index % 5 == 0) ? 2.4 : ((index % 3 == 0) ? 1.6 : 1.0)
                let gap: CGFloat = (index % 4 == 0) ? 2.2 : 1.4
                let rect = CGRect(x: x, y: 0, width: width, height: size.height)
                context.fill(Path(rect), with: .color(Color("AppTextPrimary").opacity(0.75)))
                x += width + gap
                index += 1
            }
        }
        .frame(height: 22)
    }

    private func punchHole(at point: CGPoint) -> some View {
        Circle()
            .fill(Color("AppBackground"))
            .frame(width: 10, height: 10)
            .overlay {
                Circle()
                    .strokeBorder(Color.appAccent.opacity(0.4), lineWidth: 1)
            }
            .position(point)
    }
}
