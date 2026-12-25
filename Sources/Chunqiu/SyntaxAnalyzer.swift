import AppKit
import Foundation
import NaturalLanguage

enum TokenCategory: String, CaseIterable, Identifiable, Sendable {
    case adjective
    case adverb
    case conjunction
    case qualifier
    case clutter
    case fact
    case verb
    case noun
    case customWatch

    var id: String { rawValue }

    var label: String {
        switch self {
        case .adjective: return "形容词"
        case .adverb: return "副词"
        case .conjunction: return "逻辑连词"
        case .qualifier: return "范围限定"
        case .clutter: return "赘语"
        case .fact: return "硬事实"
        case .verb: return "动词"
        case .noun: return "名词"
        case .customWatch: return "警戒词"
        }
    }

    var shortHint: String {
        switch self {
        case .adjective: return "主观褒贬与情绪修饰（已过滤客观度量词）"
        case .adverb: return "程度渲染与语气强化"
        case .conjunction: return "转折、因果、递进与让步"
        case .qualifier: return "范围偷换与模糊量化"
        case .clutter: return "津瑟式注水垫词与官僚弱动词（建议删改）"
        case .fact: return "数字、时间、引号原话与人名/机构名"
        case .verb: return "动作骨架"
        case .noun: return "事实实体"
        case .customWatch: return "自定义口癖或套话"
        }
    }

    var nsColor: NSColor {
        switch self {
        case .adjective:
            return NSColor(name: nil) { appearance in
                appearance.bestMatch(from: [.darkAqua, .aqua]) == .darkAqua
                    ? NSColor(calibratedRed: 0.92, green: 0.66, blue: 0.36, alpha: 1.0)
                    : NSColor(calibratedRed: 0.72, green: 0.39, blue: 0.08, alpha: 1.0)
            }
        case .adverb:
            return NSColor(name: nil) { appearance in
                appearance.bestMatch(from: [.darkAqua, .aqua]) == .darkAqua
                    ? NSColor(calibratedRed: 0.74, green: 0.58, blue: 0.90, alpha: 1.0)
                    : NSColor(calibratedRed: 0.47, green: 0.27, blue: 0.66, alpha: 1.0)
            }
        case .conjunction:
            return NSColor(name: nil) { appearance in
                appearance.bestMatch(from: [.darkAqua, .aqua]) == .darkAqua
                    ? NSColor(calibratedRed: 0.96, green: 0.44, blue: 0.42, alpha: 1.0)
                    : NSColor(calibratedRed: 0.75, green: 0.16, blue: 0.18, alpha: 1.0)
            }
        case .qualifier:
            return NSColor(name: nil) { appearance in
                appearance.bestMatch(from: [.darkAqua, .aqua]) == .darkAqua
                    ? NSColor(calibratedRed: 0.32, green: 0.78, blue: 0.72, alpha: 1.0)
                    : NSColor(calibratedRed: 0.08, green: 0.48, blue: 0.45, alpha: 1.0)
            }
        case .clutter:
            return NSColor(name: nil) { appearance in
                appearance.bestMatch(from: [.darkAqua, .aqua]) == .darkAqua
                    ? NSColor(calibratedRed: 0.72, green: 0.64, blue: 0.54, alpha: 0.85)
                    : NSColor(calibratedRed: 0.56, green: 0.46, blue: 0.36, alpha: 0.90)
            }
        case .fact:
            return NSColor(name: nil) { appearance in
                appearance.bestMatch(from: [.darkAqua, .aqua]) == .darkAqua
                    ? NSColor(calibratedRed: 0.42, green: 0.76, blue: 0.98, alpha: 1.0)
                    : NSColor(calibratedRed: 0.07, green: 0.38, blue: 0.72, alpha: 1.0)
            }
        case .verb:
            return NSColor(name: nil) { appearance in
                appearance.bestMatch(from: [.darkAqua, .aqua]) == .darkAqua
                    ? NSColor(calibratedRed: 0.48, green: 0.70, blue: 0.94, alpha: 1.0)
                    : NSColor(calibratedRed: 0.16, green: 0.42, blue: 0.68, alpha: 1.0)
            }
        case .noun:
            return NSColor(name: nil) { appearance in
                appearance.bestMatch(from: [.darkAqua, .aqua]) == .darkAqua
                    ? NSColor(calibratedRed: 0.70, green: 0.78, blue: 0.86, alpha: 1.0)
                    : NSColor(calibratedRed: 0.22, green: 0.30, blue: 0.38, alpha: 1.0)
            }
        case .customWatch:
            return NSColor(name: nil) { appearance in
                appearance.bestMatch(from: [.darkAqua, .aqua]) == .darkAqua
                    ? NSColor(calibratedRed: 0.96, green: 0.38, blue: 0.56, alpha: 1.0)
                    : NSColor(calibratedRed: 0.76, green: 0.10, blue: 0.36, alpha: 1.0)
            }
        }
    }

