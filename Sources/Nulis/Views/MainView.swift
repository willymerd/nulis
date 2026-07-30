import SwiftUI

struct ContentView: View {
    @StateObject private var viewModel = NotesViewModel()
    @AppStorage("darkMode") private var darkMode = true
    
    var body: some View {
        GeometryReader { geometry in
            ZStack {
                Color.clear
                
                if geometry.size.width > 800 {
                    ThreeColumnLayout(viewModel: viewModel, darkMode: $darkMode)
                } else {
                    CompactLayout(viewModel: viewModel, darkMode: $darkMode)
                }
            }
            .preferredColorScheme(darkMode ? .dark : .light)
        }
    }
}

struct ThreeColumnLayout: View {
    @ObservedObject var viewModel: NotesViewModel
    @Binding var darkMode: Bool
    
    var body: some View {
        HStack(spacing: 0) {
            SidebarView(viewModel: viewModel)
                .frame(width: 200)
            
            NotesListView(viewModel: viewModel)
                .frame(minWidth: 250, idealWidth: 280)
            
            EditorView(viewModel: viewModel)
        }
        .background(Color("BackgroundColor"))
    }
}

struct CompactLayout: View {
    @ObservedObject var viewModel: NotesViewModel
    @Binding var darkMode: Bool
    @State private var selectedTab: Tab = .notes
    
    enum Tab {
        case sidebar, notes, editor
    }
    
    var body: some View {
        TabView(selection: $selectedTab) {
            SidebarView(viewModel: viewModel)
                .tag(Tab.sidebar)
                .tabItem { Label("Tags", systemImage: "tag") }
            
            NotesListView(viewModel: viewModel)
                .tag(Tab.notes)
                .tabItem { Label("Notes", systemImage: "note.text") }
            
            EditorView(viewModel: viewModel)
                .tag(Tab.editor)
                .tabItem { Label("Editor", systemImage: "square.and.pencil") }
        }
    }
}
