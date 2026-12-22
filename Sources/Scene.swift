import Foundation

typealias RGB = (Double, Double, Double)
private func scale(_ c: RGB, _ k: Double) -> RGB { (c.0 * k, c.1 * k, c.2 * k) }

enum Phase { case night, dawn, day, dusk }
enum Season: Int { case spring, summer, autumn, winter }

struct Painter {
    let w: Int, h: Int, ko: Ko, season: Season, phase: Phase, t: Double
    var c: Canvas
    let horizon: Int, groundTop: Int
    private var skyTop: RGB = (0, 0, 0), skyLow: RGB = (0, 0, 0)

    init(w: Int, h: Int, ko: Ko, sekki: Int, hour: Double, t: Double) {
        self.w = w; self.h = h; self.ko = ko; self.t = t
        season = Season(rawValue: sekki / 6)!   // Risshun opens spring
        let sunrise = [5.6, 4.8, 5.7, 6.6][season.rawValue], sunset = [18.2, 19.1, 17.9, 16.9][season.rawValue]
        var p: Phase = hour < sunrise - 0.6 || hour > sunset + 0.9 ? .night : hour < sunrise + 0.8 ? .dawn : hour > sunset - 0.6 ? .dusk : .day
        if ko.creature == .fireflies && p == .day { p = .dusk } // fireflies come out at dusk
        if ko.creature == .cicadas && ko.english.contains("evening") && p == .day { p = .dusk }
        phase = p
        c = Canvas(w, h)
        horizon = Int(Double(h) * 0.5)
        groundTop = Int(Double(h) * 0.64)
    }

    mutating func paint() -> Canvas {
        sky(); hills(); ground(); plant(); creature(); weather(); special()
        return c
    }

    // ---------------------------------------------------------------- helpers

    private mutating func put(_ x: Int, _ y: Int, _ g: Unicode.Scalar, _ col: UInt8) { c.put(x, y, g, col) }
    private mutating func draw(_ x: Int, _ y: Int, _ rows: [String], _ col: UInt8) {
        for (dy, row) in rows.enumerated() {
            var dx = 0
            for s in row.unicodeScalars { if s != " " { c.put(x + dx, y + dy, s, col) }; dx += Canvas.isWide(s) ? 2 : 1 }
        }
    }
    private var dark: Double { phase == .night ? 0.28 : phase == .day ? 1 : 0.7 }
    private var grey: Double {
        switch ko.weather { case .rain, .storm: 0.65; case .drizzle, .snow: 0.45; case .fog: 0.85; case .mist: 0.5; case .haze: 0.25; default: 0 }
    }
    private func greyed(_ col: RGB) -> RGB { mix3(col, (175, 178, 182), grey) }

    // ---------------------------------------------------------------- sky

    private mutating func sky() {
        let day: [(RGB, RGB)] = [((122, 165, 214), (228, 214, 226)), ((64, 138, 214), (196, 224, 240)),
                                 ((104, 148, 200), (236, 214, 186)), ((150, 170, 196), (226, 229, 234))]
        switch phase {
        case .day: (skyTop, skyLow) = day[season.rawValue]
        case .dawn: (skyTop, skyLow) = ((92, 104, 156), (242, 186, 160))
        case .dusk: (skyTop, skyLow) = ((54, 62, 112), (236, 150, 122))
        case .night: (skyTop, skyLow) = ((8, 10, 24), (30, 36, 62))
        }
        skyTop = greyed(phase == .night ? skyTop : skyTop); skyLow = greyed(skyLow)
        if phase == .night { skyTop = mix3(skyTop, (8, 10, 24), 0.7); skyLow = mix3(skyLow, (32, 36, 58), 0.7) }
        for y in 0..<groundTop { for x in 0..<w {
            c.sky(x, y, mix3(skyTop, skyLow, pow(Double(y) / Double(groundTop), 1.3)))
        }}
        if phase == .night && grey < 0.4 { // stars and a moon
            for y in 0..<horizon { for x in 0..<w where hash(x, y, 2) > 0.985 {
                put(x, y, hash(x, y, 3) > 0.8 ? "+" : ".", sin(t * 2 + hash(x, y, 4) * 9) > 0.6 ? 255 : 247)
            }}
            draw(w * 3 / 4, 2, [" _ ", "( )"], 230)
        }
        if (phase == .day || ko.special == .sunHigh) && grey < 0.5 && phase != .night {
            let sx = w * 4 / 5, sy = phase == .day ? 3 : horizon - 2
            for y in max(0, sy - 3)...max(0, sy + 3) { for x in max(0, sx - 8)..<min(w, sx + 9) {
                let d = hypot(Double(x - sx) / 2, Double(y - sy))
                if d < 3.2 { c.sky(x, y, mix3(mix3(skyTop, skyLow, Double(y) / Double(groundTop)), (255, 244, 214), pow(max(0, 1 - d / 3.2), 1.6) * (ko.special == .sunHigh ? 0.85 : 0.6))) }
            }}
        }
        if grey > 0.3 && ko.weather != .fog { // soft clouds
            for y in 0..<(horizon - 2) { for x in 0..<w {
                let n = fbm(Double(x) / 18 + t * 0.03, Double(y) / 4, 7, octaves: 3)
                if n > 0.55 { c.sky(x, y, mix3(mix3(skyTop, skyLow, Double(y) / Double(groundTop)), scale((205, 208, 212), dark), (n - 0.55) * 3 * grey)) }
            }}
        }
    }