    var highlightBackground: NSColor? {
        switch self {
        case .conjunction:
            return NSColor(name: nil) { appearance in
                appearance.bestMatch(from: [.darkAqua, .aqua]) == .darkAqua
                    ? NSColor(calibratedRed: 0.96, green: 0.32, blue: 0.32, alpha: 0.14)
                    : NSColor(calibratedRed: 0.82, green: 0.16, blue: 0.18, alpha: 0.08)
            }
        case .fact:
            return NSColor(name: nil) { appearance in
                appearance.bestMatch(from: [.darkAqua, .aqua]) == .darkAqua
                    ? NSColor(calibratedRed: 0.32, green: 0.68, blue: 0.96, alpha: 0.14)
                    : NSColor(calibratedRed: 0.08, green: 0.44, blue: 0.80, alpha: 0.08)
            }
        case .customWatch:
            return NSColor(name: nil) { appearance in
                appearance.bestMatch(from: [.darkAqua, .aqua]) == .darkAqua
                    ? NSColor(calibratedRed: 0.96, green: 0.30, blue: 0.52, alpha: 0.16)
                    : NSColor(calibratedRed: 0.82, green: 0.12, blue: 0.38, alpha: 0.10)
            }
        default:
            return nil
        }
    }
}

enum HighlightPreset: String, CaseIterable, Identifiable, Sendable {
    case chunqiu
    case skeleton
    case logicOnly
    case factsOnly
    case plain

    var id: String { rawValue }

    var label: String {
        switch self {
        case .chunqiu: return "春秋"
        case .skeleton: return "骨架"
        case .logicOnly: return "逻辑"
        case .factsOnly: return "事实"
        case .plain: return "纯净"
        }
    }

    var description: String {
        switch self {
        case .chunqiu: return "高亮情绪形容词、副词、逻辑连词、范围限定与赘语删除线"
        case .skeleton: return "大幅淡化形容词、副词与赘语，只看主谓宾硬事实"
        case .logicOnly: return "全文淡化，仅醒目标出逻辑转折、因果、范围限定与反问句"
        case .factsOnly: return "全文淡化，仅显影数字、时间、引号原话与人名/机构名"
        case .plain: return "关闭所有高亮，回归无干扰写作"
        }
    }

    var defaultCategories: Set<TokenCategory> {
        switch self {
        case .chunqiu:
            return [.adjective, .adverb, .conjunction, .qualifier, .clutter, .customWatch]
        case .skeleton:
            return [.noun, .verb, .conjunction, .clutter]
        case .logicOnly:
            return [.conjunction, .qualifier, .customWatch]
        case .factsOnly:
            return [.fact]
        case .plain:
            return []
        }
    }
}

struct AnalyzedToken: Sendable {
    let range: NSRange
    let category: TokenCategory
    let text: String
}

struct WordFrequency: Identifiable, Sendable {
    let word: String
    let count: Int
    let ranges: [NSRange]
    var id: String { word }
}

