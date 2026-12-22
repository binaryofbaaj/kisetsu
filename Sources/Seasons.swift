import Foundation

// The 24 sekki (solar terms) and 72 kō (micro-seasons) of the old Japanese calendar.
// Each kō is 5° of the Sun's path along the ecliptic; the year starts at Risshun, 315°.

struct Sekki { let kanji: String, romaji: String, english: String, haiku: Haiku }
struct Haiku { let romaji: [String], english: [String], poet: String }

// What to paint for a kō.
enum Weather { case clear, snow, rain, drizzle, mist, fog, wind, haze, storm, thaw }
enum Ground { case snow, field, paddy, pond, wheat, river, grass, earth, frost }
enum Plant { case none, plum, peach, cherry, camellia, citrus, bamboo, reeds, iris, lotus, chrysanthemum, maple, bare, daffodil,
                  peony, safflower, cotton, butterbur, paulownia, parsley, ripeRice, mulberry, willow }
enum Creature { case none, warbler, fish, insects, butterflies, sparrows, swallows, geese, frogs, worms, silkworms, mantis,
                     fireflies, hawk, cicadas, wagtails, crickets, bear, salmon, deer, pheasant, hen, swallowsLeaving }
enum Special { case none, rainbow, thunder, ice, dew, lightningFar, sunHigh, crackIce }

struct Ko {
    let kanji: String, romaji: String, english: String
    let weather: Weather, ground: Ground, plant: Plant, creature: Creature, special: Special
}

