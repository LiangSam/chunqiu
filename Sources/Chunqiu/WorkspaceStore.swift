import AppKit
import Foundation
import UniformTypeIdentifiers

struct PinnedFolder: Identifiable, Codable, Hashable {
    let id: UUID
    var name: String
    var path: String

    var url: URL {
        URL(fileURLWithPath: path, isDirectory: true)
    }
}

enum SidebarSource: Hashable {
    case scratchpad
    case folder(UUID)
}

struct DocumentItem: Identifiable, Hashable {
    let url: URL
    let relativePath: String
    let title: String
    let modifiedDate: Date

    var id: URL { url }
}

struct ScratchpadItem: Identifiable, Codable, Hashable {
    let id: UUID
    var text: String
    var updatedAt: Date

    var displayTitle: String {
        let firstLine = text
            .components(separatedBy: .newlines)
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            .first(where: { !$0.isEmpty }) ?? ""
        if firstLine.isEmpty { return "空白草稿" }
        return String(firstLine.prefix(24))
    }

    var previewSubtitle: String {
        let count = text.filter { !$0.isWhitespace && !$0.isNewline }.count
        return "\(count) 字"
    }
}

@MainActor
final class WorkspaceStore: ObservableObject {
    @Published var selectedSource: SidebarSource = .scratchpad
    @Published var folders: [PinnedFolder] = []
    @Published var files: [DocumentItem] = []
    @Published var searchQuery: String = ""

    @Published var scratchpads: [ScratchpadItem] = []
    @Published var currentScratchpadID: UUID? = nil

    @Published var currentFileURL: URL? = nil
    @Published var currentTitle: String = "草稿板"
    @Published var text: String = ""
    @Published var isDirty: Bool = false
    @Published var statusMessage: String? = nil

    @Published var preset: HighlightPreset = .chunqiu
    @Published var activeCategories: Set<TokenCategory> = HighlightPreset.chunqiu.defaultCategories
    @Published var customWatchWordsText: String = "非常, 显然, 毫无疑问, 其实, 某种程度上"
    @Published var fontSize: CGFloat = 17
    @Published var analysis: AnalysisResult = .empty
    @Published var jumpTarget: JumpTarget? = nil

    private var wordJumpCursor: [String: Int] = [:]

    private let legacyScratchpadKey = "chunqiu.scratchpad.text"
    private let scratchpadsKey = "chunqiu.scratchpads.v1"
    private let foldersKey = "chunqiu.folders.v1"
    private let watchWordsKey = "chunqiu.custom.watchwords"
    private var analysisTask: Task<Void, Never>?
    private var isProgrammaticLoad = false

    static let sampleText = """
    这项极其昂贵的方案，表面上看惠及了所有市民，但真正拿到补贴的往往只是极少数人群。因此，我们显然不能把局部的增长直接当成普遍的繁荣。
    很多极具感染力的文章并不靠撒谎，而是用密集的形容词和副词先替你定好情绪基调，再把两件未必相关的事实用“因此”或“然而”拼在一起。
    切到「骨架」模式淡化修饰词，再切到「逻辑」模式只看连词与范围限定词——把修辞的糖衣剥掉，剩下的硬事实往往一目了然。
    """

    init() {
        if let savedWatch = UserDefaults.standard.string(forKey: watchWordsKey) {
            customWatchWordsText = savedWatch
        }

        if let folderData = UserDefaults.standard.data(forKey: foldersKey),
           let decodedFolders = try? JSONDecoder().decode([PinnedFolder].self, from: folderData) {
            folders = decodedFolders
        }

        if let data = UserDefaults.standard.data(forKey: scratchpadsKey),
           let decoded = try? JSONDecoder().decode([ScratchpadItem].self, from: data),
           !decoded.isEmpty {
            scratchpads = decoded
        } else {
            let initial = UserDefaults.standard.string(forKey: legacyScratchpadKey)
            let seed = (initial?.isEmpty == false) ? initial! : Self.sampleText
            scratchpads = [ScratchpadItem(id: UUID(), text: seed, updatedAt: Date())]
            persistScratchpads()
        }

        if let first = scratchpads.first {
            selectScratchpad(first.id)
        }
    }

