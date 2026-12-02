import Foundation
import Vision
import ImageIO
import CoreGraphics

enum LessonText {
    static func prepare(_ raw: String) -> String {
        var text = raw.replacingOccurrences(of: "\r\n", with: "\n")
            .replacingOccurrences(of: "\\[", with: "")
            .replacingOccurrences(of: "\\]", with: "")
            .replacingOccurrences(of: "\\(", with: "")
            .replacingOccurrences(of: "\\)", with: "")
            .replacingOccurrences(of: "$$", with: "")
            .replacingOccurrences(of: "**", with: "")
        text = text.replacingOccurrences(of: #"(?m)^[ \t]{0,3}#{1,6}[ \t]+"#, with: "", options: .regularExpression)
        text = text.replacingOccurrences(of: #"(?m)^([ \t]*)[-*][ \t]+"#, with: "$1• ", options: .regularExpression)
        text = text.replacingOccurrences(of: #"`([^`\n]+)`"#, with: "$1", options: .regularExpression)
        text = text.replacingOccurrences(of: #"(?<![\w$])\$([^\n$]+)\$(?![\w$])"#, with: "$1", options: .regularExpression)
        text = text.replacingOccurrences(of: #"\\(?:dfrac|tfrac|frac)\{([^{}]*)\}\{([^{}]*)\}"#, with: "($1)/($2)", options: .regularExpression)
        text = text.replacingOccurrences(of: #"\\sqrt\{([^{}]*)\}"#, with: "√($1)", options: .regularExpression)
        let commands = ["theta": "θ", "pi": "π", "alpha": "α", "beta": "β", "Delta": "Δ",
                        "times": "×", "cdot": "·", "div": "÷", "leq": "≤", "geq": "≥", "neq": "≠",
                        "approx": "≈", "pm": "±", "infty": "∞", "to": "→", "circ": "°", "therefore": "∴",
                        "left": "", "right": "", "quad": "  ", "sin": "sin", "cos": "cos", "tan": "tan",
                        "log": "log", "ln": "ln"]
        for (command, replacement) in commands {
            text = text.replacingOccurrences(of: #"\\"# + command + #"(?![A-Za-z])"#,
                                              with: replacement, options: .regularExpression)
        }
        text = text.replacingOccurrences(of: "^°", with: "°").replacingOccurrences(of: "^{°}", with: "°")
        text = script(text, marker: "^", alphabet: "⁰¹²³⁴⁵⁶⁷⁸⁹⁺⁻⁼⁽⁾")
        return script(text, marker: "_", alphabet: "₀₁₂₃₄₅₆₇₈₉₊₋₌₍₎")
    }

    private static func script(_ text: String, marker: String, alphabet: String) -> String {
        let digits = Dictionary(uniqueKeysWithValues: zip("0123456789+-=()", alphabet))
        let pattern = NSRegularExpression.escapedPattern(for: marker) + #"(?:\{([0-9+\-=()]+)\}|([0-9]))"#
        guard let regex = try? NSRegularExpression(pattern: pattern) else { return text }
        var result = text
        for match in regex.matches(in: text, range: NSRange(text.startIndex..., in: text)).reversed() {
            let contents = match.range(at: 1).location == NSNotFound ? match.range(at: 2) : match.range(at: 1)
            guard let range = Range(match.range, in: result), let input = Range(contents, in: text) else { continue }
            result.replaceSubrange(range, with: String(text[input].compactMap { digits[$0] }))
        }
        return result
    }

    enum OCRFailure: LocalizedError {
        case invalidImage, noText

        var errorDescription: String? {
            switch self {
            case .invalidImage: "Couldn’t open that image. Use a PNG, JPEG, HEIC, or TIFF screenshot."
            case .noText: "No readable text found. Try a sharper screenshot."
            }
        }
    }

    static func recognize(_ data: Data) throws -> String {
        guard let source = CGImageSourceCreateWithData(data as CFData, nil),
              let image = CGImageSourceCreateThumbnailAtIndex(source, 0, [
                kCGImageSourceCreateThumbnailFromImageAlways: true,
                kCGImageSourceCreateThumbnailWithTransform: true,
                kCGImageSourceThumbnailMaxPixelSize: 4096
              ] as CFDictionary) else { throw OCRFailure.invalidImage }
        let request = VNRecognizeTextRequest()
        request.recognitionLevel = .accurate
        request.usesLanguageCorrection = false
        try VNImageRequestHandler(cgImage: image).perform([request])
        let lines = (request.results ?? []).compactMap { observation -> (CGRect, String)? in
            guard let text = observation.topCandidates(1).first?.string else { return nil }
            return (observation.boundingBox, text)
        }.sorted { $0.0.midY > $1.0.midY }

        var rows: [[(CGRect, String)]] = []
        for line in lines {
            if let previous = rows.last?.first,
               abs(previous.0.midY - line.0.midY) < min(previous.0.height, line.0.height) * 0.55 {
                rows[rows.count - 1].append(line)
            } else {
                rows.append([line])
            }
        }
        let text = rows.map { $0.sorted { $0.0.minX < $1.0.minX }.map { $0.1 }.joined(separator: "  ") }
            .joined(separator: "\n")
        guard !text.isEmpty else { throw OCRFailure.noText }
        return text
    }
}