    // ---------------------------------------------------------------- hills

    private mutating func hills() {
        let far: [RGB] = [(150, 176, 172), (84, 128, 108), (168, 124, 96), (204, 208, 218)]
        let near: [RGB] = [(104, 142, 112), (52, 98, 70), (138, 88, 62), (176, 184, 196)]
        for layer in 0..<2 {
            var col = layer == 0 ? far[season.rawValue] : near[season.rawValue]
            col = mix3(scale(col, dark), mix3(skyTop, skyLow, 0.8), (layer == 0 ? 0.45 : 0.15) + grey * 0.4)
            for x in 0..<w {
                let n = fbm(Double(x) / (layer == 0 ? 22 : 14), Double(layer) * 4, 30 + layer, octaves: 3)
                let top = horizon - Int(n * Double(h) * (layer == 0 ? 0.3 : 0.16)) + (layer == 0 ? -1 : 3)
                for y in max(0, top)..<max(max(0, top), groundTop) {
                    c.sky(x, y, mix3(col, mix3(skyTop, skyLow, 0.9), ko.weather == .mist ? Double(y - top) / 8 * 0.6 : 0))
                    c.put(x, y, " ", 16)
                }
                if season == .winter && layer == 0 && top >= 0 { c.put(x, top, "^", 255) } // snowcaps
            }
        }
    }

    // ---------------------------------------------------------------- ground

    private func waterColour() -> RGB { scale(mix3(skyLow, (70, 105, 130), 0.55), max(0.35, dark)) }