enum LogicChainKind: String, CaseIterable, Identifiable, Sendable {
    case rhetoricalQuestion
    case logicPivot
    case longSentence

    var id: String { rawValue }

    var badge: String {
        switch self {
        case .rhetoricalQuestion: return "反问"
        case .logicPivot: return "转折/因果"
        case .longSentence: return "长句"
        }
    }
}

struct LogicChainItem: Identifiable, Sendable {
    let id: Int
    let kind: LogicChainKind
    let sentence: String
    let triggerWord: String
    let range: NSRange
}

struct AnalysisStats: Sendable {
    let totalChars: Int
    let totalTokens: Int
    let sentenceCount: Int
    let counts: [TokenCategory: Int]
    let rhetoricalCount: Int
    let longSentenceCount: Int
    let topAdjectives: [WordFrequency]
    let topConjunctions: [WordFrequency]
    let topQualifiers: [WordFrequency]
    let topClutters: [WordFrequency]

    static let empty = AnalysisStats(
        totalChars: 0,
        totalTokens: 0,
        sentenceCount: 0,
        counts: [:],
        rhetoricalCount: 0,
        longSentenceCount: 0,
        topAdjectives: [],
        topConjunctions: [],
        topQualifiers: [],
        topClutters: []
    )

    func count(for category: TokenCategory) -> Int {
        counts[category] ?? 0
    }

    var modifierRatio: Double {
        guard totalTokens > 0 else { return 0 }
        let modCount = count(for: .adjective) + count(for: .adverb)
        return Double(modCount) / Double(totalTokens)
    }

    var factDensityPerThousand: Int {
        guard totalChars > 0 else { return 0 }
        return Int((Double(count(for: .fact)) / Double(totalChars) * 1000.0).rounded())
    }
}

struct AnalysisResult: Sendable {
    let revision: UUID = UUID()
    let tokens: [AnalyzedToken]
    let rhetoricalRanges: [NSRange]
    let logicChain: [LogicChainItem]
    let frontmatterRange: NSRange?
    let stats: AnalysisStats

    static let empty = AnalysisResult(
        tokens: [],
        rhetoricalRanges: [],
        logicChain: [],
        frontmatterRange: nil,
        stats: .empty
    )
}

enum SyntaxAnalyzer {
    // 排除纯并列连接词（不制造逻辑转折/因果，避免红字噪音）
    static let ignoredConjunctionWords: Set<String> = [
        "和", "与", "及", "以及", "或", "或者", "跟", "同", "并", "乃至",
        "and", "or", "nor"
    ]

    // 排除纯客观/度量型中性形容词，保留真正带情绪与主观定性的形容词
    static let neutralAdjectiveWords: Set<String> = [
        "大", "小", "高", "低", "多", "少", "长", "短", "新", "旧", "老", "早", "晚",
        "远", "近", "快", "慢", "重", "轻", "深", "浅", "厚", "薄", "宽", "窄", "强", "弱",
        "全", "整", "整个", "单", "双", "总", "正", "反", "真", "假", "对", "错",
        "正常", "普通", "一般", "常见", "常见", "一样", "同样", "相同", "不同", "类似",
        "主要", "基本", "实际", "具体", "相关", "其他", "各自", "原有", "现有", "目前",
        "本地", "国内", "国外", "全国", "地方", "短期", "长期", "日常", "正式", "免费",
        "合法", "合理", "正当", "明显", "直接", "间接", "单独", "共同", "集体", "个人",
        "big", "small", "high", "low", "new", "old", "long", "short", "same", "other", "different", "main"
    ]

