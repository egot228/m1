import SwiftUI

@main
struct TitanexMacApp: App {
    @StateObject private var model = AppModel()
    var body: some Scene {
        WindowGroup("Titanex VPN") {
            ContentView()
                .frame(minWidth: 820, minHeight: 600)
                .environmentObject(model)
                .environmentObject(model.tunnel)
                .task {
                    do { try await model.tunnel.load() }
                    catch { model.connectionError = "Не удалось получить состояние VPN." }
                    await model.refresh()
                }
        }
        .defaultSize(width: 1020, height: 720)
    }
}
