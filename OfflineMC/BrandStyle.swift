import SwiftUI

struct OfflineMCLogo: View {
    var size: CGFloat = 48
    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: size * 0.27, style: .continuous)
                .fill(LinearGradient(colors: [Color(red: 0.10, green: 0.26, blue: 0.31), Color(red: 0.04, green: 0.10, blue: 0.17)], startPoint: .topLeading, endPoint: .bottomTrailing))
            Canvas { context, canvas in
                let w = canvas.width, h = canvas.height
                let mint = Color(red: 0.43, green: 0.98, blue: 0.77)
                for (inset, opacity) in [(0.29, 0.55), (0.39, 0.85), (0.49, 1.0)] {
                    let rect = CGRect(x: w * inset, y: h * 0.12, width: w * (1 - inset * 2), height: h * 0.54)
                    var arc = Path()
                    arc.addArc(center: CGPoint(x: w / 2, y: h * 0.51), radius: rect.width / 2, startAngle: .degrees(220), endAngle: .degrees(320), clockwise: false)
                    context.stroke(arc, with: .color(mint.opacity(opacity)), style: StrokeStyle(lineWidth: max(1.5, w * 0.035), lineCap: .round))
                }
                let top = CGPoint(x: w * 0.5, y: h * 0.48)
                let left = CGPoint(x: w * 0.24, y: h * 0.62)
                let right = CGPoint(x: w * 0.5, y: h * 0.76)
                let back = CGPoint(x: w * 0.76, y: h * 0.62)
                var topFace = Path()
                topFace.move(to: top); topFace.addLine(to: back); topFace.addLine(to: right); topFace.addLine(to: left); topFace.closeSubpath()
                context.fill(topFace, with: .color(mint))
                var leftFace = Path()
                leftFace.move(to: left); leftFace.addLine(to: right); leftFace.addLine(to: CGPoint(x: w * 0.5, y: h * 0.91)); leftFace.addLine(to: CGPoint(x: w * 0.24, y: h * 0.77)); leftFace.closeSubpath()
                context.fill(leftFace, with: .color(Color(red: 0.12, green: 0.57, blue: 0.49)))
                var rightFace = Path()
                rightFace.move(to: right); rightFace.addLine(to: back); rightFace.addLine(to: CGPoint(x: w * 0.76, y: h * 0.77)); rightFace.addLine(to: CGPoint(x: w * 0.5, y: h * 0.91)); rightFace.closeSubpath()
                context.fill(rightFace, with: .color(Color(red: 0.11, green: 0.39, blue: 0.38)))
                var seam = Path()
                seam.move(to: top); seam.addLine(to: right); seam.move(to: CGPoint(x: w * 0.5, y: h * 0.76)); seam.addLine(to: CGPoint(x: w * 0.5, y: h * 0.91))
                context.stroke(seam, with: .color(.white.opacity(0.8)), style: StrokeStyle(lineWidth: max(1, w * 0.018), lineCap: .round))
            }.padding(size * 0.09)
        }.frame(width: size, height: size).accessibilityLabel("OfflineMC cube and signal logo")
    }
}

struct OfflineBackground: View {
    var body: some View {
        ZStack {
            Color(red: 0.025, green: 0.043, blue: 0.071)
            RadialGradient(colors: [Color.mint.opacity(0.13), .clear], center: .topTrailing, startRadius: 20, endRadius: 420)
        }.ignoresSafeArea()
    }
}

struct OfflineCard: ViewModifier {
    var radius: CGFloat = 22
    func body(content: Content) -> some View {
        if #available(iOS 26.0, *) {
            content.glassEffect(.regular, in: RoundedRectangle(cornerRadius: radius, style: .continuous))
        } else {
            content.background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: radius, style: .continuous))
                .overlay(RoundedRectangle(cornerRadius: radius, style: .continuous).stroke(.white.opacity(0.08), lineWidth: 1))
        }
    }
}

extension View {
    func offlineCard(radius: CGFloat = 22) -> some View { modifier(OfflineCard(radius: radius)) }
}