    // 精选中文+英文逻辑连词（转折、因果、让步、条件、递进、总结）
    static let logicConjunctionWords: Set<String> = [
        // 转折
        "但是", "但", "然而", "不过", "却", "可是", "反而", "反过来", "反之", "相反", "而是", "并非",
        "其实", "实际上", "事实上", "偏偏", "唯独", "只是", "只不过", "话虽如此", "尽管如此",
        "虽然", "虽说", "尽管", "纵然", "哪怕", "即使", "就算", "无论", "不管", "不论",
        // 因果
        "因为", "由于", "因此", "因而", "所以", "从而", "以至于", "以致", "致使", "导致", "使得",
        "可见", "既然", "正因如此", "正因此", "究其原因", "之所以", "是因为",
        // 条件与假设
        "如果", "假如", "假若", "倘若", "要是", "一旦", "只要", "只有", "除非", "否则", "不然", "要不然",
        // 递进与总结
        "而且", "并且", "不仅", "不但", "甚至", "况且", "何况", "更何况", "更重要的是", "尤其", "特别是",
        "此外", "另外", "再者", "另一方面", "也就是说", "综上所述", "相比之下", "由此可见",
        // English
        "but", "however", "yet", "although", "though", "whereas", "nevertheless", "nonetheless",
        "because", "therefore", "thus", "hence", "consequently", "since", "so", "unless", "despite",
        "instead", "moreover", "furthermore", "indeed", "actually", "meanwhile", "otherwise", "while"
    ]

    // 强转折/因果词（用于抽取右侧「逻辑链」骨架句）
    static let strongLogicTriggers: [String] = [
        "正因如此", "正因此", "由此可见", "综上所述", "也就是说", "之所以", "是因为",
        "但是", "然而", "不过", "反而", "而是", "并非", "因此", "因而", "所以", "从而",
        "导致", "致使", "可见", "既然", "除非", "否则", "尽管", "虽然", "哪怕", "即使",
        "但", "却", "however", "therefore", "thus", "consequently", "because", "although", "but"
    ]

    // 精选范围限定与模糊量化词（抓“悄悄放大或缩小讨论范围”）
    static let qualifierWords: Set<String> = [
        "几乎", "大多", "大多数", "多数", "少数", "极少数", "少部分", "部分", "一部分", "某些", "某种",
        "许多", "很多", "不少", "大量", "海量", "普遍", "广泛", "所有", "一切", "全部", "全体", "每个",
        "往往", "常常", "经常", "通常", "大概率", "很大程度上",
        "完全", "绝对", "必然", "必定", "肯定", "显然", "唯一", "纯粹", "彻底", "根本", "压根",
        "从来", "向来", "一向", "永远", "绝不", "大致", "大约", "大概", "据说", "所谓", "本质上",
        "青年", "年轻人", "中年", "老年人", "精英", "底层", "普通人", "绝大多数", "局部",
        "almost", "mostly", "many", "most", "some", "few", "several", "certain", "often", "usually",
        "generally", "always", "never", "all", "every", "completely", "totally", "absolutely",
        "obviously", "clearly", "merely", "only", "simply", "essentially", "basically", "arguably",
        "supposedly", "largely", "rarely", "typically"
    ]

    // 威廉·津瑟《写作法宝》式中文「赘语 / 注水垫词」词表
    static let clutterPhrases: [String] = [
        "在某种程度上来说", "某种程度上来说", "在一定程度上来说", "在某种意义上来说",
        "从某种角度来说", "从某种角度来看", "不可否认的是", "毋庸置疑的是", "毫无疑问的是",
        "值得一提的是", "需要指出的是", "需要注意的是", "令人惊讶的是", "不可思议的是",
        "某种程度上", "一定程度上", "某种意义上", "很大程度上", "从某种角度看",
        "归根结底", "总而言之", "换句话说", "简而言之", "换言之", "一般来说", "通常情况下",
        "不得不说", "不可否认", "毫无疑问", "毋庸置疑", "众所周知", "显而易见", "其实说白了",
        "说白了", "说实话", "老实说", "坦白讲", "坦白说", "平心而论", "实事求是地说",
        "基本上来说", "本质上来说", "相对而言", "总体而言", "总体来说",
        "in order to", "the fact that", "needless to say", "it goes without saying", "at the end of the day"
    ].sorted { $0.count > $1.count }