enum Calendar72 {
    static let sekki: [Sekki] = [
        Sekki(kanji: "立春", romaji: "Risshun", english: "spring begins",
              haiku: Haiku(romaji: ["ume ga ka ni", "notto hi no deru", "yamaji kana"],
                           english: ["in the scent of plum", "the sun comes up all at once —", "a mountain path"], poet: "Bashō")),
        Sekki(kanji: "雨水", romaji: "Usui", english: "rain water",
              haiku: Haiku(romaji: ["yuki tokete", "mura ippai no", "kodomo kana"],
                           english: ["the snow has melted —", "the whole village", "full of children"], poet: "Issa")),
        Sekki(kanji: "啓蟄", romaji: "Keichitsu", english: "insects wake",
              haiku: Haiku(romaji: ["haru no umi", "hinemosu notari", "notari kana"],
                           english: ["the spring sea", "all day long, rising and falling,", "rising and falling"], poet: "Buson")),
        Sekki(kanji: "春分", romaji: "Shunbun", english: "spring equinox",
              haiku: Haiku(romaji: ["na no hana ya", "tsuki wa higashi ni", "hi wa nishi ni"],
                           english: ["fields of rape flowers —", "the moon in the east,", "the sun in the west"], poet: "Buson")),
        Sekki(kanji: "清明", romaji: "Seimei", english: "clear and bright",
              haiku: Haiku(romaji: ["samazama no", "koto omoidasu", "sakura kana"],
                           english: ["so many things", "they bring back to me —", "cherry blossoms"], poet: "Bashō")),
        Sekki(kanji: "穀雨", romaji: "Kokuu", english: "grain rain",
              haiku: Haiku(romaji: ["tsubaki ochi", "kinō no ame o", "koboshikeri"],
                           english: ["a camellia falls", "and spills out", "yesterday's rain"], poet: "Buson")),
        Sekki(kanji: "立夏", romaji: "Rikka", english: "summer begins",
              haiku: Haiku(romaji: ["furuike ya", "kawazu tobikomu", "mizu no oto"],
                           english: ["the old pond —", "a frog jumps in,", "the sound of water"], poet: "Bashō")),
        Sekki(kanji: "小満", romaji: "Shōman", english: "small fullness",
              haiku: Haiku(romaji: ["suzume no ko", "soko noke soko noke", "o-uma ga tōru"],
                           english: ["little sparrows,", "out of the way, out of the way,", "a horse is coming"], poet: "Issa")),
        Sekki(kanji: "芒種", romaji: "Bōshu", english: "seeds with awns",
              haiku: Haiku(romaji: ["samidare ya", "taiga o mae ni", "ie niken"],
                           english: ["the early summer rains —", "facing the swollen river,", "two houses"], poet: "Buson")),
        Sekki(kanji: "夏至", romaji: "Geshi", english: "summer solstice",
              haiku: Haiku(romaji: ["natsukusa ya", "tsuwamonodomo ga", "yume no ato"],
                           english: ["summer grasses —", "all that is left", "of warriors' dreams"], poet: "Bashō")),
        Sekki(kanji: "小暑", romaji: "Shōsho", english: "small heat",
              haiku: Haiku(romaji: ["kumo no mine", "ikutsu kuzurete", "tsuki no yama"],
                           english: ["peaks of cloud", "have crumbled, one by one —", "the moonlit mountain"], poet: "Bashō")),
        Sekki(kanji: "大暑", romaji: "Taisho", english: "great heat",
              haiku: Haiku(romaji: ["shizukasa ya", "iwa ni shimiiru", "semi no koe"],
                           english: ["such stillness —", "soaking into the rocks,", "the cicadas' cry"], poet: "Bashō")),
        Sekki(kanji: "立秋", romaji: "Risshū", english: "autumn begins",
              haiku: Haiku(romaji: ["araumi ya", "sado ni yokotau", "amanogawa"],
                           english: ["a rough sea —", "stretched out over Sado,", "the river of heaven"], poet: "Bashō")),
        Sekki(kanji: "処暑", romaji: "Shosho", english: "heat eases",
              haiku: Haiku(romaji: ["asagao ni", "tsurube torarete", "morai mizu"],
                           english: ["the morning glory", "has taken my well bucket —", "I borrow water"], poet: "Chiyo-ni")),
        Sekki(kanji: "白露", romaji: "Hakuro", english: "white dew",
              haiku: Haiku(romaji: ["meigetsu o", "totte kurero to", "naku ko kana"],
                           english: ["the bright full moon —", "\"get it for me!\"", "cries the child"], poet: "Issa")),
        Sekki(kanji: "秋分", romaji: "Shūbun", english: "autumn equinox",
              haiku: Haiku(romaji: ["kono michi ya", "yuku hito nashi ni", "aki no kure"],
                           english: ["along this road", "no one is walking —", "autumn evening"], poet: "Bashō")),
        Sekki(kanji: "寒露", romaji: "Kanro", english: "cold dew",
              haiku: Haiku(romaji: ["kiku no ka ya", "nara ni wa furuki", "hotoketachi"],
                           english: ["scent of chrysanthemums —", "and in Nara, the ancient", "Buddhas"], poet: "Bashō")),
        Sekki(kanji: "霜降", romaji: "Sōkō", english: "frost falls",
              haiku: Haiku(romaji: ["kaki kueba", "kane ga naru nari", "hōryūji"],
                           english: ["I bite a persimmon", "and a bell rings out —", "Hōryū-ji"], poet: "Shiki")),
        Sekki(kanji: "立冬", romaji: "Rittō", english: "winter begins",
              haiku: Haiku(romaji: ["hatsushigure", "saru mo komino o", "hoshige nari"],
                           english: ["first winter rain —", "even the monkey seems to want", "a little straw coat"], poet: "Bashō")),
        Sekki(kanji: "小雪", romaji: "Shōsetsu", english: "small snow",
              haiku: Haiku(romaji: ["tabi ni yande", "yume wa kareno o", "kakemeguru"],
                           english: ["sick on a journey,", "my dreams go wandering", "over withered fields"], poet: "Bashō")),
        Sekki(kanji: "大雪", romaji: "Taisetsu", english: "great snow",
              haiku: Haiku(romaji: ["kore ga maa", "tsui no sumika ka", "yuki goshaku"],
                           english: ["so this, then,", "is where I end my days —", "five feet of snow"], poet: "Issa")),
        Sekki(kanji: "冬至", romaji: "Tōji", english: "winter solstice",
              haiku: Haiku(romaji: ["ikutabi mo", "yuki no fukasa o", "tazunekeri"],
                           english: ["again and again", "I ask how deep", "the snow is now"], poet: "Shiki")),
        Sekki(kanji: "小寒", romaji: "Shōkan", english: "small cold",
              haiku: Haiku(romaji: ["hatsuyuki ya", "suisen no ha no", "tawamu made"],
                           english: ["first snow —", "just enough to bend", "the daffodil leaves"], poet: "Bashō")),
        Sekki(kanji: "大寒", romaji: "Daikan", english: "great cold",
              haiku: Haiku(romaji: ["shiraume ni", "akuru yo bakari to", "narinikeri"],
                           english: ["white plum blossoms —", "and now the nights", "begin to lighten"], poet: "Buson")),
    ]

