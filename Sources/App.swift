import Foundation

private let seasonColour: [UInt8] = [218, 114, 180, 153]
private let seasonName = ["春 spring", "夏 summer", "秋 autumn", "冬 winter"]

private func days(_ s: Double) -> String {
    let d = Int(s / 86400), hrs = Int(s.truncatingRemainder(dividingBy: 86400) / 3600)
    if d == 0 { return hrs <= 1 ? "within the hour" : "in \(hrs) hours" }
    return "in \(d) day\(d == 1 ? "" : "s")" + (hrs > 0 ? " \(hrs) h" : "")
}

private func compose(w: Int, h: Int, k: Int, date: Date, now: Date, browsing: Bool, t: Double, live: Bool) -> Canvas {
    let ko = Calendar72.ko[k], s = k / 3, sekki = Calendar72.sekki[s]
    let season = s / 6, tint = seasonColour[season]
    let panel = 10, sceneH = max(8, h - panel)
    let cal = Calendar.current
    let hour = Double(cal.component(.hour, from: date)) + Double(cal.component(.minute, from: date)) / 60
    var painter = Painter(w: w, h: sceneH, ko: ko, sekki: s, hour: hour, t: t)
    let scene = painter.paint()
    var c = Canvas(w, h)
    for y in 0..<min(sceneH, h) { for x in 0..<w {
        let i = y * w + x
        c.glyph[i] = scene.glyph[i]; c.fg[i] = scene.fg[i]; c.bg[i] = scene.bg[i]; c.rgb[i] = scene.rgb[i]; c.wide[i] = scene.wide[i]
    }}

    // ---------------------------------------------------------------- the panel
    var y = sceneH + 1
    let lead = 3
    c.text(lead, y, "第\(k + 1)候", 244)
    c.text(lead + 8, y, ko.kanji, tint)
    c.text(lead + 10 + Canvas.width(ko.kanji), y, ko.romaji, 248)
    y += 1
    c.text(lead + 8, y, ko.english, 255)
    y += 1
    var info = "\(sekki.kanji) \(sekki.romaji) · \(sekki.english)"
    let period = Calendar72.now(date)
    if !browsing {
        let day = Int(now.timeIntervalSince(period.start) / 86400) + 1
        let total = Int((period.next.timeIntervalSince(period.start) / 86400).rounded())
        let next = Calendar72.ko[(k + 1) % 72]
        info += "   ·   day \(day) of \(total)   ·   next: \(next.kanji) \(next.english), \(days(period.next.timeIntervalSince(now)))"
    } else {
        let f = DateFormatter(); f.dateFormat = "d MMMM"
        info += "   ·   from about \(f.string(from: period.start))"
    }
    if Canvas.width(info) > w - lead - 2 { // keep to the window
        var cut = "", width = 0
        for ch in info { let cw = Canvas.width(String(ch)); if width + cw > w - lead - 3 { break }; cut.append(ch); width += cw }
        info = cut + "…"
    }
    c.text(lead, y, info, 246)
    y += 1
    // the year as 72 marks, Risshun first
    var x = lead
    for i in 0..<72 {
        let sea = i / 18
        c.put(x, y, i == k ? "◆" : i < k ? "·" : "·", i == k ? 231 : seasonColour[sea])
        if i % 18 == 17 && i < 71 { x += 1 }
        x += 1
    }
    c.text(x + 2, y, seasonName[season], tint)
    y += 2
    // the haiku for this solar term
    let hk = sekki.haiku
    let colW = max(22, hk.romaji.map(\.count).max()! + 6)
    for i in 0..<3 where y + i < h {
        c.text(lead, y + i, hk.romaji[i], 245)
        c.text(lead + colW, y + i, hk.english[i], 252)
    }
    if y + 2 < h { c.text(lead + colW + hk.english.map(\.count).max()! + 4, y + 2, "— " + hk.poet, 242) }

    if live {
        let keys = browsing ? "← → seasons   t today   q quit" : "← → seasons   q quit"
        c.text(w - keys.count - 2, h - 1, keys, 238)
    }
    return c
}

@main struct Kisetsu {
    static let usage = """
    kisetsu: Japan's 72 micro-seasons, in the terminal.

      kisetsu               Today's season, gently moving (← → to look at the others, t today, q quit)
      kisetsu --line        One line, for your shell prompt or login message
      kisetsu --year        All 72, with this year's dates
      kisetsu --ko 11       Show the 11th season (1–72)
      kisetsu --date 2027-04-01
      kisetsu --once        Print one picture and exit
    """

