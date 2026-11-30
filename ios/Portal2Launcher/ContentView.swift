import SwiftUI
import UniformTypeIdentifiers

struct ContentView: View {
    @StateObject private var model = GameModel()
    @State private var showingImporter = false

    var body: some View {
        NavigationStack {
            List {
                Section {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Portal 2 Natif")
                            .font(.largeTitle.bold())
                        Text("Native iPhone launcher")
                            .foregroundStyle(.secondary)
                    }
                    .padding(.vertical, 8)
                }

                Section("Game") {
                    HStack {
                        Label(model.statusText, systemImage: model.isReady ? "checkmark.circle.fill" : "exclamationmark.circle")
                        Spacer()
                        if model.isReady { Text("Ready").foregroundStyle(.green) }
                    }

                    Button {
                        showingImporter = true
                    } label: {
                        Label("Import Portal 2 Folder", systemImage: "folder")
                    }

                    if !model.gamePath.isEmpty {
                        Text(model.gamePath)
                            .font(.caption)
                            .foregroundStyle(.secondary)
                            .lineLimit(2)
                    }

                    Button {
                        model.validate()
                    } label: {
                        Label("Validate Game Files", systemImage: "checkmark.shield")
                    }
                }

                Section("Launch") {
                    Button {
                        model.launch()
                    } label: {
                        Label("PLAY PORTAL 2", systemImage: "play.fill")
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.borderedProminent)
                    .disabled(!model.isReady)

                    Text("The native engine must be bundled with this launcher before launching.")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }

                Section("Advanced Debug") {
                    Text(model.log)
                        .font(.system(.caption, design: .monospaced))
                        .textSelection(.enabled)

                    Button {
                        model.clearLog()
                    } label: {
                        Label("Clear Log", systemImage: "trash")
                    }
                }
            }
            .navigationTitle("Portal 2")
            .fileImporter(
                isPresented: $showingImporter,
                allowedContentTypes: [.folder],
                allowsMultipleSelection: false
            ) { result in
                switch result {
                case .success(let urls):
                    model.importFolder(urls[0])
                case .failure(let error):
                    model.addLog("[ERROR] Folder selection failed: \(error.localizedDescription)")
                }
            }
        }
    }
}

@MainActor
final class GameModel: ObservableObject {
    @Published var gamePath = ""
    @Published var isReady = false
    @Published var statusText = "Game files not configured"
    @Published var log = "[INFO] Portal 2 Natif Launcher\n[INFO] Waiting for game files...\n"

    private var securityScopedURL: URL?

    func importFolder(_ url: URL) {
        securityScopedURL?.stopAccessingSecurityScopedResource()
        securityScopedURL = url
        guard url.startAccessingSecurityScopedResource() else {
            addLog("[ERROR] Could not access selected folder.")
            return
        }

        gamePath = url.path
        addLog("[INFO] Selected: \(url.path)")
        validate()
    }

    func validate() {
        guard let url = securityScopedURL else {
            addLog("[ERROR] No game folder selected.")
            return
        }

        let fm = FileManager.default
        let required = ["portal2", "platform", "bin"]
        let missing = required.filter { !fm.fileExists(atPath: url.appendingPathComponent($0).path) }

        if missing.isEmpty {
            isReady = true
            statusText = "Portal 2 files found"
            addLog("[OK] portal2/ found")
            addLog("[OK] platform/ found")
            addLog("[OK] bin/ found")
            addLog("[OK] Game data validation passed")
        } else {
            isReady = false
            statusText = "Missing required folders"
            addLog("[ERROR] Missing: \(missing.joined(separator: ", "))")
        }
    }

    func launch() {
        guard isReady else { return }
        addLog("[INFO] Launch requested.")
        addLog("[INFO] Native Portal 2 engine integration is required here.")
    }

    func clearLog() {
        log = "[INFO] Log cleared.\n"
    }

    func addLog(_ line: String) {
        log += line + "\n"
    }
}