    var currentFolder: PinnedFolder? {
        guard case .folder(let id) = selectedSource else { return nil }
        return folders.first(where: { $0.id == id })
    }

    var currentSourceName: String {
        switch selectedSource {
        case .scratchpad:
            return "草稿板"
        case .folder(let id):
            return folders.first(where: { $0.id == id })?.name ?? "文件夹"
        }
    }

    var customWatchWords: [String] {
        customWatchWordsText
            .components(separatedBy: CharacterSet(charactersIn: ",，\n;；"))
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { !$0.isEmpty }
    }

    var filteredFiles: [DocumentItem] {
        let trimmed = searchQuery.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        guard !trimmed.isEmpty else { return files }
        return files.filter {
            $0.title.lowercased().contains(trimmed) || $0.relativePath.lowercased().contains(trimmed)
        }
    }

    // MARK: - 来源与文件夹管理

    func selectSource(_ source: SidebarSource) {
        selectedSource = source
        searchQuery = ""
        switch source {
        case .scratchpad:
            if let id = currentScratchpadID, scratchpads.contains(where: { $0.id == id }) {
                selectScratchpad(id)
            } else if let first = scratchpads.first {
                selectScratchpad(first.id)
            } else {
                createNewScratchpad()
            }
        case .folder(let id):
            if let folder = folders.first(where: { $0.id == id }) {
                reloadFiles(for: folder)
            } else {
                files = []
            }
        }
    }

    func addFolderViaPanel() {
        let panel = NSOpenPanel()
        panel.canChooseFiles = false
        panel.canChooseDirectories = true
        panel.allowsMultipleSelection = false
        panel.prompt = "添加"
        panel.title = "选择要挂载的本地文件夹"
        guard panel.runModal() == .OK, let url = panel.url else { return }

        if let existing = folders.first(where: { $0.path == url.path }) {
            selectSource(.folder(existing.id))
            flashStatus("已切换到 \(existing.name)")
            return
        }

        let folder = PinnedFolder(
            id: UUID(),
            name: url.lastPathComponent,
            path: url.path
        )
        folders.append(folder)
        persistFolders()
        selectSource(.folder(folder.id))
        flashStatus("已添加文件夹：\(folder.name)")
    }

    func renameFolder(_ id: UUID, newName: String) {
        let trimmed = newName.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty,
              let idx = folders.firstIndex(where: { $0.id == id })
        else { return }
        folders[idx].name = trimmed
        persistFolders()
        flashStatus("已重命名为「\(trimmed)」")
    }

    func removeFolder(_ id: UUID) {
        folders.removeAll { $0.id == id }
        persistFolders()
        if case .folder(let currentID) = selectedSource, currentID == id {
            selectSource(.scratchpad)
        }
        flashStatus("已移除文件夹")
    }

    func refreshCurrentFolder() {
        if let folder = currentFolder {
            reloadFiles(for: folder)
            flashStatus("已刷新 \(folder.name)")
        }
    }

    func reloadFiles(for folder: PinnedFolder) {
        let targetID = folder.id
        let rootURL = folder.url
        Task.detached(priority: .userInitiated) {
            let loaded = Self.scanMarkdownFiles(in: rootURL)
            await MainActor.run {
                if case .folder(let currentID) = self.selectedSource, currentID == targetID {
                    self.files = loaded
                }
            }
        }
    }

    // MARK: - 草稿板管理

    func selectScratchpad(_ id: UUID) {
        guard let item = scratchpads.first(where: { $0.id == id }) else { return }
        selectedSource = .scratchpad
        currentFileURL = nil
        currentScratchpadID = item.id
        currentTitle = item.displayTitle
        isProgrammaticLoad = true
        text = item.text
        isDirty = false
        isProgrammaticLoad = false
        scheduleAnalysis(immediate: true)
    }