    static func main() {
        var args = Array(CommandLine.arguments.dropFirst())
        if args.contains("--help") || args.contains("-h") { print(usage); return }
        func take(_ flag: String) -> String? {
            guard let i = args.firstIndex(of: flag) else { return nil }
            guard i + 1 < args.count else { fail("\(flag) needs a value") }
            let v = args[i + 1]; args.removeSubrange(i...i + 1); return v
        }
        var date = Date()
        if let d = take("--date") {
            let f = DateFormatter(); f.dateFormat = "yyyy-MM-dd"
            guard let p = f.date(from: d) else { fail("Use --date YYYY-MM-DD") }
            date = p.addingTimeInterval(12 * 3600)
        }
        var k = Calendar72.index(date), browsing = false
        if let n = take("--ko") {
            guard let i = Int(n), (1...72).contains(i) else { fail("--ko takes 1 to 72") }
            k = i - 1; browsing = true
        }
        let once = args.contains("--once"), line = args.contains("--line"), year = args.contains("--year")
        args.removeAll { ["--once", "--line", "--year"].contains($0) }
        guard args.isEmpty else { fail(usage) }

        if line {
            let ko = Calendar72.ko[k], p = Calendar72.now(date)
            print("\(ko.kanji) \(ko.english) · day \(Int(date.timeIntervalSince(p.start) / 86400) + 1) of \(Int((p.next.timeIntervalSince(p.start) / 86400).rounded()))")
            return
        }
        if year {
            let f = DateFormatter(); f.dateFormat = "d MMM"
            let cal = Calendar.current
            var probe = cal.date(from: DateComponents(year: cal.component(.year, from: date), month: 2, day: 6))!
            for i in 0..<72 {
                let start = Calendar72.start(of: i, near: probe)
                if i % 3 == 0 {
                    let s = Calendar72.sekki[i / 3]
                    print("\n\(s.kanji) \(s.romaji) · \(s.english)")
                }
                let ko = Calendar72.ko[i]
                let pad = String(repeating: " ", count: max(1, 12 - Canvas.width(ko.kanji)))
                print(String(format: "  %2d  %@", i + 1, f.string(from: start).padding(toLength: 7, withPad: " ", startingAt: 0)) + "  \(ko.kanji)\(pad)\(ko.english)")
                probe = start.addingTimeInterval(5.1 * 86400)
            }
            return
        }

        let env = ProcessInfo.processInfo.environment
        let tty = isatty(STDOUT_FILENO) == 1
        let color = env["NO_COLOR"] == nil && (tty || env["FORCE_COLOR"] != nil)
        if once || !tty || isatty(STDIN_FILENO) != 1 {
            var (w, h) = tty ? terminalSize() : (100, 32)
            if let c = env["COLUMNS"].flatMap(Int.init), let l = env["LINES"].flatMap(Int.init) { (w, h) = (c, l) }
            let shown = browsing ? Calendar72.start(of: k, near: monthFor(k, near: date)).addingTimeInterval(2.5 * 86400) : date
            print(compose(w: w, h: h - 1, k: k, date: shown, now: date, browsing: browsing, t: 7, live: false).render(color: color))
            return
        }

        signal(SIGINT) { _ in quitFlag = 1 }
        signal(SIGTERM) { _ in quitFlag = 1 }
        signal(SIGHUP) { _ in quitFlag = 1 }
        let terminal = Terminal()
        terminal.open()
        defer { terminal.close() }
        let began = Date()
        var size = (0, 0)
        let today = k
        while quitFlag == 0 {
            for key in terminal.keys() {
                switch key {
                case 113, 81, 3: quitFlag = 1
                case 62, 108, 110: k = (k + 1) % 72; browsing = k != today || browsing && k != today
                case 60, 104, 98: k = (k + 71) % 72; browsing = k != today
                case 116, 84: k = today; browsing = false
                default: break
                }
            }
            if !browsing && k != today { browsing = true }
            let now = Date()
            // When browsing, show a moment in the middle of that season this year.
            let shown = browsing ? Calendar72.start(of: k, near: monthFor(k, near: now)).addingTimeInterval(2.5 * 86400 + 3600 * Double(Calendar.current.component(.hour, from: now))) : now
            let s = terminalSize()
            let clear = s != size ? "\u{1b}[2J" : ""
            size = s
            write(clear + "\u{1b}[H" + compose(w: s.0, h: s.1, k: k, date: shown, now: now, browsing: browsing,
                                               t: now.timeIntervalSince(began), live: true).render(color: color))
            usleep(90_000)
        }
    }

    // Roughly when in the current year season k falls (Risshun is about 4 February).
    static func monthFor(_ k: Int, near date: Date) -> Date {
        let cal = Calendar.current
        let feb4 = cal.date(from: DateComponents(year: cal.component(.year, from: date), month: 2, day: 4, hour: 12))!
        return feb4.addingTimeInterval(Double(k) * 365.2422 / 72 * 86400)
    }

    static func fail(_ message: String) -> Never {
        FileHandle.standardError.write(Data("kisetsu: \(message)\n".utf8))
        exit(1)
    }
}
