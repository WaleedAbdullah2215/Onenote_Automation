import SwiftUI

enum Brand {
    static let violet = Color(red: 0.35, green: 0.21, blue: 0.65)
    static let grape = Color(red: 0.22, green: 0.12, blue: 0.41)
    static let lilac = Color(red: 0.78, green: 0.69, blue: 0.99)
    static let mint = Color(red: 0.74, green: 0.91, blue: 0.84)
    static let peach = Color(red: 1, green: 0.74, blue: 0.66)
    static let cream = Color(red: 1, green: 0.98, blue: 0.93)
}

struct NotebookMark: View {
    var body: some View {
        Canvas { context, size in
            var context = context
            context.scaleBy(x: size.width / 128, y: size.height / 128)
            let tile = Path(roundedRect: CGRect(x: 8, y: 7, width: 112, height: 112), cornerRadius: 27)
            let shadow = Path(roundedRect: CGRect(x: 8, y: 10, width: 112, height: 112), cornerRadius: 27)
            context.fill(shadow, with: .color(Brand.grape.opacity(0.25)))
            context.fill(tile, with: .linearGradient(
                Gradient(colors: [Color(red: 0.9, green: 0.84, blue: 1), Brand.lilac]),
                startPoint: CGPoint(x: 15, y: 10), endPoint: CGPoint(x: 115, y: 120)
            ))

            let book = CGRect(x: 33, y: 29, width: 53, height: 66)
            let cover = Path(roundedRect: book.offsetBy(dx: 2, dy: 4), cornerRadius: 11)
            context.fill(cover, with: .color(Brand.violet))
            let page = Path(roundedRect: book, cornerRadius: 10)
            context.fill(page, with: .color(Brand.cream))
            context.stroke(page, with: .color(Brand.grape), lineWidth: 2.8)
            for y in [43.0, 55.0, 67.0, 79.0] {
                let wire = Path(roundedRect: CGRect(x: 27, y: y - 2, width: 12, height: 4), cornerRadius: 2)
                context.fill(wire, with: .color(Brand.violet))
            }

            for x in [49.0, 66.0] {
                context.fill(Path(ellipseIn: CGRect(x: x, y: 53, width: 5, height: 6)), with: .color(Brand.grape))
            }
            for x in [44.0, 69.0] {
                context.fill(Path(ellipseIn: CGRect(x: x, y: 63, width: 8, height: 5)), with: .color(Brand.peach))
            }
            let smile = Path { path in
                path.move(to: CGPoint(x: 56, y: 62))
                path.addQuadCurve(to: CGPoint(x: 65, y: 62), control: CGPoint(x: 60.5, y: 71))
            }
            context.stroke(smile, with: .color(Brand.grape), style: StrokeStyle(lineWidth: 2.1, lineCap: .round))

            var pencil = context
            pencil.translateBy(x: 91, y: 76)
            pencil.rotate(by: .degrees(32))
            let barrel = Path(roundedRect: CGRect(x: -5.5, y: -23, width: 11, height: 41), cornerRadius: 4)
            pencil.fill(barrel, with: .color(Brand.mint))
            pencil.stroke(barrel, with: .color(Brand.grape), lineWidth: 2.5)
            pencil.fill(Path(roundedRect: CGRect(x: -4, y: -21.5, width: 8, height: 8), cornerRadius: 2), with: .color(Brand.peach))
            let nib = Path { path in
                path.move(to: CGPoint(x: -5, y: 15))
                path.addLine(to: CGPoint(x: 0, y: 26))
                path.addLine(to: CGPoint(x: 5, y: 15))
                path.closeSubpath()
            }
            pencil.fill(nib, with: .color(Brand.grape))

            context.fill(sparkle(x: 98, y: 34, radius: 9), with: .color(Brand.cream))
            context.fill(sparkle(x: 21, y: 92, radius: 5), with: .color(Brand.cream))
        }
        .aspectRatio(1, contentMode: .fit)
        .accessibilityHidden(true)
    }

    private func sparkle(x: CGFloat, y: CGFloat, radius: CGFloat) -> Path {
        Path { path in
            path.move(to: CGPoint(x: x, y: y - radius))
            path.addQuadCurve(to: CGPoint(x: x + radius, y: y), control: CGPoint(x: x + 1, y: y - 1))
            path.addQuadCurve(to: CGPoint(x: x, y: y + radius), control: CGPoint(x: x + 1, y: y + 1))
            path.addQuadCurve(to: CGPoint(x: x - radius, y: y), control: CGPoint(x: x - 1, y: y + 1))
            path.addQuadCurve(to: CGPoint(x: x, y: y - radius), control: CGPoint(x: x - 1, y: y - 1))
            path.closeSubpath()
        }
    }
}

struct BrandWordmark: View {
    var size: CGFloat = 30

    var body: some View {
        Text("Waleed Lesson Ink")
            .font(.system(size: size, weight: .heavy, design: .rounded))
            .tracking(-size * 0.035)
            .fixedSize()
    }
}

struct RuledPaper: View {
    var body: some View {
        Canvas { context, size in
            let lines = Path { path in
                for y in stride(from: 32.0, to: size.height, by: 24) {
                    path.move(to: CGPoint(x: 0, y: y))
                    path.addLine(to: CGPoint(x: size.width, y: y))
                }
            }
            context.stroke(lines, with: .color(Brand.violet.opacity(0.11)), lineWidth: 0.75)
            let margin = Path { path in
                path.move(to: CGPoint(x: 18, y: 0))
                path.addLine(to: CGPoint(x: 18, y: size.height))
            }
            context.stroke(margin, with: .color(Brand.peach.opacity(0.6)), lineWidth: 1)
        }
        .background(Brand.cream)
        .accessibilityHidden(true)
    }
}
