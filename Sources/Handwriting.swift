import AppKit

struct InkGlyph: Codable {
    let width: CGFloat
    let strokes: [[CGPoint]]
}

enum Handwriting {
    // Each row is a pen drawing on a 10-unit cap-height grid. Pipes lift the pen.
    private static let alphabet = """
    A 9 0,10 4,0 8,10|2,6 7,6
    B 8 1,10 1,0 5,0 7,2 6,4 2,5 6,5 8,7 7,9 4,10 1,10
    C 9 8,1 5,0 2,2 1,5 2,8 4,10 8,9
    D 9 1,0 1,10 5,10 8,7 8,3 5,0 1,0
    E 8 7,0 1,0 1,10 8,10|1,5 6,5
    F 8 8,0 1,0 1,10|1,5 7,5
    G 10 8,1 5,0 2,2 1,6 3,9 6,10 9,8 9,5 6,5
    H 9 1,0 1,10|8,0 8,10|1,5 8,5
    I 5 0,0 5,0|3,0 2,10|0,10 5,10
    J 8 7,0 7,7 6,9 4,10 1,9 0,7
    K 9 1,0 1,10|8,0 1,6 8,10
    L 8 1,0 1,10 8,10
    M 11 1,10 1,0 5,7 10,0 10,10
    N 10 1,10 1,0 9,10 9,0
    O 10 5,0 2,1 1,5 2,9 5,10 8,9 9,5 8,2 5,0
    P 9 1,10 1,0 5,0 8,2 7,4 5,5 1,5
    Q 10 5,0 2,1 1,5 2,9 5,10 8,9 9,5 8,2 5,0|6,7 10,11
    R 9 1,10 1,0 5,0 8,2 7,4 5,5 1,5|4,5 9,10
    S 9 8,1 5,0 2,1 1,3 3,5 7,6 8,8 6,10 3,10 0,9
    T 9 0,0 9,0|5,0 4,10
    U 10 1,0 1,6 2,9 5,10 8,9 9,6 9,0
    V 9 0,0 4,10 9,0
    W 13 0,0 3,10 6,3 9,10 13,0
    X 9 0,0 8,10|9,0 1,10
    Y 9 0,0 5,5 9,0|5,5 4,10
    Z 9 0,0 8,0 0,10 9,10
    a 7 6,5 4,4 1,5 0,8 2,10 4,9 6,6|6,4 6,9 7,10
    b 7 1,0 0,9 2,10 5,9 7,7 6,5 4,4 1,6
    c 6 6,5 4,4 2,5 0,7 1,9 3,10 6,9
    d 7 6,5 4,4 2,5 0,7 1,9 3,10 5,8 6,5 7,0 6,9 7,10
    e 7 1,7 4,7 6,5 4,4 1,6 0,8 2,10 5,10 7,9
    f 6 6,1 4,0 2,2 1,11|0,5 5,5
    g 7 6,5 4,4 1,5 0,8 2,10 4,9 6,6|6,4 6,11 5,13 2,14 0,13
    h 7 1,0 0,10 1,7 4,4 6,5 6,9 7,10
    i 3 2,4 1,8 1,10 3,10|2,1
    j 4 4,4 3,12 2,14 0,13|4,1
    k 7 1,0 0,10|6,4 1,7 7,10
    l 3 2,0 1,8 1,10 3,10
    m 12 0,4 0,10 1,6 3,4 5,5 5,10 6,6 9,4 11,5 11,9 12,10
    n 7 0,4 0,10 1,7 4,4 6,5 6,9 7,10
    o 7 4,4 1,5 0,7 1,9 3,10 6,9 7,7 6,5 4,4
    p 7 1,4 0,14|1,6 4,4 6,5 7,7 5,9 2,10 1,9
    q 7 6,5 4,4 1,5 0,8 2,10 4,9 6,6|7,4 6,14
    r 6 0,4 0,10 1,7 3,5 5,4 6,5
    s 6 6,5 4,4 1,5 1,6 5,8 5,9 3,10 0,9
    t 5 3,1 2,7 2,9 3,10 5,9|0,4 5,4
    u 7 0,4 0,8 1,10 3,10 6,7 7,4|6,7 6,10 7,10
    v 7 0,4 3,10 7,4
    w 10 0,4 2,10 5,5 7,10 10,4
    x 7 0,4 2,5 4,8 6,10 7,9|7,4 5,5 3,8 0,10
    y 7 0,4 1,8 3,9 6,6|7,4 5,10 3,13 0,14
    z 7 0,4 7,4 0,10 7,10
    0 8 4,0 1,2 0,6 2,10 5,10 8,7 8,3 6,0 4,0
    1 6 0,3 4,0 3,10|0,10 6,10
    2 8 0,2 2,0 5,0 7,2 6,5 0,10 8,10
    3 8 0,1 4,0 7,1 7,3 4,5 7,6 8,8 6,10 2,10 0,9
    4 8 5,0 0,7 8,7|6,2 6,10
    5 8 7,0 2,0 1,5 4,4 7,5 8,7 7,9 4,10 0,9
    6 8 7,1 4,0 1,3 0,7 2,10 5,10 8,8 7,5 4,4 1,6
    7 8 0,0 8,0 3,10
    8 8 4,5 1,3 1,1 4,0 7,1 7,3 4,5 0,7 1,9 4,10 7,9 8,7 4,5
    9 8 7,5 5,6 2,6 0,4 1,1 4,0 7,1 8,4 7,8 4,10 1,9
    + 8 0,5 8,5|4,1 4,9
    − 8 0,5 8,5
    - 6 0,6 6,6
    = 8 0,4 8,4|0,7 8,7
    ≠ 8 0,4 8,4|0,7 8,7|7,1 1,10
    ≈ 9 0,4 2,3 6,5 9,4|0,8 2,7 6,9 9,8
    × 8 1,2 7,8|7,2 1,8
    * 7 3,0 3,6|0,2 6,4|6,2 0,4
    ÷ 8 0,5 8,5|4,1|4,9
    / 7 0,10 7,0
    ( 4 4,0 2,2 1,5 1,8 4,11
    ) 4 0,0 2,2 3,5 3,8 0,11
    [ 4 4,0 1,0 1,11 4,11
    ] 4 0,0 3,0 3,11 0,11
    { 5 5,0 3,1 3,4 1,5 3,6 3,9 5,11
    } 5 0,0 2,1 2,4 4,5 2,6 2,9 0,11
    | 2 1,0 1,11
    . 2 1,10
    , 2 2,9 1,12
    : 2 1,5|1,9
    ; 2 1,5|2,9 1,12
    ! 2 2,0 1,7|1,10
    ? 7 0,2 2,0 5,0 7,2 6,4 3,6 3,7|3,10
    ' 2 2,0 1,3
    " 5 2,0 1,3|5,0 4,3
    ° 5 2,0 0,1 0,3 2,4 4,3 4,1 2,0
    % 10 1,10 9,0|2,0 0,1 0,3 2,4 4,3 4,1 2,0|8,6 6,7 6,9 8,10 10,9 10,7 8,6
    < 8 8,1 0,5 8,9
    > 8 0,1 8,5 0,9
    ≤ 8 8,0 0,4 8,8|0,10 8,10
    ≥ 8 0,0 8,4 0,8|0,10 8,10
    √ 9 0,6 2,6 4,10 7,0 10,0
    θ 7 5,0 2,2 1,6 2,9 4,10 6,8 7,4 6,1 5,0|1,5 7,5
    π 9 0,4 9,4|3,4 2,10|7,4 6,8 7,10 9,9
    α 8 6,5 4,4 1,5 0,8 2,10 4,9 7,4|4,5 6,9 8,10
    β 8 0,14 1,5 3,1 5,0 7,1 7,3 5,5 3,5 6,6 8,8 7,10 5,11 2,10
    Δ 10 0,10 5,0 10,10 0,10
    ∞ 12 6,6 3,3 1,4 0,6 1,8 3,9 6,6 9,3 11,4 12,6 11,8 9,9 6,6
    → 12 0,5 12,5|8,1 12,5 8,9
    ± 8 0,4 8,4|4,0 4,8|0,10 8,10
    ∴ 8 4,3|1,9|7,9
    ∵ 8 1,3|7,3|4,9
    ½ 11 0,2 2,0 2,5|1,10 9,0|6,6 8,5 10,6 9,8 6,10 11,10
    ¼ 11 0,2 2,0 2,5|1,10 9,0|9,5 6,9 11,9|10,6 10,11
    ¾ 11 0,1 2,0 4,1 3,2 2,3 4,4 3,5 0,5|1,10 9,0|9,5 6,9 11,9|10,6 10,11
    · 3 1,6
    • 4 2,6 2.3,6
    ^ 7 0,5 3,1 7,5
    _ 7 0,11 7,11
    """

