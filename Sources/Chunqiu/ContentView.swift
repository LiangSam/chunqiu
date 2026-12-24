import SwiftUI

struct ContentView: View {
    @ObservedObject var store: WorkspaceStore
    @State private var columnVisibility: NavigationSplitViewVisibility = .all
    @State private var showInspector: Bool = false
    @State private var showFiltersPopover: Bool = false

    @State private var renamingFolder: PinnedFolder? = nil
    @State private var renameDraft: String = ""

    var body: some View {
        NavigationSplitView(columnVisibility: $columnVisibility) {
            sidebarView
                .navigationSplitViewColumnWidth(min: 210, ideal: 240, max: 320)
        } detail: {
            VStack(spacing: 0) {
                HStack(spacing: 0) {
                    SyntaxTextView(
                        text: Binding(
                            get: { store.text },
                            set: { store.updateText($0) }
                        ),
                        analysis: store.analysis,
                        preset: store.preset,
                        activeCategories: store.activeCategories,
                        fontSize: store.fontSize,
                        onTextChange: { store.updateText($0) }
                    )
                    if showInspector {
                        Divider()
                        inspectorView
                            .frame(width: 240)
                    }
                }
                Divider()
                bottomStatusBar
            }
        }
        .navigationTitle(store.currentTitle + (store.isDirty ? " •" : ""))
        .toolbar {
            // 居中：极简四档透视切换
            ToolbarItem(placement: .principal) {
                Picker("透视模式", selection: Binding(
                    get: { store.preset },
                    set: { store.applyPreset($0) }
                )) {
                    ForEach(HighlightPreset.allCases) { preset in
                        Text(preset.label).tag(preset)
                    }
                }
                .pickerStyle(.segmented)
                .frame(width: 240)
                .help(store.preset.description)
            }

            // 右侧：新建 + 粘贴解剖 + 滤镜与设置 + 诊断面板
            ToolbarItemGroup(placement: .primaryAction) {
                Button {
                    store.createNewScratchpad()
                } label: {
                    Label("新建草稿板", systemImage: "square.and.pencil")
                }
                .help("新建一块空白草稿板 (⌘N)")

                Button {
                    store.pasteFromClipboard()
                } label: {
                    Label("粘贴解剖", systemImage: "doc.on.clipboard")
                }
                .help("新建草稿板导入剪贴板文章并自动去空行 (⇧⌘V)")

                Button {
                    showFiltersPopover.toggle()
                } label: {
                    Label("滤镜与设置", systemImage: "slider.horizontal.3")
                }
                .help("词性开关、字号、去空行、文件夹与警戒词")
                .popover(isPresented: $showFiltersPopover, arrowEdge: .bottom) {
                    filtersPopoverView
                }

                Button {
                    withAnimation(.easeInOut(duration: 0.15)) {
                        showInspector.toggle()
                    }
                } label: {
                    Label("诊断面板", systemImage: "sidebar.right")
                }
                .help("显示/隐藏右侧诊断统计")
            }
        }
        .sheet(item: $renamingFolder) { folder in
            VStack(alignment: .leading, spacing: 14) {
                Text("重命名文件夹")
                    .font(.headline)
                TextField("显示名称", text: $renameDraft)
                    .textFieldStyle(.roundedBorder)
                    .onSubmit {
                        store.renameFolder(folder.id, newName: renameDraft)
                        renamingFolder = nil
                    }
                Text(folder.path)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
                    .truncationMode(.middle)
                HStack {
                    Spacer()
                    Button("取消") {
                        renamingFolder = nil
                    }
                    .keyboardShortcut(.cancelAction)
                    Button("保存") {
                        store.renameFolder(folder.id, newName: renameDraft)
                        renamingFolder = nil
                    }
                    .keyboardShortcut(.defaultAction)
                    .disabled(renameDraft.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }
            }
            .padding(18)
            .frame(width: 320)
        }
    }

    // MARK: - 左侧边栏
    private var sidebarView: some View {
        VStack(spacing: 0) {
            // 顶部来源切换菜单 + 文件夹操作菜单
            HStack(spacing: 6) {
                Menu {
                    Button {
                        store.selectSource(.scratchpad)
                    } label: {
                        Label("草稿板", systemImage: store.selectedSource == .scratchpad ? "checkmark" : "doc.on.clipboard")
                    }

                    if !store.folders.isEmpty {
                        Divider()
                        ForEach(store.folders) { folder in
                            Button {
                                store.selectSource(.folder(folder.id))
                            } label: {
                                let isSelected = store.selectedSource == .folder(folder.id)
                                Label(folder.name, systemImage: isSelected ? "checkmark" : "folder")
                            }
                        }
                    }

                    Divider()

                    Button {
                        store.addFolderViaPanel()
                    } label: {
                        Label("添加本地文件夹...", systemImage: "folder.badge.plus")
                    }
                } label: {
                    HStack(spacing: 6) {
                        Image(systemName: store.selectedSource == .scratchpad ? "doc.on.clipboard" : "folder")
                            .foregroundStyle(.secondary)
                        Text(store.currentSourceName)
                            .font(.system(size: 13, weight: .semibold))
                            .lineLimit(1)
                        Spacer()
                        Image(systemName: "chevron.up.chevron.down")
                            .font(.system(size: 10))
                            .foregroundStyle(.secondary)
                    }
                    .padding(.horizontal, 9)
                    .padding(.vertical, 6)
                    .background(Color(nsColor: .controlBackgroundColor))
                    .cornerRadius(6)
                }
                .menuStyle(.borderlessButton)

                if let folder = store.currentFolder {
                    Menu {
                        Button("刷新列表") {
                            store.refreshCurrentFolder()
                        }
                        Button("重命名「\(folder.name)」...") {
                            renameDraft = folder.name
                            renamingFolder = folder
                        }
                        Divider()
                        Button("移除此文件夹", role: .destructive) {
                            store.removeFolder(folder.id)
                        }
                    } label: {
                        Image(systemName: "ellipsis.circle")
                            .foregroundStyle(.secondary)
                    }
                    .menuStyle(.borderlessButton)
                    .fixedSize()
                    .help("管理当前文件夹")
                } else {
                    Button {
                        store.addFolderViaPanel()
                    } label: {
                        Image(systemName: "folder.badge.plus")
                            .foregroundStyle(.secondary)
                    }
                    .buttonStyle(.borderless)
                    .help("添加本地文件夹（如博客、笔记目录）")
                }
            }
            .padding(.horizontal, 10)
            .padding(.top, 10)
            .padding(.bottom, 8)

            if store.selectedSource == .scratchpad {
                Divider()

                ScrollViewReader { proxy in
                    List(store.scratchpads, selection: Binding<UUID?>(
                        get: { store.currentScratchpadID },
                        set: { id in
                            if let id { store.selectScratchpad(id) }
                        }
                    )) { pad in
                        HStack {
                            VStack(alignment: .leading, spacing: 2) {
                                Text(pad.displayTitle)
                                    .font(.system(size: 13, weight: .medium))
                                    .lineLimit(1)
                                Text(pad.previewSubtitle)
                                    .font(.caption2)
                                    .foregroundStyle(.secondary)
                            }
                            Spacer()
                            if store.scratchpads.count > 1 {
                                Button {
                                    store.deleteScratchpad(pad.id)
                                } label: {
                                    Image(systemName: "trash")
                                        .font(.caption)
                                        .foregroundStyle(.secondary)
                                }
                                .buttonStyle(.plain)
                                .help("删除这块草稿板")
                            }
                        }
                        .padding(.vertical, 3)
                        .tag(pad.id)
                        .id(pad.id)
                    }
                    .listStyle(.inset)
                    .scrollContentBackground(.hidden)
                    .onChange(of: store.currentScratchpadID) { _, newID in
                        if let newID {
                            proxy.scrollTo(newID, anchor: .top)
                        }
                    }
                }
            } else {
                HStack(spacing: 6) {
                    Image(systemName: "magnifyingglass")
                        .foregroundStyle(.secondary)
                    TextField("搜索文章...", text: $store.searchQuery)
                        .textFieldStyle(.plain)
                    if !store.searchQuery.isEmpty {
                        Button {
                            store.searchQuery = ""
                        } label: {
                            Image(systemName: "xmark.circle.fill")
                                .foregroundStyle(.secondary)
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(.horizontal, 10)
                .padding(.vertical, 6)
                .background(Color(nsColor: .controlBackgroundColor))
                .cornerRadius(6)
                .padding(.horizontal, 10)
                .padding(.bottom, 8)

                Divider()

                List(store.filteredFiles, selection: Binding<URL?>(
                    get: { store.currentFileURL },
                    set: { url in
                        if let url { store.openFile(url) }
                    }
                )) { item in
                    VStack(alignment: .leading, spacing: 2) {
                        Text(item.title)
                            .font(.system(size: 13, weight: .medium))
                            .lineLimit(1)
                        Text(item.relativePath)
                            .font(.caption2)
                            .foregroundStyle(.secondary)
                            .lineLimit(1)
                            .truncationMode(.head)
                    }
                    .padding(.vertical, 3)
                    .tag(item.url)
                }
                .listStyle(.inset)
                .scrollContentBackground(.hidden)
            }
        }
    }

    // MARK: - 滤镜、字号、文件夹与警戒词弹出面板
    private var filtersPopoverView: some View {
        VStack(alignment: .leading, spacing: 14) {
            VStack(alignment: .leading, spacing: 8) {
                Text("词性高亮开关")
                    .font(.caption.bold())
                    .foregroundStyle(.secondary)

                ForEach(TokenCategory.allCases) { category in
                    let isOn = Binding<Bool>(
                        get: { store.activeCategories.contains(category) && store.preset != .plain },
                        set: { _ in store.toggleCategory(category) }
                    )
                    Toggle(isOn: isOn) {
                        HStack(spacing: 6) {
                            Circle()
                                .fill(Color(nsColor: category.nsColor))
                                .frame(width: 8, height: 8)
                            Text(category.label)
                                .font(.system(size: 13))
                            Spacer()
                            Text("\(store.analysis.stats.count(for: category))")
                                .font(.system(size: 11, design: .monospaced))
                                .foregroundStyle(.secondary)
                        }
                    }
                    .toggleStyle(.checkbox)
                }
            }

            Divider()

            HStack {
                Text("正文字号")
                    .font(.system(size: 13))
                Spacer()
                Button {
                    store.fontSize = max(13, store.fontSize - 1)
                } label: {
                    Image(systemName: "minus")
                }
                .buttonStyle(.bordered)
                .controlSize(.small)

                Text("\(Int(store.fontSize))")
                    .font(.system(size: 12, design: .monospaced))
                    .frame(width: 26)

                Button {
                    store.fontSize = min(26, store.fontSize + 1)
                } label: {
                    Image(systemName: "plus")
                }
                .buttonStyle(.bordered)
                .controlSize(.small)
            }

            HStack(spacing: 8) {
                Button {
                    store.compactCurrentBlankLines()
                } label: {
                    Label("去除空行", systemImage: "text.alignleft")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.bordered)
                .controlSize(.small)

                Button {
                    store.openFileViaPanel()
                    showFiltersPopover = false
                } label: {
                    Label("打开文件", systemImage: "doc")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.bordered)
                .controlSize(.small)
            }

            Divider()

            VStack(alignment: .leading, spacing: 6) {
                Text("自定义警戒词（逗号或换行分隔）")
                    .font(.caption.bold())
                    .foregroundStyle(.secondary)

                TextEditor(text: Binding(
                    get: { store.customWatchWordsText },
                    set: { store.updateWatchWords($0) }
                ))
                .font(.system(size: 12))
                .frame(height: 64)
                .overlay(
                    RoundedRectangle(cornerRadius: 6)
                        .strokeBorder(Color.secondary.opacity(0.25), lineWidth: 1)
                )
            }
        }
        .padding(14)
        .frame(width: 270)
    }

    // MARK: - 右侧诊断面板（默认收起）
    private var inspectorView: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                VStack(alignment: .leading, spacing: 8) {
                    Text("修饰词浓度（形容词 + 副词）")
                        .font(.caption.bold())
                        .foregroundStyle(.secondary)

                    let ratio = store.analysis.stats.modifierRatio
                    let pct = Int((ratio * 100).rounded())
                    HStack(alignment: .firstTextBaseline) {
                        Text("\(pct)%")
                            .font(.system(size: 26, weight: .semibold, design: .rounded))
                            .foregroundStyle(ratio > 0.20 ? Color.orange : Color.primary)
                        Text(ratio > 0.22 ? "偏高 · 修饰较重" : (ratio > 0.14 ? "适中" : "克制 · 偏硬事实"))
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }

                    GeometryReader { geo in
                        ZStack(alignment: .leading) {
                            Capsule()
                                .fill(Color.secondary.opacity(0.15))
                            Capsule()
                                .fill(ratio > 0.20 ? Color.orange : Color.accentColor)
                                .frame(width: min(geo.size.width, geo.size.width * CGFloat(ratio * 2.5)))
                        }
                    }
                    .frame(height: 5)

                    HStack {
                        statMini(label: "形容词", value: "\(store.analysis.stats.count(for: .adjective))", color: Color(nsColor: TokenCategory.adjective.nsColor))
                        Spacer()
                        statMini(label: "副词", value: "\(store.analysis.stats.count(for: .adverb))", color: Color(nsColor: TokenCategory.adverb.nsColor))
                        Spacer()
                        statMini(label: "连词", value: "\(store.analysis.stats.count(for: .conjunction))", color: Color(nsColor: TokenCategory.conjunction.nsColor))
                    }
                    .padding(.top, 4)
                }

                Divider()

                frequencySection(
                    title: "高频逻辑连词",
                    items: store.analysis.stats.topConjunctions,
                    color: Color(nsColor: TokenCategory.conjunction.nsColor)
                )

                frequencySection(
                    title: "高频范围限定词",
                    items: store.analysis.stats.topQualifiers,
                    color: Color(nsColor: TokenCategory.qualifier.nsColor)
                )

                frequencySection(
                    title: "高频形容词",
                    items: store.analysis.stats.topAdjectives,
                    color: Color(nsColor: TokenCategory.adjective.nsColor)
                )

                Spacer()
            }
            .padding(14)
        }
        .background(Color(nsColor: .windowBackgroundColor))
    }

    private func statMini(label: String, value: String, color: Color) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(label)
                .font(.caption2)
                .foregroundStyle(.secondary)
            Text(value)
                .font(.system(size: 14, weight: .semibold, design: .monospaced))
                .foregroundStyle(color)
        }
    }

    private func frequencySection(title: String, items: [WordFrequency], color: Color) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title)
                .font(.caption.bold())
                .foregroundStyle(.secondary)

            if items.isEmpty {
                Text("暂无命中")
                    .font(.caption)
                    .foregroundStyle(.tertiary)
            } else {
                LazyVGrid(columns: [GridItem(.adaptive(minimum: 72), spacing: 6)], alignment: .leading, spacing: 6) {
                    ForEach(items) { item in
                        HStack(spacing: 4) {
                            Text(item.word)
                                .font(.system(size: 12))
                                .lineLimit(1)
                            Text("×\(item.count)")
                                .font(.system(size: 10, design: .monospaced))
                                .foregroundStyle(.secondary)
                        }
                        .padding(.horizontal, 7)
                        .padding(.vertical, 3)
                        .background(color.opacity(0.10))
                        .foregroundStyle(color)
                        .cornerRadius(6)
                    }
                }
            }
        }
    }

    // MARK: - 极简底部状态栏
    private var bottomStatusBar: some View {
        let pct = Int((store.analysis.stats.modifierRatio * 100).rounded())
        let conjCount = store.analysis.stats.count(for: .conjunction)
        let qualCount = store.analysis.stats.count(for: .qualifier)

        return HStack(spacing: 10) {
            Button {
                withAnimation(.easeInOut(duration: 0.15)) {
                    showInspector.toggle()
                }
            } label: {
                HStack(spacing: 10) {
                    Text("\(store.analysis.stats.totalChars) 字")
                    Text("·")
                    Text("修饰词 \(pct)%")
                    Text("·")
                    Text("逻辑连词 \(conjCount)")
                    Text("·")
                    Text("限定词 \(qualCount)")
                }
            }
            .buttonStyle(.plain)
            .help("点击展开/收起右侧诊断面板")

            Spacer()

            if let status = store.statusMessage {
                Text(status)
                    .foregroundStyle(Color.accentColor)
            } else if store.isDirty {
                Text("未保存 (⌘S)")
                    .foregroundStyle(.orange)
            }
        }
        .font(.caption)
        .foregroundStyle(.secondary)
        .padding(.horizontal, 16)
        .padding(.vertical, 7)
        .background(Color(nsColor: .textBackgroundColor))
    }
}