    private mutating func ground() {
        let greens: [RGB] = [(128, 170, 100), (78, 140, 72), (168, 150, 96), (140, 132, 110)]
        for y in groundTop..<h { for x in 0..<w {
            let depth = Double(y - groundTop) / Double(max(1, h - groundTop))
            var col: RGB, g: Unicode.Scalar = " ", fg: UInt8 = 16
            let sway = sin(t * 1.6 + Double(x) * 0.25 + Double(y)) > 0
            switch ko.ground {
            case .snow:
                col = mix3((238, 241, 246), (214, 222, 236), depth)
                if hash(x, y, 5) > 0.93 { g = "."; fg = 252 }
            case .frost:
                col = mix3((196, 202, 206), (160, 166, 150), depth)
                if hash(x, y, 5) > 0.9 { g = sin(t * 3 + Double(x)) > 0.7 ? "*" : "·"; fg = 255 }
            case .field, .grass:
                col = mix3(greens[season.rawValue], scale(greens[season.rawValue], 0.75), depth)
                if hash(x, y, 5) > (ko.ground == .grass ? 0.6 : 0.8) { g = sway ? "," : "'"; fg = season == .autumn ? 136 : 64 }
            case .earth:
                col = mix3((134, 104, 76), (104, 80, 60), depth)
                if hash(x, y, 5) > 0.85 { g = "."; fg = 94 }
            case .wheat:
                col = mix3((214, 182, 100), (186, 150, 78), depth)
                if hash(x, y, 5) > 0.45 { g = sway ? "/" : "|"; fg = 179 }
            case .paddy:
                let rows = (y - groundTop) % 2 == 0
                col = waterColour()
                if rows && x % 3 == 0 && ko.plant != .ripeRice { g = sway ? "\"" : "'"; fg = season == .autumn ? 179 : 71 }
                else if hash(x, y + Int(t * 2), 6) > 0.96 { g = "~"; fg = 252 }
            case .pond:
                col = waterColour()
                if (x + y * 3 + Int(t * 3)) % 23 == 0 { g = "~"; fg = 250 }
            case .river:
                let band = y > groundTop + 1 && y < h - 2
                col = band ? waterColour() : greens[season.rawValue]
                if band && (x + Int(t * 6) + y * 7) % 11 == 0 { g = "~"; fg = 253 }
                if !band && hash(x, y, 5) > 0.7 { g = ","; fg = 64 }
            }
            c.sky(x, y, scale(greyed(col), dark))
            c.put(x, y, g, fg)
        }}
        if ko.special == .ice || ko.special == .crackIce { // ice on the water
            for y in groundTop..<h { for x in 0..<w {
                let open = ko.special == .crackIce && fbm(Double(x) / 8, Double(y) / 2, 40, octaves: 2) > 0.6
                if !open { c.sky(x, y, scale((210, 224, 232), dark)); c.put(x, y, hash(x, y, 8) > 0.92 ? "-" : " ", 153) }
                else if hash(x, y, 9) > 0.7 { c.put(x, y, "~", 252) }
            }}
            if ko.special == .crackIce { for k in 0..<6 {
                var x = Int(hash(k, 1, 41) * Double(w)), y = groundTop
                while y < h { put(x, y, hash(x, y, 2) > 0.5 ? "/" : "\\", 67); x += hash(x, y, 3) > 0.5 ? 1 : -1; y += 1 }
            }}
        }
    }

    // ---------------------------------------------------------------- plants

    private mutating func branch(blossom: [UInt8], leaf: [UInt8], petal: Unicode.Scalar, density: Double, fall: [UInt8]) {
        // One bough reaching in from the top left, with a few twigs; blossom gathers along it and at the tips.
        let wood: UInt8 = phase == .night ? 235 : 95
        var tips: [(Int, Int)] = []
        let length = Int(Double(w) * 0.42), sway = sin(t * 0.7) * 0.4
        var last = 1
        let barkFg: UInt8 = phase == .night ? 235 : 95
        for x in 0..<length {
            let u = Double(x) / Double(length)
            let yf = 1.6 + u * u * 5 + sway * u + sin(u * 7) * 0.4   // in rows
            let top = Int(yf * 2), thick = u < 0.3 ? 3 : u < 0.7 ? 2 : 1  // in half-rows
            var cells: [Int: (Bool, Bool)] = [:]
            for half in top..<(top + thick) { let row = half / 2; var cell = cells[row] ?? (false, false); if half % 2 == 0 { cell.0 = true } else { cell.1 = true }; cells[row] = cell }
            for (row, cell) in cells { put(x, row, cell.0 && cell.1 ? "█" : cell.0 ? "▀" : "▄", barkFg) }
            let y = Int(yf); last = y
            if x > 4 && x % 7 == 3 { // a twig
                let up = hash(x, 0, 52) > 0.45
                let len = 2 + Int(hash(x, 1, 53) * 3)
                for i in 1...len { put(x + i, up ? y - (i + 1) / 2 : y + (i + 1) / 2 + 1, up ? "/" : "\\", barkFg) }
                tips.append((x + len, up ? y - (len + 1) / 2 : y + (len + 1) / 2 + 1))
            }
            if x > length / 3 && x % 5 == 0 { tips.append((x, y)) }
        }
        tips.append((length, last))
        for (tx, ty) in tips {
            for k in 0..<Int(5 * density) {
                let x = tx + Int(hash(tx, k, 60) * 4) - 2, y = ty + Int(hash(ty + k, k, 61) * 3) - 1
                if !leaf.isEmpty && hash(x, y, 62) > 0.45 { put(x, y, "&", leaf[k % leaf.count]) }
                else if !blossom.isEmpty { put(x, y, k % 3 == 0 ? "o" : petal, blossom[k % blossom.count]) }
            }
        }
        if !fall.isEmpty { // petals or leaves drifting down
            for k in 0..<max(4, w / 8) {
                let speed = 1.5 + hash(k, 0, 70) * 2
                let y = (hash(k, 1, 71) * Double(h) + t * speed).truncatingRemainder(dividingBy: Double(h))
                let x = (hash(k, 2, 72) * Double(w) * 0.7 + t * (ko.weather == .wind ? 6 : 1.2) + sin(t + Double(k)) * 2).truncatingRemainder(dividingBy: Double(w))
                put(Int(x), Int(y), k % 2 == 0 ? "," : "'", fall[k % fall.count])
            }
        }
    }