    // 官僚体弱动词正则（津瑟痛批：用弱动词 + 抽象名词替代强动词）
    static let weakVerbRegex = try! NSRegularExpression(
        pattern: "(?:进行|做出|作出|予以|加以|开展|实施|采取|产生|造成)(?:了|过|着)?[\\p{Han}]{2}",
        options: []
    )

    // 硬事实正则：数字/百分比/金额/年份日期/直接引语/书名法规
    static let factRegex = try! NSRegularExpression(
        pattern: "(?:\\d{4}年(?:\\d{1,2}月(?:\\d{1,2}日)?)?|[+-]?\\d+(?:\\.\\d+)?(?:%|万元|亿元|万亿|千亿|百亿|十亿|万|亿|元|美元|倍|家|个|人|次|年|个月|天|小时|杯|岁)|“[^”\\n]{2,32}”|「[^」\\n]{2,32}」|《[^》\\n]{2,28}》)",
        options: []
    )

    // 反问句触发词
    static let rhetoricalMarkers: [String] = [
        "难道", "岂不", "岂能", "何必", "何苦", "何其", "何在", "怎能", "怎么可能", "怎么会",
        "哪有", "哪来", "哪里", "不是吗", "不就是", "可能吗", "配得上", "担得起", "忘了吗",
        "还有法律吗", "真以为", "吗？", "吗?", "呢？", "呢?"
    ]

    static let multiCharConjunctions: [String] = logicConjunctionWords
        .filter { $0.count >= 3 && !$0.allSatisfy(\.isASCII) }
        .sorted { $0.count > $1.count }

    static let multiCharQualifiers: [String] = qualifierWords
        .filter { $0.count >= 3 && !$0.allSatisfy(\.isASCII) }
        .sorted { $0.count > $1.count }