    private static let alternates = """
    a 7 6,6 4,4 1,5 0,8 1,10 4,9 6,5 6,4 5,8 6,10 7,9
    e 7 0,8 4,7 6,5 5,4 2,5 0,8 2,10 4,10 7,8
    f 6 6,2 5,0 3,0 2,3 2,8 1,13|0,6 6,5
    g 7 6,6 4,4 1,6 0,8 2,10 5,8 7,4 6,10 4,13 1,14 0,12
    o 7 5,4 2,4 0,7 1,9 4,10 7,8 7,6 5,4 4,5 5,6
    r 6 0,5 1,10 2,6 4,4 5,4 6,6
    s 6 6,5 5,4 2,4 1,6 4,7 6,8 4,10 1,10 0,9
    t 6 4,0 3,4 2,8 3,10 5,10 6,9|0,5 6,4
    y 7 0,4 2,9 4,9 7,4 6,9 4,13 1,14
    0 8 5,0 2,1 0,5 1,9 3,10 6,9 8,5 7,2 5,0
    1 5 0,3 3,0 3,10
    2 8 0,2 2,0 5,0 7,2 6,4 3,7 0,9 3,10 8,9
    """

    private static let glyphs = parseGlyphs(alphabet)
    private static let alternateGlyphs = parseGlyphs(alternates)