    private mutating func clump(_ rows: [String], _ col: [UInt8], count: Int, yOffset: Int = 0) {
        for k in 0..<count {
            let x = Int(hash(k, 3, 80) * Double(w - 8)) + 2
            let y = groundTop + yOffset + Int(hash(k, 4, 81) * Double(max(1, h - groundTop - rows.count)))
            let sway = sin(t * 1.2 + Double(k)) > 0.6 ? 1 : 0
            for (i, row) in rows.enumerated() { draw(x + (i == 0 ? sway : 0), y - rows.count + 1 + i, [row], col[min(i, col.count - 1)]) }
        }
    }

    private mutating func plant() {
        switch ko.plant {
        case .none: break
        case .plum: branch(blossom: [255, 224, 168], leaf: [], petal: "*", density: 1, fall: [255, 224])
        case .peach: branch(blossom: [211, 217, 218], leaf: [], petal: "*", density: 1.3, fall: [217])
        case .cherry: branch(blossom: [225, 224, 218, 231], leaf: [], petal: "*", density: 2, fall: [225, 224, 218])
        case .camellia: branch(blossom: [160, 161, 124], leaf: [22, 28, 23], petal: "o", density: 1.4, fall: [])
        case .citrus: branch(blossom: [214, 208, 220], leaf: [22, 28, 29], petal: "o", density: 1.4, fall: [])
        case .maple: branch(blossom: [160, 166, 202, 130, 172], leaf: [], petal: "*", density: 1.6, fall: [166, 160, 172, 130])
        case .mulberry: branch(blossom: [], leaf: [28, 34, 70], petal: "&", density: 1.6, fall: [])
        case .paulownia: branch(blossom: [137, 94, 101], leaf: [28, 34, 64], petal: "o", density: 1.6, fall: [])
        case .bare: branch(blossom: [], leaf: [], petal: " ", density: 0, fall: [])
        case .willow:
            for k in 0..<w / 5 {
                let x = k * 5 + Int(hash(k, 0, 90) * 3), len = 4 + Int(hash(k, 1, 91) * Double(horizon))
                for y in 0..<len { put(x + Int(sin(t + Double(y) * 0.3 + Double(k)) * 0.8), y, y % 2 == 0 ? "(" : "|", season == .spring ? 150 : 107) }
            }
        case .bamboo:
            for k in 0..<max(3, w / 9) {
                let x = Int(hash(k, 0, 92) * Double(w)), top = Int(hash(k, 1, 93) * 4)
                for y in min(top, groundTop + 3)..<(groundTop + 3) { put(x + (sin(t * 0.7 + Double(k)) > 0.7 && y < 6 ? 1 : 0), y, y % 4 == 0 ? "+" : "|", 64) }
                for y in stride(from: top + 1, to: groundTop, by: 3) { draw(x + 1, y, ["~-."], 71); draw(x - 3, y + 1, [".-~"], 65) }
            }
            clump(["/\\"], [137], count: w / 14) // shoots
        case .reeds: clump(["Y", "|", "|", "|"], [180, 107, 107, 101], count: w / 4)
        case .iris: clump(["V", "|", "||"], [98, 71, 71], count: w / 6)
        case .lotus:
            clump(["(__)"], [71], count: w / 6, yOffset: 1)
            clump(["\\/", "|"], [218, 71], count: w / 12, yOffset: 1)
        case .chrysanthemum: clump(["@", "|", "\\|/"], [226, 71, 71], count: w / 7); clump(["*", "|"], [255, 71], count: w / 9)
        case .daffodil: clump(["o", "Y", "|"], [220, 226, 71], count: w / 8)
        case .peony: clump(["@@", "\\/", "|"], [218, 71, 71], count: w / 9)
        case .safflower: clump(["*", "|"], [208, 71], count: w / 4)
        case .cotton: clump(["o", "|", "|"], [255, 95, 95], count: w / 5)
        case .butterbur: clump(["@", ","], [149, 71], count: w / 10)
        case .parsley: clump(["\\|/", "^"], [71, 71], count: w / 7)
        case .ripeRice: clump([")", "|"], [179, 143], count: w / 2)
        }
    }