    func createNewScratchpad(initialText: String = "") {
        let item = ScratchpadItem(id: UUID(), text: initialText, updatedAt: Date())
        scratchpads.insert(item, at: 0)
        persistScratchpads()
        selectScratchpad(item.id)
    }

    func deleteScratchpad(_ id: UUID) {
        scratchpads.removeAll { $0.id == id }
        if scratchpads.isEmpty {
            let fresh = ScratchpadItem(id: UUID(), text: "", updatedAt: Date())
            scratchpads = [fresh]
        }
        persistScratchpads()
        if currentScratchpadID == id || currentFileURL == nil {
            if let first = scratchpads.first {
                selectScratchpad(first.id)
            }
        }
    }

    // MARK: - 文件读写与剪贴板

    func openFile(_ url: URL) {
        do {
            let content = try String(contentsOf: url, encoding: .utf8)
            isProgrammaticLoad = true
            currentFileURL = url
            currentTitle = url.lastPathComponent
            text = content
            isDirty = false
            isProgrammaticLoad = false
            flashStatus("已打开 \(url.lastPathComponent)")
            scheduleAnalysis(immediate: true)
        } catch {
            flashStatus("读取失败：\(error.localizedDescription)")
        }
    }

    func openFileViaPanel() {
        let panel = NSOpenPanel()
        panel.canChooseFiles = true
        panel.canChooseDirectories = false
        panel.allowsMultipleSelection = false
        panel.allowedContentTypes = [.plainText, UTType(filenameExtension: "md") ?? .plainText]
        panel.title = "选择要透视或编辑的文档"
        if panel.runModal() == .OK, let url = panel.url {
            openFile(url)
        }
    }

    func saveCurrentDocument() {
        guard let url = currentFileURL else {
            persistScratchpads()
            isDirty = false
            flashStatus("草稿板已保存")
            return
        }
        do {
            try text.write(to: url, atomically: true, encoding: .utf8)
            isDirty = false
            flashStatus("已保存 \(url.lastPathComponent)")
        } catch {
            flashStatus("保存失败：\(error.localizedDescription)")
        }
    }

    /// 从剪贴板导入到草稿板（绝不覆盖本地文件，自动去除多余空行）
    func pasteFromClipboard() {
        guard let raw = NSPasteboard.general.string(forType: .string), !raw.isEmpty else {
            flashStatus("剪贴板为空")
            return
        }
        let cleaned = Self.stripBlankLines(raw)

        let currentTrimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        if currentFileURL != nil || (!currentTrimmed.isEmpty && currentTrimmed != Self.sampleText.trimmingCharacters(in: .whitespacesAndNewlines)) {
            createNewScratchpad(initialText: cleaned)
            flashStatus("已新建草稿板并去除空行")
        } else {
            selectedSource = .scratchpad
            currentFileURL = nil
            updateText(cleaned)
            flashStatus("已导入草稿板并去除空行")
        }
    }

    func compactCurrentBlankLines() {
        let cleaned = Self.stripBlankLines(text)
        guard cleaned != text else { return }
        updateText(cleaned)
        flashStatus("已去除多余空行")
    }

    func updateText(_ newText: String) {
        guard newText != text else { return }
        text = newText
        if !isProgrammaticLoad {
            if currentFileURL == nil {
                if let id = currentScratchpadID,
                   let idx = scratchpads.firstIndex(where: { $0.id == id }) {
                    scratchpads[idx].text = newText
                    scratchpads[idx].updatedAt = Date()
                    currentTitle = scratchpads[idx].displayTitle
                    persistScratchpads()
                }
            } else {
                isDirty = true
            }
        }
        scheduleAnalysis(immediate: false)
    }

    func applyPreset(_ newPreset: HighlightPreset) {
        preset = newPreset
        activeCategories = newPreset.defaultCategories
    }

