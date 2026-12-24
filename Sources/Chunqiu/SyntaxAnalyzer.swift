import AppKit
import Foundation
import NaturalLanguage

enum TokenCategory: String, CaseIterable, Identifiable, Sendable {
    case adjective
    case adverb
    case conjunction
    case qualifier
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
        case .verb: return "动词"
        case .noun: return "名词"
        case .customWatch: return "警戒词"
        }
    }

    var shortHint: String {
        switch self {
        case .adjective: return "主观褒贬与修饰"
        case .adverb: return "程度渲染与语气"
        case .conjunction: return "转折、因果、递进与让步"
        case .qualifier: return "范围偷换与模糊量化"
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
    case plain

    var id: String { rawValue }

    var label: String {
        switch self {
        case .chunqiu: return "春秋"
        case .skeleton: return "骨架"
        case .logicOnly: return "逻辑"
        case .plain: return "纯净"
        }
    }

    var description: String {
        switch self {
        case .chunqiu: return "高亮形容词、副词、逻辑连词与范围限定词，其余适度淡化"
        case .skeleton: return "大幅淡化形容词与副词，强迫只看主谓宾硬事实"
        case .logicOnly: return "全文淡化，仅醒目标出转折、因果与范围限定词"
        case .plain: return "关闭词性着色，回归无干扰写作"
        }
    }

    var defaultCategories: Set<TokenCategory> {
        switch self {
        case .chunqiu:
            return [.adjective, .adverb, .conjunction, .qualifier, .customWatch]
        case .skeleton:
            return [.noun, .verb, .conjunction]
        case .logicOnly:
            return [.conjunction, .qualifier, .customWatch]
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
    var id: String { word }
}

struct AnalysisStats: Sendable {
    let totalChars: Int
    let totalTokens: Int
    let sentenceCount: Int
    let counts: [TokenCategory: Int]
    let topAdjectives: [WordFrequency]
    let topConjunctions: [WordFrequency]
    let topQualifiers: [WordFrequency]

    static let empty = AnalysisStats(
        totalChars: 0,
        totalTokens: 0,
        sentenceCount: 0,
        counts: [:],
        topAdjectives: [],
        topConjunctions: [],
        topQualifiers: []
    )

    func count(for category: TokenCategory) -> Int {
        counts[category] ?? 0
    }

    func ratio(for category: TokenCategory) -> Double {
        guard totalTokens > 0 else { return 0 }
        return Double(count(for: category)) / Double(totalTokens)
    }

    var modifierRatio: Double {
        guard totalTokens > 0 else { return 0 }
        let modCount = count(for: .adjective) + count(for: .adverb)
        return Double(modCount) / Double(totalTokens)
    }
}

struct AnalysisResult: Sendable {
    let revision: UUID = UUID()
    let tokens: [AnalyzedToken]
    let frontmatterRange: NSRange?
    let stats: AnalysisStats

    static let empty = AnalysisResult(tokens: [], frontmatterRange: nil, stats: .empty)
}

enum SyntaxAnalyzer {
    // 排除纯并列连接词（不制造逻辑转折/因果，避免红字噪音）
    static let ignoredConjunctionWords: Set<String> = [
        "和", "与", "及", "以及", "或", "或者", "跟", "同", "并", "乃至",
        "and", "or", "nor"
    ]

    // 精选中文+英文逻辑连词（转折、因果、让步、条件、递进、总结）
    static let logicConjunctionWords: Set<String> = [
        // 转折
        "但是", "但", "然而", "不过", "却", "可是", "反而", "反过来", "反之", "相反", "而是", "并非",
        "其实", "实际上", "事实上", "偏偏", "唯独", "只是", "只不过", "话虽如此", "尽管如此",
        "虽然", "虽说", "尽管", "纵然", "哪怕", "即使", "就算", "无论", "不管", "不论",
        // 因果
        "因为", "由于", "因此", "因而", "所以", "从而", "以至于", "以致", "致使", "导致", "使得",
        "可见", "既然", "正因如此", "正因此", "归根结底", "究其原因", "之所以", "是因为",
        // 条件与假设
        "如果", "假如", "假若", "倘若", "要是", "一旦", "只要", "只有", "除非", "否则", "不然", "要不然",
        // 递进与总结
        "而且", "并且", "不仅", "不但", "甚至", "况且", "何况", "更何况", "更重要的是", "尤其", "特别是",
        "此外", "另外", "再者", "另一方面", "换言之", "换句话说", "也就是说", "简而言之",
        "总而言之", "总之", "综上所述", "相比之下", "由此可见",
        // English
        "but", "however", "yet", "although", "though", "whereas", "nevertheless", "nonetheless",
        "because", "therefore", "thus", "hence", "consequently", "since", "so", "unless", "despite",
        "instead", "moreover", "furthermore", "indeed", "actually", "meanwhile", "otherwise", "while"
    ]

    // 精选范围限定与模糊量化词（专门抓“悄悄放大或缩小讨论范围”的春秋笔法）
    static let qualifierWords: Set<String> = [
        // 数量与比例模糊词
        "几乎", "大多", "大多数", "多数", "少数", "极少数", "少部分", "部分", "一部分", "某些", "某种",
        "许多", "很多", "不少", "大量", "海量", "普遍", "广泛", "所有", "一切", "全部", "全体", "每个",
        "往往", "常常", "经常", "通常", "一般", "一般来说", "大概率", "很大程度上", "一定程度上", "某种程度上",
        // 绝对化与排他限定
        "完全", "绝对", "必然", "必定", "肯定", "一定", "显然", "明显", "毫无疑问", "毋庸置疑", "无可否认",
        "仅仅", "唯一", "纯粹", "彻底", "根本", "压根", "从来", "向来", "一向", "永远", "绝不",
        "基本上", "大体上", "大致", "大约", "大概", "据说", "所谓", "本质上", "事实上",
        // 常见群体限定（容易在论证中悄悄偷换主语范围）
        "青年", "年轻人", "中年", "老年人", "精英", "底层", "普通人", "绝大多数",
        // English
        "almost", "mostly", "many", "most", "some", "few", "several", "certain", "often", "usually",
        "generally", "always", "never", "all", "every", "completely", "totally", "absolutely",
        "obviously", "clearly", "merely", "only", "simply", "essentially", "basically", "arguably",
        "supposedly", "largely", "mostly", "rarely", "typically"
    ]

    // 多字短语（NLTagger 可能会切碎，需要额外整词扫描）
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
            return AnalysisResult(tokens: [], frontmatterRange: frontmatterRange, stats: .empty)
        }

        let bodyRange = bodyStartIndex..<text.endIndex
        let bodyString = String(text[bodyRange])

        // 1. 先做高优先级短语扫描（自定义警戒词 > 多字逻辑连词 > 多字范围限定词）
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

        // 去重重叠的高优先级短语（先加入的优先级更高）
        var acceptedOverrides: [AnalyzedToken] = []
        for (range, cat, word) in overrideRanges {
            if !acceptedOverrides.contains(where: { NSIntersectionRange($0.range, range).length > 0 }) {
                acceptedOverrides.append(AnalyzedToken(range: range, category: cat, text: word))
            }
        }

        // 2. 使用 macOS 原生 NLTagger 进行中英文分词与词性标注
        let tagger = NLTagger(tagSchemes: [.lexicalClass])
        tagger.string = text

        var tokens: [AnalyzedToken] = acceptedOverrides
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

            // 如果已被更高优先级的短语覆盖，跳过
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
                    category = .adjective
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
                tokens.append(AnalyzedToken(range: nsRange, category: category, text: word))
            }
            return true
        }

        tokens.sort { $0.range.location < $1.range.location }

        // 3. 统计信息
        var counts: [TokenCategory: Int] = [:]
        var adjFreq: [String: Int] = [:]
        var conjFreq: [String: Int] = [:]
        var qualFreq: [String: Int] = [:]

        for token in tokens {
            counts[token.category, default: 0] += 1
            let key = token.text.allSatisfy(\.isASCII) ? token.text.lowercased() : token.text
            switch token.category {
            case .adjective:
                adjFreq[key, default: 0] += 1
            case .conjunction:
                conjFreq[key, default: 0] += 1
            case .qualifier:
                qualFreq[key, default: 0] += 1
            default:
                break
            }
        }

        let totalChars = bodyString.filter { !$0.isWhitespace && !$0.isNewline }.count
        let sentenceCount = countSentences(in: bodyString)

        let stats = AnalysisStats(
            totalChars: totalChars,
            totalTokens: max(totalTokens, tokens.count),
            sentenceCount: sentenceCount,
            counts: counts,
            topAdjectives: topFrequencies(from: adjFreq, limit: 8),
            topConjunctions: topFrequencies(from: conjFreq, limit: 8),
            topQualifiers: topFrequencies(from: qualFreq, limit: 8)
        )

        return AnalysisResult(tokens: tokens, frontmatterRange: frontmatterRange, stats: stats)
    }

    private static func detectFrontmatterRange(in text: String, nsText: NSString) -> NSRange? {
        guard text.hasPrefix("---\n") || text.hasPrefix("---\r\n") else { return nil }
        let searchStart = text.hasPrefix("---\r\n") ? 5 : 4
        let remaining = NSRange(location: searchStart, length: nsText.length - searchStart)
        let closing = nsText.range(of: "\n---", options: [], range: remaining)
        guard closing.location != NSNotFound else { return nil }
        var end = closing.location + closing.length
        if end < nsText.length, nsText.character(at: end) == 10 { // \n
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
                // 英文单词需要边界检查，避免匹配单词内部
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

    private static func countSentences(in text: String) -> Int {
        let separators = CharacterSet(charactersIn: "。！？!?；;\n")
        let parts = text.components(separatedBy: separators)
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { $0.count >= 2 }
        return parts.count
    }

    private static func topFrequencies(from map: [String: Int], limit: Int) -> [WordFrequency] {
        map.sorted { lhs, rhs in
            if lhs.value != rhs.value { return lhs.value > rhs.value }
            return lhs.key < rhs.key
        }
        .prefix(limit)
        .map { WordFrequency(word: $0.key, count: $0.value) }
    }
}