    // ---------------------------------------------------------------- creatures

    private mutating func flyer(_ glyphs: [String], color: UInt8, count: Int, y0: Int, speed: Double, dir: Double, formation: Bool = false) {
        for k in 0..<count {
            let lane = formation ? Double(k - count / 2) * 0.6 + 3 : hash(k, 0, 100) * Double(max(1, horizon - y0 - 2))
            let lead = formation ? -Double(abs(k - count / 2)) * 3 : hash(k, 1, 101) * Double(w)
            var x = (lead + t * speed * (formation ? 1 : 0.7 + hash(k, 2, 102))).truncatingRemainder(dividingBy: Double(w + 20))
            if dir < 0 { x = Double(w) - x }
            let y = Double(y0) + lane + (formation ? 0 : sin(t * 2 + Double(k)) * 1.5)
            draw(Int(x), Int(y), [glyphs[(Int(t * 4) + k) % glyphs.count]], color)
        }
    }

    private mutating func creature() {
        let cx = w / 2, gy = groundTop
        switch ko.creature {
        case .none: break
        case .warbler:
            draw(w * 3 / 10, 3, ["<')"], 143)
            if Int(t * 1.5) % 3 != 0 { draw(w * 3 / 10 + 3 - Int(t.truncatingRemainder(dividingBy: 2)), 1, ["♪"], 187) }
        case .fish:
            let x = Int((t * 3).truncatingRemainder(dividingBy: Double(w)))
            draw(x, gy + 2, ["><>"], 173); draw(w - x, gy + 4, ["<><"], 137)
        case .insects:
            for k in 0..<w / 6 {
                let x = Int(hash(k, 0, 110) * Double(w)), y = gy + Int(hash(k, 1, 111) * Double(h - gy))
                put(x, y, "o", 94)
                if Int(t + Double(k)) % 3 == 0 { put(x + Int(t * 2 + Double(k)) % 4, y - 1, ":", 236) }
            }
        case .butterflies: flyer(["}{", ")(", "><"], color: 229, count: 3, y0: horizon - 4, speed: 4, dir: 1); flyer(["}{", ")("], color: 255, count: 2, y0: gy - 2, speed: 3, dir: -1)
        case .sparrows:
            draw(w * 3 / 10, 3, ["\\___/"], 137)
            for k in 0..<4 {
                let hop = Int(t * 2 + Double(k * 3)) % 6 == 0 ? 1 : 0
                draw(cx - 10 + k * 6 + Int(sin(t * 0.5 + Double(k)) * 3), gy + 1 - hop, ["<')"], 137)
            }
        case .swallows: flyer(["v", "^", "-"], color: 236, count: 5, y0: 2, speed: 18, dir: 1)
        case .swallowsLeaving:
            for x in 0..<w { put(x, 6 + (abs(x - w / 2) < w / 2 ? (x - w / 2) * (x - w / 2) / max(1, w * 6) : 0), "_", 240) }
            for k in 0..<10 { draw(w / 5 + k * 3, 5 + (w / 5 + k * 3 - w / 2) * (w / 5 + k * 3 - w / 2) / max(1, w * 6), ["v"], 236) }
            flyer(["v", "^"], color: 236, count: 3, y0: 1, speed: 14, dir: -1)
        case .geese:
            let north = ko.english.contains("north")
            flyer(["v", "V"], color: phase == .night ? 245 : 238, count: 9, y0: 3, speed: 5, dir: north ? 1 : -1, formation: true)
        case .frogs:
            for k in 0..<3 {
                let x = w / 4 + k * w / 4, y = gy + 2 + k % 2
                draw(x, y, ["(___)"], 65); draw(x + 1, y - 1, ["@v@"], 70)
                if Int(t + Double(k)) % 4 == 0 { draw(x + 4, y - 3, ["kero"], 151) }
            }
        case .worms:
            for k in 0..<5 {
                let x = Int(hash(k, 0, 120) * Double(w - 6)), y = gy + 1 + Int(hash(k, 1, 121) * Double(h - gy - 2))
                draw(x, y, [Int(t * 2 + Double(k)) % 2 == 0 ? "~~" : "_~~"], 174)
            }
        case .silkworms:
            for k in 0..<5 { draw(w / 8 + k * 7, 4 + k % 3, [Int(t * 2 + Double(k)) % 2 == 0 ? "oooo" : "ooo o"], 255) }
        case .mantis: draw(cx, gy - 3, [" ,", "(\\", " |\\", " | "], 70)
        case .fireflies:
            for k in 0..<w / 3 {
                let x = Int(hash(k, 0, 130) * Double(w) + sin(t * 0.4 + Double(k)) * 3)
                let y = horizon - 3 + Int(hash(k, 1, 131) * Double(h - horizon) + cos(t * 0.3 + Double(k)) * 1.5)
                let glow = sin(t * (1 + hash(k, 2, 132)) + Double(k) * 1.7)
                if glow > 0.2 { put(x, y, glow > 0.8 ? "•" : ".", glow > 0.8 ? 191 : 143) }
            }
        case .hawk:
            let a = t * 0.6
            draw(cx + Int(cos(a) * Double(w) * 0.25), 5 + Int(sin(a) * 2.5), [Int(t * 3) % 2 == 0 ? "~v~" : "-v-"], 94)
            draw(cx / 2 + Int(cos(a * 1.4 + 2) * Double(w) * 0.12), 8 + Int(sin(a * 1.4) * 1.5), [Int(t * 4) % 2 == 0 ? "^v^" : "-v-"], 137)
        case .cicadas:
            if ko.plant == .none { // a tree for them to sing in
                for y in min(4, gy)..<gy { put(w / 5, y, "|", 94) }
                for y in 1..<8 { for x in (w / 5 - 9)...(w / 5 + 9) where hash(x, y, 140) > 0.35 && abs(x - w / 5) < 10 - abs(y - 4) * 2 { put(x, y, "&", 28) } }
            }
            let song = ko.english.contains("evening") ? "kana kana kana" : "miin miin miin"
            if Int(t) % 4 != 3 { draw(w / 5 + 10, 3 + Int(t) % 3, [song], 186) }
        case .wagtails:
            draw(cx - 12, gy + 1, ["(___)"], 245); draw(cx + 8, gy + 2, ["(__)"], 245)
            draw(cx - 11, gy, [Int(t * 3) % 2 == 0 ? "<'=" : "<'-"], 255)
        case .crickets:
            for k in 0..<3 { draw(w / 5 + k * w / 4, gy + 2 + k, ["\"="], 94) }
            if Int(t * 2) % 3 != 0 { draw(w / 5 + 4, gy - 1, ["riin  riin"], 187) }
        case .bear:
            let x = w * 2 / 3, y = horizon
            draw(x, y, ["  _____  ", " /     \\ ", "/       \\"], 240)
            for yy in (y + 1)...(y + 2) { for xx in (x + 2)...(x + 6) { c.sky(xx, yy, (20, 18, 16)) } }
            draw(x + 7, y - 1 - Int(t.truncatingRemainder(dividingBy: 3)), ["z"], 250); draw(x + 9, y - 2 - Int(t.truncatingRemainder(dividingBy: 3)), ["Z"], 252)
        case .salmon:
            for k in 0..<5 {
                let x = Int((Double(w) - (t * (4 + Double(k)) + hash(k, 0, 150) * Double(w)).truncatingRemainder(dividingBy: Double(w + 6))))
                let jump = (Int(t * 2) + k) % 7 == 0 ? 2 : 0
                draw(x, gy + 2 + k % 3 - jump, ["<><"], 174)
            }
        case .deer:
            draw(cx - 6, gy - 4, ["   __", "  (o_\\_______", "      \\      )", "       ||   ||", "       ||   ||"], 94)
            draw(cx + 12, gy + 2, ["\\Y/"], 137) // the shed antler
        case .pheasant:
            draw(cx - 6, gy - 1, ["<@)====-"], 130); put(cx - 5, gy - 1, "@", 160)
            if Int(t) % 5 == 0 { draw(cx - 8, gy - 3, ["ken-ken"], 187) }
        case .hen:
            draw(cx - 4, gy - 2, [" ,", "<')__)", "  ||"], 255); put(cx - 3, gy - 2, ",", 160)
            draw(cx + 4, gy, ["o o"], 230)
        }
    }