    private static func parseGlyphs(_ source: String) -> [Character: InkGlyph] {
        Dictionary(uniqueKeysWithValues: source.split(separator: "\n").map { row in
            let parts = row.split(separator: " ", maxSplits: 2)
            let strokes = parts[2].split(separator: "|").map { stroke in
                stroke.split(separator: " ").map { coordinate in
                    let xy = coordinate.split(separator: ",").map { Double($0)! }
                    return CGPoint(x: xy[0], y: xy[1])
                }
            }
            return (parts[0].first!, InkGlyph(width: Double(parts[1])!, strokes: strokes))
        })
    }

    private static let superscripts = Dictionary(uniqueKeysWithValues: zip("⁰¹²³⁴⁵⁶⁷⁸⁹⁺⁻⁼⁽⁾", "0123456789+−=()"))
    private static let subscripts = Dictionary(uniqueKeysWithValues: zip("₀₁₂₃₄₅₆₇₈₉₊₋₌₍₎", "0123456789+−=()"))
    private static let aliases: [Character: Character] = ["–": "−", "—": "−", "’": "'", "‘": "'", "“": "\"", "”": "\""]
    private static let curvedGlyphs = Set("BCDGJOPQRSUabcdefghijmnoprstuxy0235689()°θαβ")

    struct Mark {
        let character: Character
        let scale: CGFloat
        let offset: CGFloat

        let glyph: InkGlyph?
        let personal: Bool
        let spacing: CGFloat

        init(_ character: Character, hand: PersonalHand = PersonalHand(), index: Int = 0) {
            self.character = superscripts[character] ?? subscripts[character] ?? aliases[character] ?? character
            scale = superscripts[character] == nil && subscripts[character] == nil ? 1 : 0.65
            offset = superscripts[character] != nil ? -3 : (subscripts[character] != nil ? 6 : 0)
            let sample = hand.glyph(for: self.character, variant: index)
            let alternate = index % 3 == 1 ? alternateGlyphs[self.character] : nil
            self.glyph = sample ?? alternate ?? glyphs[self.character]
            personal = sample != nil
            spacing = 1.3 + CGFloat(index % 7) * 0.22
        }

        var advance: CGFloat { character.isWhitespace ? 5 : ((glyph?.width ?? 10) + spacing) * scale }
    }

    struct Note {
        let image: NSImage
        let png: Data
        let tiff: Data
    }

    struct Lesson {
        fileprivate let rows: [[[Mark]]]
        var partCount: Int { rows.count }
    }

    static func layout(_ text: String, size: CGFloat, hand: PersonalHand = PersonalHand()) -> Lesson? {
        guard !text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else { return nil }
        let maxWidth = 6200 / size
        var lines: [[Mark]] = []
        var characterIndex = 0
        for paragraph in text.components(separatedBy: "\n") {
            var row: [Mark] = []
            var width: CGFloat = 0
            for (wordIndex, rawWord) in paragraph.replacingOccurrences(of: "\t", with: "    ")
                .split(separator: " ", omittingEmptySubsequences: false).enumerated() {
                let word = rawWord.map { character in
                    defer { characterIndex += 1 }
                    return Mark(character, hand: hand, index: characterIndex)
                }
                let wordWidth = word.reduce(CGFloat.zero) { $0 + $1.advance }
                if wordIndex > 0 {
                    if !row.isEmpty && width + 5 + wordWidth > maxWidth {
                        lines.append(row)
                        row = []
                        width = 0
                    } else {
                        row.append(Mark(" "))
                        width += 5
                    }
                }
                for mark in word {
                    if width + mark.advance > maxWidth {
                        lines.append(row)
                        row = []
                        width = 0
                    }
                    row.append(mark)
                    width += mark.advance
                }
            }
            lines.append(row)
        }
        let limit = lines.count <= 96 ? 96 : 48
        let parts = stride(from: 0, to: lines.count, by: limit).map {
            Array(lines[$0..<min($0 + limit, lines.count)])
        }
        return Lesson(rows: parts)
    }