    func toggleCategory(_ category: TokenCategory) {
        if activeCategories.contains(category) {
            activeCategories.remove(category)
        } else {
            activeCategories.insert(category)
        }
        if preset == .plain && !activeCategories.isEmpty {
            preset = .chunqiu
        }
    }

    func updateWatchWords(_ newValue: String) {
        customWatchWordsText = newValue
        UserDefaults.standard.set(newValue, forKey: watchWordsKey)
        scheduleAnalysis(immediate: false)
    }

    func jumpTo(range: NSRange) {
        jumpTarget = JumpTarget(range: range)
    }

    func cycleJump(for freq: WordFrequency) {
        guard !freq.ranges.isEmpty else { return }
        let idx = wordJumpCursor[freq.word, default: 0] % freq.ranges.count
        let targetRange = freq.ranges[idx]
        wordJumpCursor[freq.word] = (idx + 1) % freq.ranges.count
        jumpTarget = JumpTarget(range: targetRange)
        flashStatus("定位「\(freq.word)」(\(idx + 1)/\(freq.ranges.count))")
    }

    func scheduleAnalysis(immediate: Bool) {
        analysisTask?.cancel()
        let currentText = text
        let watchWords = customWatchWords
        analysisTask = Task {
            if !immediate {
                try? await Task.sleep(for: .milliseconds(120))
            }
            guard !Task.isCancelled else { return }
            let result = await Task.detached(priority: .userInitiated) {
                SyntaxAnalyzer.analyze(text: currentText, customWatchWords: watchWords)
            }.value
            guard !Task.isCancelled else { return }
            self.analysis = result
        }
    }

    private func persistScratchpads() {
        if let data = try? JSONEncoder().encode(scratchpads) {
            UserDefaults.standard.set(data, forKey: scratchpadsKey)
        }
    }

    private func persistFolders() {
        if let data = try? JSONEncoder().encode(folders) {
            UserDefaults.standard.set(data, forKey: foldersKey)
        }
    }

    private func flashStatus(_ message: String) {
        statusMessage = message
        Task {
            try? await Task.sleep(for: .seconds(2.5))
            if self.statusMessage == message {
                self.statusMessage = nil
            }
        }
    }

    nonisolated static func stripBlankLines(_ input: String) -> String {
        let normalized = input
            .replacingOccurrences(of: "\r\n", with: "\n")
            .replacingOccurrences(of: "\r", with: "\n")
        let lines = normalized
            .components(separatedBy: "\n")
            .map { $0.trimmingCharacters(in: .whitespaces) }
            .filter { !$0.isEmpty }
        return lines.joined(separator: "\n")
    }

    nonisolated private static func scanMarkdownFiles(in rootURL: URL) -> [DocumentItem] {
        let fm = FileManager.default
        guard fm.fileExists(atPath: rootURL.path) else { return [] }

        let keys: Set<URLResourceKey> = [.isRegularFileKey, .contentModificationDateKey, .isDirectoryKey]
        guard let enumerator = fm.enumerator(
            at: rootURL,
            includingPropertiesForKeys: Array(keys),
            options: [.skipsHiddenFiles]
        ) else { return [] }

        let allowedExtensions: Set<String> = ["md", "markdown", "txt"]
        var items: [DocumentItem] = []

        for case let fileURL as URL in enumerator {
            let relPath = fileURL.path.replacingOccurrences(of: rootURL.path + "/", with: "")
            if relPath.hasPrefix("node_modules") || relPath.hasPrefix(".git") {
                enumerator.skipDescendants()
                continue
            }
            guard let values = try? fileURL.resourceValues(forKeys: keys),
                  values.isRegularFile == true,
                  allowedExtensions.contains(fileURL.pathExtension.lowercased())
            else { continue }

            let title = fileURL.deletingPathExtension().lastPathComponent
            let modDate = values.contentModificationDate ?? .distantPast
            items.append(DocumentItem(
                url: fileURL,
                relativePath: relPath,
                title: title,
                modifiedDate: modDate
            ))
        }

        return items.sorted { $0.modifiedDate > $1.modifiedDate }
    }
}