    // ---------------------------------------------------------------- weather

    private mutating func weather() {
        func particles(_ n: Int, _ g: [Unicode.Scalar], _ col: UInt8, speed: Double, drift: Double) {
            for k in 0..<n {
                let y = (hash(k, 0, 160) * Double(h) + t * speed * (0.8 + hash(k, 1, 161) * 0.4)).truncatingRemainder(dividingBy: Double(h))
                let x = (hash(k, 2, 162) * Double(w) + t * drift + y * drift * 0.05 + sin(t + Double(k)) * (speed < 5 ? 1 : 0))
                    .truncatingRemainder(dividingBy: Double(w))
                put(Int(x < 0 ? x + Double(w) : x), Int(y), g[k % g.count], col)
            }
        }
        switch ko.weather {
        case .snow: particles(w * h / 28, ["*", ".", "·"], 255, speed: 2.5, drift: 0.8)
        case .rain: particles(w * h / 18, ["/", "|"], 110, speed: 22, drift: -6)
        case .storm: particles(w * h / 10, ["/", "/", "|"], 110, speed: 30, drift: -10)
        case .drizzle: particles(w * h / 45, [",", "'"], 152, speed: 10, drift: -2)
        case .wind: particles(w / 2, ["~", "-", "~"], 250, speed: 0.5, drift: 22)
        case .thaw: particles(w / 3, ["'", "."], 153, speed: 6, drift: 0)
        case .haze:
            for x in 0..<w where Int(t * 3 + Double(x) * 0.7) % 9 == 0 { put(x, groundTop - 1, "~", 223) }
        case .mist, .fog:
            let strength = ko.weather == .fog ? 0.8 : 0.45
            for y in 0..<h { for x in 0..<w {
                let band = ko.weather == .fog ? 1.0 : max(0, 1 - abs(Double(y - horizon - 1)) / 4)
                let n = fbm(Double(x) / 14 - t * 0.15, Double(y) / 3, 170, octaves: 3)
                let k = strength * band * (0.6 + n * 0.6)
                if k > 0.15 {
                    c.sky(x, y, mix3(skyLow, scale((222, 224, 228), dark), 0.5))
                    if k > 0.55 { c.put(x, y, " ", 16) }
                }
            }}
        case .clear: break
        }
    }

