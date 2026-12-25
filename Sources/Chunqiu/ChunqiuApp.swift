import AppKit
import SwiftUI

@main
struct ChunqiuApp: App {
    @StateObject private var store = WorkspaceStore()

    init() {
        NSApplication.shared.setActivationPolicy(.regular)
        NSApplication.shared.activate(ignoringOtherApps: true)
    }

    var body: some Scene {
        WindowGroup("春秋镜") {
            ContentView(store: store)
                .frame(minWidth: 920, minHeight: 620)
        }
        .commands {
            CommandGroup(replacing: .newItem) {
                Button("新建草稿板") {
                    store.createNewScratchpad()
                }
                .keyboardShortcut("n", modifiers: .command)

                Button("打开本地文件...") {
                    store.openFileViaPanel()
                }
                .keyboardShortcut("o", modifiers: .command)

                Button("添加本地文件夹...") {
                    store.addFolderViaPanel()
                }
                .keyboardShortcut("o", modifiers: [.command, .shift])

                Button("从剪贴板粘贴解剖") {
                    store.pasteFromClipboard()
                }
                .keyboardShortcut("v", modifiers: [.command, .shift])
            }

            CommandGroup(replacing: .saveItem) {
                Button("保存") {
                    store.saveCurrentDocument()
                }
                .keyboardShortcut("s", modifiers: .command)
            }

            CommandMenu("透视模式") {
                Button("春秋透视") { store.applyPreset(.chunqiu) }
                    .keyboardShortcut("1", modifiers: .command)
                Button("主谓宾骨架（去水）") { store.applyPreset(.skeleton) }
                    .keyboardShortcut("2", modifiers: .command)
                Button("只看逻辑与反问") { store.applyPreset(.logicOnly) }
                    .keyboardShortcut("3", modifiers: .command)
                Button("事实显影（数据/人名/引语）") { store.applyPreset(.factsOnly) }
                    .keyboardShortcut("4", modifiers: .command)
                Button("纯净写作") { store.applyPreset(.plain) }
                    .keyboardShortcut("5", modifiers: .command)
                Divider()
                Button("增大字号") { store.fontSize = min(26, store.fontSize + 1) }
                    .keyboardShortcut("+", modifiers: .command)
                Button("减小字号") { store.fontSize = max(13, store.fontSize - 1) }
                    .keyboardShortcut("-", modifiers: .command)
                Button("重置字号") { store.fontSize = 17 }
                    .keyboardShortcut("0", modifiers: .command)
            }
        }
    }
}