    static func analyze(text: String, customWatchWords: [String]) -> AnalysisResult {
        guard !text.isEmpty else { return .empty }

        let nsText = text as NSString
        let frontmatterRange = detectFrontmatterRange(in: text, nsText: nsText)
        let bodyStartUTF16 = frontmatterRange.map { $0.location + $0.length } ?? 0

        guard bodyStartUTF16 < nsText.length,
              let bodyStartIndex = Range(NSRange(location: bodyStartUTF16, length: 0), in: text)?.lowerBound
        else {
            return AnalysisResult(
                tokens: [],
                rhetoricalRanges: [],
                logicChain: [],
                frontmatterRange: frontmatterRange,
                stats: .empty
            )
        }

        let bodyRange = bodyStartIndex..<text.endIndex
        let bodyNSRange = NSRange(location: bodyStartUTF16, length: nsText.length - bodyStartUTF16)
        let bodyString = String(text[bodyRange])

        // 1. 先扫描「硬事实」层（独立用于事实显影模式，不与词性高亮互斥）
        var factTokens: [AnalyzedToken] = []
        for match in factRegex.matches(in: text, options: [], range: bodyNSRange) {
            let r = match.range
            factTokens.append(AnalyzedToken(range: r, category: .fact, text: nsText.substring(with: r)))
        }

        // 用 NLTagger(.nameType) 补充人名、地名、机构名作为硬事实
        let nerTagger = NLTagger(tagSchemes: [.nameType])
        nerTagger.string = text
        nerTagger.enumerateTags(
            in: bodyRange,
            unit: .word,
            scheme: .nameType,
            options: [.omitPunctuation, .omitWhitespace, .joinNames]
        ) { tag, range in
            guard let tag, (tag == .personalName || tag == .placeName || tag == .organizationName) else {
                return true
            }
            let r = NSRange(range, in: text)
            let w = String(text[range])
            guard w.count >= 2 else { return true }
            if !factTokens.contains(where: { NSIntersectionRange($0.range, r).length > 0 }) {
                factTokens.append(AnalyzedToken(range: r, category: .fact, text: w))
            }
            return true
        }

        // 2. 高优先级短语扫描（自定义警戒词 > 津瑟赘语/官僚弱动词 > 多字逻辑连词 > 多字范围限定词）
        var overrideRanges: [(NSRange, TokenCategory, String)] = []

        let cleanedCustom = customWatchWords
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { !$0.isEmpty }
            .sorted { $0.count > $1.count }

        for word in cleanedCustom {
            for r in findAllOccurrences(of: word, in: nsText, startUTF16: bodyStartUTF16) {
                overrideRanges.append((r, .customWatch, nsText.substring(with: r)))
            }
        }

        for phrase in clutterPhrases {
            for r in findAllOccurrences(of: phrase, in: nsText, startUTF16: bodyStartUTF16) {
                overrideRanges.append((r, .clutter, nsText.substring(with: r)))
            }
        }

        for match in weakVerbRegex.matches(in: text, options: [], range: bodyNSRange) {
            let r = match.range
            overrideRanges.append((r, .clutter, nsText.substring(with: r)))
        }

        for phrase in multiCharConjunctions {
            for r in findAllOccurrences(of: phrase, in: nsText, startUTF16: bodyStartUTF16) {
                overrideRanges.append((r, .conjunction, nsText.substring(with: r)))
            }
        }

        for phrase in multiCharQualifiers {
            for r in findAllOccurrences(of: phrase, in: nsText, startUTF16: bodyStartUTF16) {
                overrideRanges.append((r, .qualifier, nsText.substring(with: r)))
            }
        }

        var acceptedOverrides: [AnalyzedToken] = []
        for (range, cat, word) in overrideRanges {
            if !acceptedOverrides.contains(where: { NSIntersectionRange($0.range, range).length > 0 }) {
                acceptedOverrides.append(AnalyzedToken(range: range, category: cat, text: word))
            }
        }

        // 3. 使用 macOS 原生 NLTagger 进行中英文分词与词性标注
        let tagger = NLTagger(tagSchemes: [.lexicalClass])
        tagger.string = text

        var lexicalTokens: [AnalyzedToken] = acceptedOverrides
        var totalTokens = 0

        tagger.enumerateTags(
            in: bodyRange,
            unit: .word,
            scheme: .lexicalClass,
            options: [.omitPunctuation, .omitWhitespace]
        ) { tag, range in
            let nsRange = NSRange(range, in: text)
            let word = String(text[range])
            totalTokens += 1

            if acceptedOverrides.contains(where: { NSIntersectionRange($0.range, nsRange).length > 0 }) {
                return true
            }

            let lowered = word.lowercased()
            let category: TokenCategory?

            if logicConjunctionWords.contains(word) || logicConjunctionWords.contains(lowered) {
                category = .conjunction
            } else if qualifierWords.contains(word) || qualifierWords.contains(lowered) {
                category = .qualifier
            } else if let tag {
                switch tag {
                case .adjective:
                    category = (neutralAdjectiveWords.contains(word) || neutralAdjectiveWords.contains(lowered))
                        ? nil
                        : .adjective
                case .adverb:
                    category = .adverb
                case .conjunction:
                    category = (ignoredConjunctionWords.contains(word) || ignoredConjunctionWords.contains(lowered))
                        ? nil
                        : .conjunction
                case .verb:
                    category = .verb
                case .noun, .personalName, .placeName, .organizationName:
                    category = .noun
                default:
                    category = nil
                }
            } else {
                category = nil
            }

            if let category {
                lexicalTokens.append(AnalyzedToken(range: nsRange, category: category, text: word))
            }
            return true
        }

        var allTokens = lexicalTokens + factTokens
        allTokens.sort { $0.range.location < $1.range.location }

        // 4. 句子级分析：反问句雷达 + 逻辑转折/因果链 + 超长句预警
        let (sentenceCount, rhetoricalRanges, logicChain, longSentenceCount) = analyzeSentences(
            text: text,
            nsText: nsText,
            bodyStartUTF16: bodyStartUTF16
        )

        // 5. 聚合统计（带每个高频词的所有 NSRange，支持点击直接跳转定位！）
        var counts: [TokenCategory: Int] = [:]
        var adjRanges: [String: [NSRange]] = [:]
        var conjRanges: [String: [NSRange]] = [:]
        var qualRanges: [String: [NSRange]] = [:]
        var clutterRanges: [String: [NSRange]] = [:]

        for token in allTokens {
            counts[token.category, default: 0] += 1
            let key = token.text.allSatisfy(\.isASCII) ? token.text.lowercased() : token.text
            switch token.category {
            case .adjective:
                adjRanges[key, default: []].append(token.range)
            case .conjunction:
                conjRanges[key, default: []].append(token.range)
            case .qualifier:
                qualRanges[key, default: []].append(token.range)
            case .clutter:
                clutterRanges[key, default: []].append(token.range)
            default:
                break
            }
        }

        let totalChars = bodyString.filter { !$0.isWhitespace && !$0.isNewline }.count

        let stats = AnalysisStats(
            totalChars: totalChars,
            totalTokens: max(totalTokens, lexicalTokens.count),
            sentenceCount: sentenceCount,
            counts: counts,
            rhetoricalCount: rhetoricalRanges.count,
            longSentenceCount: longSentenceCount,
            topAdjectives: topFrequencies(from: adjRanges, limit: 8),
            topConjunctions: topFrequencies(from: conjRanges, limit: 8),
            topQualifiers: topFrequencies(from: qualRanges, limit: 8),
            topClutters: topFrequencies(from: clutterRanges, limit: 8)
        )

        return AnalysisResult(
            tokens: allTokens,
            rhetoricalRanges: rhetoricalRanges,
            logicChain: logicChain,
            frontmatterRange: frontmatterRange,
            stats: stats
        )
    }