    // ---------------------------------------------------------------- specials

    private mutating func special() {
        switch ko.special {
        case .rainbow:
            let colours: [RGB] = [(230, 110, 110), (236, 170, 100), (236, 222, 120), (130, 200, 130), (120, 160, 220), (160, 130, 200)]
            let cx = Double(w) * 0.6, cy = Double(groundTop), r0 = Double(w) * 0.32
            for y in 0..<groundTop { for x in 0..<w {
                let d = hypot((Double(x) - cx) / 2, Double(y) - cy) * 2 - r0
                let band = Int(-d / 1.6)
                if band >= 0 && band < 6 { c.sky(x, y, mix3(mix3(skyTop, skyLow, Double(y) / Double(groundTop)), colours[band], 0.4)) }
            }}
        case .lightningFar, .thunder:
            let flash = (Int(t * 4) % 23 == 0)
            if flash {
                let x0 = Int(hash(Int(t / 6), 0, 180) * Double(w - 10)) + 5
                var x = x0
                for y in 0..<(ko.special == .thunder ? groundTop : horizon) { put(x, y, y % 3 == 2 ? "/" : "|", 230); x += hash(x, y, 181) > 0.5 ? 1 : -1 }
            }
            if ko.special == .lightningFar && Int(t * 2) % 11 == 0 { draw(w - 18, horizon - 3, ["goro goro"], 245) }
        case .dew:
            for y in groundTop..<h { for x in 0..<w where hash(x, y, 190) > 0.88 {
                if sin(t * 2 + hash(x, y, 191) * 12) > 0.5 { put(x, y, "°", 255) }
            }}
        default: break
        }
    }
}
