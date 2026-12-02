import SwiftUI

struct PersonalHand: Codable {
    var samples: [String: [InkGlyph]] = [:]
    var count: Int { samples.values.filter { !$0.isEmpty }.count }

    func glyph(for character: Character, variant: Int) -> InkGlyph? {
        guard let choices = samples[String(character)], !choices.isEmpty else { return nil }
        return choices[variant % choices.count]
    }
}

struct PersonalHandEditor: View {
    @Binding var hand: PersonalHand
    @Environment(\.dismiss) private var dismiss
    @Environment(\.colorScheme) private var colorScheme
    @State private var selected = "a"
    @State private var strokes: [[CGPoint]] = []
    @State private var inStroke = false
    @State private var reference: NSImage?
    private let characters = Array("abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789θπ√=+−×÷°().,?!:;αβΔ/[]<>≤≥")
    private let unit: CGFloat = 10
    private let canvas = CGSize(width: 320, height: 208)

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                NotebookMark().frame(width: 44, height: 44)
                Text("Your handwriting")
                    .font(.system(.title2, design: .rounded, weight: .heavy))
                    .foregroundStyle(colorScheme == .dark ? Brand.lilac : Brand.grape)
                Spacer()
                Button("Done") { dismiss() }.keyboardShortcut(.cancelAction)
            }
            Text("Draw the selected character with your pen or trackpad. Save up to three versions of each character for natural variation.")
                .foregroundStyle(.secondary)
            HStack(alignment: .top, spacing: 18) {
                ScrollView {
                    LazyVGrid(columns: Array(repeating: GridItem(.fixed(32), spacing: 4), count: 7), spacing: 5) {
                        ForEach(characters, id: \.self) { character in
                            let label = String(character)
                            Button {
                                selected = label
                                strokes = []
                            } label: {
                                Text(label)
                                    .frame(width: 28, height: 23)
                                    .foregroundStyle(selected == label ? Color.white : Color.primary)
                                    .background(selected == label ? Brand.violet : hand.samples[label] != nil ? Brand.lilac.opacity(0.26) : Color.clear,
                                                in: RoundedRectangle(cornerRadius: 5))
                            }.buttonStyle(.plain)
                        }
                    }
                }.frame(width: 260, height: 245)
                VStack(alignment: .leading, spacing: 9) {
                    Text("Draw “\(selected)”").font(.headline)
                    Canvas { context, size in
                        if let reference, reference.size.width > 0, reference.size.height > 0 {
                            let scale = min((size.width - 30) / reference.size.width, 110 / reference.size.height)
                            let height = reference.size.height * scale
                            let rect = CGRect(x: 15, y: 140 - height, width: reference.size.width * scale, height: height)
                            context.drawLayer { layer in
                                layer.opacity = 0.32
                                layer.draw(Image(nsImage: reference), in: rect)
                            }
                        }
                        for (y, dashed) in [(36.0, true), (76.0, true), (136.0, false)] {
                            var guide = Path()
                            guide.move(to: CGPoint(x: 0, y: y))
                            guide.addLine(to: CGPoint(x: size.width, y: y))
                            context.stroke(guide, with: .color(.gray.opacity(0.5)),
                                           style: StrokeStyle(lineWidth: 1, dash: dashed ? [4, 4] : []))
                        }
                        for stroke in strokes {
                            guard let first = stroke.first else { continue }
                            if stroke.count == 1 {
                                context.fill(Path(ellipseIn: CGRect(x: first.x - 1.5, y: first.y - 1.5, width: 3, height: 3)),
                                             with: .color(.primary))
                            } else {
                                var path = Path()
                                path.addLines(stroke)
                                context.stroke(path, with: .color(.primary), style: StrokeStyle(lineWidth: 3, lineCap: .round, lineJoin: .round))
                            }
                        }
                    }
                    .frame(width: canvas.width, height: canvas.height)
                    .background(.background, in: RoundedRectangle(cornerRadius: 8))
                    .contentShape(Rectangle())
                    .gesture(DragGesture(minimumDistance: 0).onChanged { value in
                        let point = CGPoint(x: min(max(value.location.x, 0), canvas.width),
                                            y: min(max(value.location.y, 20), 183))
                        if inStroke {
                            strokes[strokes.count - 1].append(point)
                        } else {
                            strokes.append([point])
                            inStroke = true
                        }
                    }.onEnded { _ in inStroke = false })
                    Text("Top guide · lowercase height · baseline").font(.caption).foregroundStyle(.secondary)
                    HStack {
                        Button("Clear drawing") { strokes = [] }.disabled(strokes.isEmpty || inStroke)
                        Spacer()
                        Button("Save sample", action: save)
                            .buttonStyle(.borderedProminent)
                            .disabled(strokes.isEmpty || inStroke)
                    }
                    HStack {
                        Button("Paste trace image") {
                            reference = NSImage(pasteboard: .general)
                        }.help("Copy a tightly cropped letter from your notes, then paste it as a drawing guide.")
                        Button("Hide guide") { reference = nil }.disabled(reference == nil)
                    }
                }
            }
            HStack {
                Text("\(hand.count) characters trained · \(hand.samples[selected]?.count ?? 0) samples for “\(selected)”")
                    .font(.caption).foregroundStyle(.secondary)
                Spacer()
                Button("Remove last sample") {
                    guard var saved = hand.samples[selected], !saved.isEmpty else { return }
                    saved.removeLast()
                    hand.samples[selected] = saved.isEmpty ? nil : saved
                }.disabled(hand.samples[selected] == nil)
            }
        }
        .padding(24)
        .background {
            LinearGradient(colors: [Brand.lilac.opacity(0.13), Brand.mint.opacity(0.09)],
                           startPoint: .topLeading, endPoint: .bottomTrailing)
                .ignoresSafeArea()
        }
    }

    private func save() {
        let points = strokes.flatMap { $0 }
        guard let left = points.map(\.x).min(), let right = points.map(\.x).max() else { return }
        let scale = max(unit, (right - left) / 16)
        let glyph = InkGlyph(width: max(2, (right - left) / scale + 0.8), strokes: strokes.map { stroke in
            stroke.map { CGPoint(x: ($0.x - left) / scale + 0.4, y: ($0.y - 36) / unit) }
        })
        var variants = hand.samples[selected, default: []]
        if variants.count >= 3 { variants.removeFirst() }
        variants.append(glyph)
        hand.samples[selected] = variants
        strokes = []
    }
}