    private static func analyzeSentences(
        text: String,
        nsText: NSString,
        bodyStartUTF16: Int
    ) -> (Int, [NSRange], [LogicChainItem], Int) {
        let endDelimiters: Set<unichar> = [
            0x3002, // 。
            0xFF01, // ！
            0xFF1F, // ？
            0x0021, // !
            0x003F, // ?
            0xFF1B, // ；
            0x003B, // ;
            0x000A  // \n
        ]

        var sentences: [(NSRange, String)] = []
        var start = bodyStartUTF16
        let len = nsText.length
        var i = bodyStartUTF16

        while i < len {
            let ch = nsText.character(at: i)
            if endDelimiters.contains(ch) {
                let segEnd = (ch == 0x000A) ? i : (i + 1)
                if segEnd > start {
                    let rawRange = NSRange(location: start, length: segEnd - start)
                    let trimmedRange = trimWhitespace(range: rawRange, in: nsText)
                    if trimmedRange.length >= 2 {
                        sentences.append((trimmedRange, nsText.substring(with: trimmedRange)))
                    }
                }
                start = i + 1
            }
            i += 1
        }
        if start < len {
            let rawRange = NSRange(location: start, length: len - start)
            let trimmedRange = trimWhitespace(range: rawRange, in: nsText)
            if trimmedRange.length >= 2 {
                sentences.append((trimmedRange, nsText.substring(with: trimmedRange)))
            }
        }

        var rhetoricalRanges: [NSRange] = []
        var chain: [LogicChainItem] = []
        var longCount = 0
        var nextID = 0

        for (range, sentence) in sentences {
            let isQuestion = sentence.hasSuffix("？") || sentence.hasSuffix("?")
            let isRhetorical = isQuestion && rhetoricalMarkers.contains { sentence.contains($0) }

            if isRhetorical {
                rhetoricalRanges.append(range)
                chain.append(LogicChainItem(
                    id: nextID,
                    kind: .rhetoricalQuestion,
                    sentence: sentence,
                    triggerWord: "反问",
                    range: range
                ))
                nextID += 1
            } else if let trigger = strongLogicTriggers.first(where: { word in
                if word.allSatisfy(\.isASCII) {
                    return sentence.lowercased().range(of: "\\b\(word)\\b", options: .regularExpression) != nil
                }
                return sentence.contains(word)
            }) {
                chain.append(LogicChainItem(
                    id: nextID,
                    kind: .logicPivot,
                    sentence: sentence,
                    triggerWord: trigger,
                    range: range
                ))
                nextID += 1
            }

            let cleanLen = sentence.filter { !$0.isWhitespace }.count
            if cleanLen >= 68 {
                longCount += 1
                chain.append(LogicChainItem(
                    id: nextID,
                    kind: .longSentence,
                    sentence: sentence,
                    triggerWord: "\(cleanLen) 字",
                    range: range
                ))
                nextID += 1
            }
        }

        return (sentences.count, rhetoricalRanges, chain, longCount)
    }