    static func render(_ text: String, color: NSColor, size: CGFloat) -> Note? {
        guard let lesson = layout(text, size: size) else { return nil }
        return render(lesson, part: 0, color: color, size: size)
    }

    static func render(_ lesson: Lesson, part: Int, color: NSColor, size: CGFloat) -> Note? {
        guard lesson.rows.indices.contains(part) else { return nil }
        let lines = lesson.rows[part]
        let unit = size / 10
        let padding: CGFloat = 14
        let width = ceil((lines.map { $0.reduce(CGFloat.zero) { $0 + $1.advance } }.max() ?? 0) * unit + padding * 2)
        let lineHeight = unit * 21
        let height = ceil(lineHeight * CGFloat(lines.count) + padding * 2)
        let resolution: CGFloat = max(1, min(2, 4500 / height))
        guard
              let bitmap = NSBitmapImageRep(bitmapDataPlanes: nil, pixelsWide: Int(ceil(width * resolution)),
                    pixelsHigh: Int(ceil(height * resolution)), bitsPerSample: 8, samplesPerPixel: 4,
                    hasAlpha: true, isPlanar: false, colorSpaceName: .deviceRGB, bytesPerRow: 0, bitsPerPixel: 0),
              let context = NSGraphicsContext(bitmapImageRep: bitmap) else { return nil }
        bitmap.size = CGSize(width: width, height: height)
        NSGraphicsContext.saveGraphicsState()
        NSGraphicsContext.current = context
        let cg = context.cgContext
        cg.clear(CGRect(x: 0, y: 0, width: width * resolution, height: height * resolution))
        cg.scaleBy(x: resolution, y: resolution)
        for (lineIndex, row) in lines.enumerated() {
            var x = padding
            let top = padding + CGFloat(lineIndex) * lineHeight + unit * (3.7 + sin(Double(lineIndex) * 1.6) * 0.35)
            for (index, mark) in row.enumerated() {
                defer { x += mark.advance * unit }
                guard !mark.character.isWhitespace else { continue }
                let variation = sin(Double(index * 29 + lineIndex * 13 + part * 37))
                let baseline = cos(Double(index * 47 + lineIndex * 31)) * (mark.personal ? 0.24 : 0.48)
                let slant = mark.personal ? 0.021 * variation : 0.12 + 0.06 * variation
                let verticalScale = mark.personal ? 1 : 1 + 0.067 * variation
                let factor = unit * mark.scale
                if let glyph = mark.glyph {
                    cg.setStrokeColor(color.cgColor)
                    cg.setFillColor(color.cgColor)
                    cg.setLineCap(.round)
                    cg.setLineJoin(.round)
                    let weight = max(0.9, unit * (0.60 + variation * 0.12))
                    cg.setLineWidth(weight)
                    for stroke in glyph.strokes {
                        let points = stroke.map { point in
                            CGPoint(x: x + (point.x + (10 - point.y) * slant) * factor,
                                    y: height - top - ((10 + (point.y - 10) * verticalScale) * mark.scale + mark.offset + baseline) * unit)
                        }
                        if points.count == 1 {
                            let p = points[0]
                            cg.fillEllipse(in: CGRect(x: p.x - weight * 0.65, y: p.y - weight * 0.65,
                                                       width: weight * 1.3, height: weight * 1.3))
                        } else {
                            cg.beginPath()
                            cg.move(to: points[0])
                            let smoothing: CGFloat = mark.personal ? 0.30 : (curvedGlyphs.contains(mark.character) ? 0.46 : 0.10)
                            for i in 1..<(points.count - 1) {
                                let corner = points[i]
                                cg.addLine(to: toward(points[i - 1], from: corner, by: smoothing))
                                cg.addQuadCurve(to: toward(points[i + 1], from: corner, by: smoothing), control: corner)
                            }
                            cg.addLine(to: points[points.count - 1])
                            cg.strokePath()
                        }
                    }
                } else {
                    let font = NSFont(name: "BradleyHandITCTT-Bold", size: size * 1.3 * mark.scale)
                        ?? NSFont.systemFont(ofSize: size * mark.scale)
                    (String(mark.character) as NSString).draw(at: CGPoint(x: x, y: height - top - unit * 13),
                        withAttributes: [.font: font, .foregroundColor: color])
                }
            }
        }
        NSGraphicsContext.restoreGraphicsState()
        guard let png = bitmap.representation(using: .png, properties: [:]), let tiff = bitmap.tiffRepresentation else { return nil }
        let image = NSImage(size: bitmap.size)
        image.addRepresentation(bitmap)
        return Note(image: image, png: png, tiff: tiff)
    }

    private static func toward(_ end: CGPoint, from start: CGPoint, by amount: CGFloat) -> CGPoint {
        CGPoint(x: start.x + (end.x - start.x) * amount, y: start.y + (end.y - start.y) * amount)
    }
}