    static let ko: [Ko] = [
        // 立春
        Ko(kanji: "東風解凍", romaji: "harukaze kōri o toku", english: "the east wind melts the ice", weather: .thaw, ground: .pond, plant: .plum, creature: .none, special: .crackIce),
        Ko(kanji: "黄鶯睍睆", romaji: "kōō kenkan su", english: "bush warblers sing in the hills", weather: .clear, ground: .snow, plant: .plum, creature: .warbler, special: .none),
        Ko(kanji: "魚上氷", romaji: "uo kōri o izuru", english: "fish rise from under the ice", weather: .clear, ground: .pond, plant: .bare, creature: .fish, special: .ice),
        // 雨水
        Ko(kanji: "土脉潤起", romaji: "tsuchi no shō uruoi okoru", english: "rain softens the soil", weather: .drizzle, ground: .earth, plant: .bare, creature: .none, special: .none),
        Ko(kanji: "霞始靆", romaji: "kasumi hajimete tanabiku", english: "spring mist begins to trail", weather: .mist, ground: .field, plant: .willow, creature: .none, special: .none),
        Ko(kanji: "草木萌動", romaji: "sōmoku mebae izuru", english: "grass sprouts, trees bud", weather: .clear, ground: .grass, plant: .willow, creature: .none, special: .none),
        // 啓蟄
        Ko(kanji: "蟄虫啓戸", romaji: "sugomori mushito o hiraku", english: "hibernating insects come out", weather: .clear, ground: .earth, plant: .none, creature: .insects, special: .none),
        Ko(kanji: "桃始笑", romaji: "momo hajimete saku", english: "first peach blossoms", weather: .clear, ground: .grass, plant: .peach, creature: .none, special: .none),
        Ko(kanji: "菜虫化蝶", romaji: "namushi chō to naru", english: "caterpillars become butterflies", weather: .clear, ground: .field, plant: .none, creature: .butterflies, special: .none),
        // 春分
        Ko(kanji: "雀始巣", romaji: "suzume hajimete sukū", english: "sparrows begin to nest", weather: .clear, ground: .grass, plant: .bare, creature: .sparrows, special: .none),
        Ko(kanji: "櫻始開", romaji: "sakura hajimete saku", english: "first cherry blossoms", weather: .clear, ground: .grass, plant: .cherry, creature: .none, special: .none),
        Ko(kanji: "雷乃発声", romaji: "kaminari sunawachi koe o hassu", english: "far-off thunder speaks", weather: .rain, ground: .grass, plant: .cherry, creature: .none, special: .lightningFar),
        // 清明
        Ko(kanji: "玄鳥至", romaji: "tsubame kitaru", english: "swallows return", weather: .clear, ground: .paddy, plant: .none, creature: .swallows, special: .none),
        Ko(kanji: "鴻雁北", romaji: "kōgan kaeru", english: "wild geese fly north", weather: .clear, ground: .field, plant: .none, creature: .geese, special: .none),
        Ko(kanji: "虹始見", romaji: "niji hajimete arawaru", english: "the first rainbows", weather: .drizzle, ground: .grass, plant: .none, creature: .none, special: .rainbow),
        // 穀雨
        Ko(kanji: "葭始生", romaji: "ashi hajimete shōzu", english: "the first reeds sprout", weather: .clear, ground: .pond, plant: .reeds, creature: .none, special: .none),
        Ko(kanji: "霜止出苗", romaji: "shimo yamite nae izuru", english: "frost ends, rice seedlings grow", weather: .clear, ground: .paddy, plant: .none, creature: .none, special: .none),
        Ko(kanji: "牡丹華", romaji: "botan hana saku", english: "peonies bloom", weather: .clear, ground: .grass, plant: .peony, creature: .none, special: .none),
        // 立夏
        Ko(kanji: "蛙始鳴", romaji: "kawazu hajimete naku", english: "frogs begin to sing", weather: .clear, ground: .pond, plant: .reeds, creature: .frogs, special: .none),
        Ko(kanji: "蚯蚓出", romaji: "mimizu izuru", english: "worms come up", weather: .drizzle, ground: .earth, plant: .none, creature: .worms, special: .none),
        Ko(kanji: "竹笋生", romaji: "takenoko shōzu", english: "bamboo shoots sprout", weather: .clear, ground: .grass, plant: .bamboo, creature: .none, special: .none),
        // 小満
        Ko(kanji: "蚕起食桑", romaji: "kaiko okite kuwa o hamu", english: "silkworms wake and eat mulberry", weather: .clear, ground: .grass, plant: .mulberry, creature: .silkworms, special: .none),
        Ko(kanji: "紅花栄", romaji: "benibana sakau", english: "safflowers flourish", weather: .clear, ground: .field, plant: .safflower, creature: .none, special: .none),
        Ko(kanji: "麦秋至", romaji: "mugi no toki itaru", english: "the wheat is ripe", weather: .clear, ground: .wheat, plant: .none, creature: .none, special: .none),
        // 芒種
        Ko(kanji: "蟷螂生", romaji: "kamakiri shōzu", english: "praying mantises hatch", weather: .clear, ground: .grass, plant: .none, creature: .mantis, special: .none),
        Ko(kanji: "腐草為螢", romaji: "kusaretaru kusa hotaru to naru", english: "rotting grass turns to fireflies", weather: .clear, ground: .river, plant: .reeds, creature: .fireflies, special: .none),
        Ko(kanji: "梅子黄", romaji: "ume no mi kibamu", english: "plums turn yellow", weather: .rain, ground: .grass, plant: .none, creature: .none, special: .none),
        // 夏至
        Ko(kanji: "乃東枯", romaji: "natsukarekusa karuru", english: "self-heal withers", weather: .haze, ground: .grass, plant: .none, creature: .none, special: .none),
        Ko(kanji: "菖蒲華", romaji: "ayame hana saku", english: "irises bloom", weather: .drizzle, ground: .pond, plant: .iris, creature: .none, special: .none),
        Ko(kanji: "半夏生", romaji: "hange shōzu", english: "crow-dipper sprouts", weather: .rain, ground: .paddy, plant: .none, creature: .none, special: .none),
        // 小暑
        Ko(kanji: "温風至", romaji: "atsukaze itaru", english: "warm winds blow", weather: .wind, ground: .paddy, plant: .none, creature: .none, special: .sunHigh),
        Ko(kanji: "蓮始開", romaji: "hasu hajimete hiraku", english: "the first lotus opens", weather: .clear, ground: .pond, plant: .lotus, creature: .none, special: .none),
        Ko(kanji: "鷹乃学習", romaji: "taka sunawachi waza o narau", english: "young hawks learn to fly", weather: .clear, ground: .field, plant: .none, creature: .hawk, special: .none),
        // 大暑
        Ko(kanji: "桐始結花", romaji: "kiri hajimete hana o musubu", english: "paulownia sets its seeds", weather: .haze, ground: .grass, plant: .paulownia, creature: .none, special: .sunHigh),
        Ko(kanji: "土潤溽暑", romaji: "tsuchi uruōte mushi atsushi", english: "damp earth, heavy heat", weather: .haze, ground: .paddy, plant: .none, creature: .cicadas, special: .sunHigh),
        Ko(kanji: "大雨時行", romaji: "taiu tokidoki furu", english: "great rains come and go", weather: .storm, ground: .paddy, plant: .none, creature: .none, special: .thunder),
        // 立秋
        Ko(kanji: "涼風至", romaji: "suzukaze itaru", english: "cool winds blow", weather: .wind, ground: .grass, plant: .none, creature: .none, special: .none),
        Ko(kanji: "寒蝉鳴", romaji: "higurashi naku", english: "evening cicadas sing", weather: .clear, ground: .grass, plant: .none, creature: .cicadas, special: .none),
        Ko(kanji: "蒙霧升降", romaji: "fukaki kiri matō", english: "thick fog hangs low", weather: .fog, ground: .paddy, plant: .none, creature: .none, special: .none),
        // 処暑
        Ko(kanji: "綿柎開", romaji: "wata no hana shibe hiraku", english: "cotton bolls open", weather: .clear, ground: .field, plant: .cotton, creature: .none, special: .none),
        Ko(kanji: "天地始粛", romaji: "tenchi hajimete samushi", english: "the heat at last subsides", weather: .clear, ground: .grass, plant: .none, creature: .none, special: .none),
        Ko(kanji: "禾乃登", romaji: "kokumono sunawachi minoru", english: "the rice ripens", weather: .clear, ground: .paddy, plant: .ripeRice, creature: .none, special: .none),
        // 白露
        Ko(kanji: "草露白", romaji: "kusa no tsuyu shiroshi", english: "dew lies white on the grass", weather: .clear, ground: .grass, plant: .none, creature: .none, special: .dew),
        Ko(kanji: "鶺鴒鳴", romaji: "sekirei naku", english: "wagtails sing", weather: .clear, ground: .river, plant: .none, creature: .wagtails, special: .none),
        Ko(kanji: "玄鳥去", romaji: "tsubame saru", english: "swallows leave", weather: .clear, ground: .paddy, plant: .ripeRice, creature: .swallowsLeaving, special: .none),
        // 秋分
        Ko(kanji: "雷乃収声", romaji: "kaminari sunawachi koe o osamu", english: "thunder falls silent", weather: .clear, ground: .field, plant: .none, creature: .none, special: .none),
        Ko(kanji: "蟄虫坏戸", romaji: "mushi kakurete to o fusagu", english: "insects close their doors", weather: .clear, ground: .earth, plant: .none, creature: .none, special: .none),
        Ko(kanji: "水始涸", romaji: "mizu hajimete karuru", english: "the fields are drained", weather: .clear, ground: .wheat, plant: .none, creature: .none, special: .none),
        // 寒露
        Ko(kanji: "鴻雁来", romaji: "kōgan kitaru", english: "wild geese return", weather: .clear, ground: .field, plant: .none, creature: .geese, special: .none),
        Ko(kanji: "菊花開", romaji: "kiku no hana hiraku", english: "chrysanthemums bloom", weather: .clear, ground: .grass, plant: .chrysanthemum, creature: .none, special: .none),
        Ko(kanji: "蟋蟀在戸", romaji: "kirigirisu to ni ari", english: "crickets at the door", weather: .clear, ground: .grass, plant: .none, creature: .crickets, special: .none),
        // 霜降
        Ko(kanji: "霜始降", romaji: "shimo hajimete furu", english: "the first frost", weather: .clear, ground: .frost, plant: .maple, creature: .none, special: .none),
        Ko(kanji: "霎時施", romaji: "kosame tokidoki furu", english: "light rains now and then", weather: .drizzle, ground: .grass, plant: .maple, creature: .none, special: .none),
        Ko(kanji: "楓蔦黄", romaji: "momiji tsuta kibamu", english: "maple and ivy turn", weather: .wind, ground: .grass, plant: .maple, creature: .none, special: .none),
        // 立冬
        Ko(kanji: "山茶始開", romaji: "tsubaki hajimete hiraku", english: "camellias begin to open", weather: .clear, ground: .grass, plant: .camellia, creature: .none, special: .none),
        Ko(kanji: "地始凍", romaji: "chi hajimete kōru", english: "the ground begins to freeze", weather: .clear, ground: .frost, plant: .bare, creature: .none, special: .none),
        Ko(kanji: "金盞香", romaji: "kinsenka saku", english: "daffodils bloom", weather: .clear, ground: .frost, plant: .daffodil, creature: .none, special: .none),
        // 小雪
        Ko(kanji: "虹蔵不見", romaji: "niji kakurete miezu", english: "rainbows hide away", weather: .fog, ground: .field, plant: .bare, creature: .none, special: .none),
        Ko(kanji: "朔風払葉", romaji: "kitakaze konoha o harau", english: "the north wind strips the leaves", weather: .wind, ground: .field, plant: .maple, creature: .none, special: .none),
        Ko(kanji: "橘始黄", romaji: "tachibana hajimete kibamu", english: "tachibana oranges turn yellow", weather: .clear, ground: .frost, plant: .citrus, creature: .none, special: .none),
        // 大雪
        Ko(kanji: "閉塞成冬", romaji: "sora samuku fuyu to naru", english: "the sky closes, winter comes", weather: .snow, ground: .snow, plant: .bare, creature: .none, special: .none),
        Ko(kanji: "熊蟄穴", romaji: "kuma ana ni komoru", english: "bears go into their dens", weather: .snow, ground: .snow, plant: .bare, creature: .bear, special: .none),
        Ko(kanji: "鱖魚群", romaji: "sake no uo muragaru", english: "salmon crowd the rivers", weather: .clear, ground: .river, plant: .bare, creature: .salmon, special: .none),
        // 冬至
        Ko(kanji: "乃東生", romaji: "natsukarekusa shōzu", english: "self-heal sprouts", weather: .snow, ground: .snow, plant: .none, creature: .none, special: .none),
        Ko(kanji: "麋角解", romaji: "sawashika no tsuno otsuru", english: "deer shed their antlers", weather: .clear, ground: .snow, plant: .bare, creature: .deer, special: .none),
        Ko(kanji: "雪下出麦", romaji: "yuki watarite mugi nobiru", english: "wheat sprouts under the snow", weather: .snow, ground: .snow, plant: .none, creature: .none, special: .none),
        // 小寒
        Ko(kanji: "芹乃栄", romaji: "seri sunawachi sakau", english: "water parsley flourishes", weather: .clear, ground: .river, plant: .parsley, creature: .none, special: .none),
        Ko(kanji: "水泉動", romaji: "shimizu atataka o fukumu", english: "hidden springs stir", weather: .clear, ground: .river, plant: .bare, creature: .none, special: .ice),
        Ko(kanji: "雉始雊", romaji: "kiji hajimete naku", english: "pheasants begin to call", weather: .clear, ground: .snow, plant: .bare, creature: .pheasant, special: .none),
        // 大寒
        Ko(kanji: "款冬華", romaji: "fuki no hana saku", english: "butterbur buds", weather: .snow, ground: .snow, plant: .butterbur, creature: .none, special: .none),
        Ko(kanji: "水沢腹堅", romaji: "sawamizu kōri tsumeru", english: "ice thickens on the streams", weather: .clear, ground: .pond, plant: .bare, creature: .none, special: .ice),
        Ko(kanji: "鶏始乳", romaji: "niwatori hajimete toya ni tsuku", english: "hens begin to lay", weather: .clear, ground: .snow, plant: .plum, creature: .hen, special: .none),
    ]