    private static func trimWhitespace(range: NSRange, in nsText: NSString) -> NSRange {
        var loc = range.location
        var end = range.location + range.length
        while loc < end {
            let c = nsText.character(at: loc)
            if c == 0x20 || c == 0x09 || c == 0x0A || c == 0x0D || c == 0x3000 {
                loc += 1
            } else {
                break
            }
        }
        while end > loc {
            let c = nsText.character(at: end - 1)
            if c == 0x20 || c == 0x09 || c == 0x0A || c == 0x0D || c == 0x3000 {
                end -= 1
            } else {
                break
            }
        }
        return NSRange(location: loc, length: end - loc)
    }

    private static func detectFrontmatterRange(in text: String, nsText: NSString) -> NSRange? {
        guard text.hasPrefix("---\n") || text.hasPrefix("---\r\n") else { return nil }
        let searchStart = text.hasPrefix("---\r\n") ? 5 : 4
        let remaining = NSRange(location: searchStart, length: nsText.length - searchStart)
        let closing = nsText.range(of: "\n---", options: [], range: remaining)
        guard closing.location != NSNotFound else { return nil }
        var end = closing.location + closing.length
        if end < nsText.length, nsText.character(at: end) == 10 {
            end += 1
        }
        return NSRange(location: 0, length: end)
    }

    private static func findAllOccurrences(of needle: String, in haystack: NSString, startUTF16: Int) -> [NSRange] {
        guard !needle.isEmpty, startUTF16 < haystack.length else { return [] }
        let isASCIIWord = needle.allSatisfy { $0.isASCII && ($0.isLetter || $0.isNumber || $0 == " ") }
        let options: NSString.CompareOptions = isASCIIWord ? [.caseInsensitive] : []
        var results: [NSRange] = []
        var searchLocation = startUTF16

        while searchLocation < haystack.length {
            let searchRange = NSRange(location: searchLocation, length: haystack.length - searchLocation)
            let found = haystack.range(of: needle, options: options, range: searchRange)
            if found.location == NSNotFound { break }

            var valid = true
            if isASCIIWord {
                if found.location > 0 {
                    let prev = haystack.character(at: found.location - 1)
                    if let scalar = UnicodeScalar(prev), CharacterSet.alphanumerics.contains(scalar) {
                        valid = false
                    }
                }
                let afterPos = found.location + found.length
                if afterPos < haystack.length {
                    let next = haystack.character(at: afterPos)
                    if let scalar = UnicodeScalar(next), CharacterSet.alphanumerics.contains(scalar) {
                        valid = false
                    }
                }
            }

            if valid {
                results.append(found)
            }
            searchLocation = found.location + max(found.length, 1)
        }
        return results
    }

    private static func topFrequencies(from map: [String: [NSRange]], limit: Int) -> [WordFrequency] {
        map.sorted { lhs, rhs in
            if lhs.value.count != rhs.value.count { return lhs.value.count > rhs.value.count }
            return lhs.key < rhs.key
        }
        .prefix(limit)
        .map { WordFrequency(word: $0.key, count: $0.value.count, ranges: $0.value) }
    }
}
