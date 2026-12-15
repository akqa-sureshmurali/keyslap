import AppKit
import CoreText

// Capture the native system labels as curves, including the actual Japanese fallback runs.
let data = try Data(contentsOf: URL(fileURLWithPath: "build/labels.json"))
let labels = try JSONDecoder().decode([String].self, from: data)
var outlines: [String: [String: String]] = [:]
for (style, weight) in [("medium", NSFont.Weight.medium), ("heavy", .heavy)] {
    var shapes: [String:String] = [:]
    for label in labels {
        let text = NSAttributedString(string: label, attributes: [.font: NSFont.systemFont(ofSize: 100, weight: weight)])
        let line = CTLineCreateWithAttributedString(text)
        let path = CGMutablePath()
        for run in CTLineGetGlyphRuns(line) as! [CTRun] {
            let font = (CTRunGetAttributes(run) as NSDictionary)[kCTFontAttributeName] as! CTFont
            for i in 0..<CTRunGetGlyphCount(run) {
                var glyph: CGGlyph = 0
                var pos = CGPoint.zero
                CTRunGetGlyphs(run, CFRangeMake(i,1), &glyph)
                CTRunGetPositions(run, CFRangeMake(i,1), &pos)
                guard glyph != 0 else { fatalError("Missing glyph in " + label) }
                if let outline = CTFontCreatePathForGlyph(font, glyph, nil) {
                    path.addPath(outline, transform: CGAffineTransform(a: 1, b: 0, c: 0, d: -1, tx: pos.x, ty: -pos.y))
                }
            }
        }
        let rect = path.boundingBoxOfPath
        var d = ""
        path.applyWithBlock { p in
            let el = p.pointee
            let i = Int(el.type.rawValue)
            d += ["M","L","Q","C","Z"][i]
            for n in 0..<[1,1,2,3,0][i] {
                let xy = el.points[n]
                d += String(format:"%.2f %.2f ", xy.x-rect.midX, xy.y-rect.midY)
            }
        }
        guard !d.isEmpty else { fatalError("Empty outline for " + label) }
        shapes[label] = d
    }
    outlines[style] = shapes
}
try JSONEncoder().encode(outlines).write(to:URL(fileURLWithPath:"build/outlines.json"))