    // ------------------------------------------------------------ the Sun's ecliptic longitude

    static func dayNumber(_ date: Date) -> Double { date.timeIntervalSince1970 / 86400 + 2440587.5 - 2451543.5 }

    static func sunLongitude(_ date: Date) -> Double {
        let d = dayNumber(date)
        let w = 282.9404 + 4.70935e-5 * d, e = 0.016709 - 1.151e-9 * d
        let m = (356.0470 + 0.9856002585 * d).truncatingRemainder(dividingBy: 360)
        let r = m * .pi / 180
        let ecc = r + e * sin(r) * (1 + e * cos(r))
        let xv = cos(ecc) - e, yv = sqrt(1 - e * e) * sin(ecc)
        var lon = atan2(yv, xv) * 180 / .pi + w
        lon = lon.truncatingRemainder(dividingBy: 360); if lon < 0 { lon += 360 }
        return lon
    }

    // Which kō (0–71) a moment falls in.
    static func index(_ date: Date) -> Int {
        var a = sunLongitude(date) - 315; a = a.truncatingRemainder(dividingBy: 360); if a < 0 { a += 360 }
        return min(71, Int(a / 5))
    }

    // When kō `k` begins, searching back from `date` (it began within the last ~6 days if it's current).
    static func start(of k: Int, near date: Date) -> Date {
        var lo = date.addingTimeInterval(-8 * 86400), hi = date.addingTimeInterval(8 * 86400)
        // Find a bracket where the index changes into k.
        var t = lo
        while t < hi { if index(t) == k { break }; t += 3600 }
        hi = t; lo = t.addingTimeInterval(-3600)
        for _ in 0..<30 { let mid = lo.addingTimeInterval(hi.timeIntervalSince(lo) / 2); if index(mid) == k { hi = mid } else { lo = mid } }
        return hi
    }

    static func now(_ date: Date) -> (k: Int, start: Date, next: Date) {
        let k = index(date)
        let begin = start(of: k, near: date)
        let next = start(of: (k + 1) % 72, near: begin.addingTimeInterval(5 * 86400))
        return (k, begin, next)
    }
}
