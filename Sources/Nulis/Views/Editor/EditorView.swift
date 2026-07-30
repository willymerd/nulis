import SwiftUI
import SwiftDown

struct EditorView: View {
    @ObservedObject var viewModel: NotesViewModel
    @State private var showTagSheet = false
    @State private var newTagName = ""
    
    var body: some View {
        Group {
            if let note = viewModel.selectedNote {
                NoteEditorContent(note: note, viewModel: viewModel, showTagSheet: $showTagSheet)
            } else {
                EmptyEditorView()
            }
        }
    }
}

struct NoteEditorContent: View {
    @State private var note: Note
    @ObservedObject var viewModel: NotesViewModel
    @Binding var showTagSheet: Bool
    @State private var newTagName = ""
    
    init(note: Note, viewModel: NotesViewModel, showTagSheet: Binding<Bool>) {
        _note = State(initialValue: note)
        _viewModel = ObservedObject(wrappedValue: viewModel)
        _showTagSheet = showTagSheet
    }
    
    var noteTags: [Tag] {
        viewModel.noteTags(for: note)
    }
    
    var body: some View {
        VStack(spacing: 0) {
            VStack(spacing: 16) {
                HStack {
                    TextField("Note Title", text: $note.title)
                        .font(.title2.weight(.semibold))
                        .textFieldStyle(.plain)
                    Spacer()
                    if !noteTags.isEmpty {
                        HStack(spacing: 6) {
                            ForEach(noteTags.prefix(3), id: \.id) { tag in
                                HStack(spacing: 4) {
                                    Text(tag.name)
                                        .font(.caption)
                                    Button {
                                        viewModel.removeTag(tag, from: note)
                                    } label: {
                                        Image(systemName: "xmark.circle.fill")
                                            .font(.caption2)
                                    }
                                }
                                .padding(.horizontal, 10)
                                .padding(.vertical, 5)
                                .background(Color("AccentColor").opacity(0.15))
                                .foregroundStyle(Color("AccentColor"))
                                .clipShape(Capsule())
                            }
                        }
                    }
                    Button {
                        showTagSheet = true
                    } label: {
                        Image(systemName: "tag")
                            .foregroundStyle(.secondary)
                    }
                    .buttonStyle(.plain)
                }
                Divider()
            }
            .padding(20)
            
            Divider()
                .padding(0)
            
            SwiftDownEditor(text: $note.content)
                .padding(20)
                .onChange(of: note.content) { _, _ in
                    viewModel.updateNote(note)
                }
                .onChange(of: note.title) { _, _ in
                    viewModel.updateNote(note)
                }
        }
        .sheet(isPresented: $showTagSheet) {
            VStack(spacing: 20) {
                Text("Manage Tags")
                    .font(.headline)
                
                Divider()
                
                HStack {
                    TextField("Add tag...", text: $newTagName)
                        .textFieldStyle(.roundedBorder)
                    Button("Add") {
                        if !newTagName.isEmpty {
                            viewModel.addTag(newTagName, to: note)
                            newTagName = ""
                        }
                    }
                    .buttonStyle(.borderedProminent)
                }
                
                if !noteTags.isEmpty {
                    Divider()
                    Text("Current Tags")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                    FlowLayout(spacing: 8) {
                        ForEach(noteTags, id: \.id) { tag in
                            HStack(spacing: 4) {
                                Text(tag.name)
                                Button {
                                    viewModel.removeTag(tag, from: note)
                                } label: {
                                    Image(systemName: "xmark.circle.fill")
                                }
                            }
                            .font(.callout)
                            .padding(.horizontal, 12)
                            .padding(.vertical, 6)
                            .background(Color("AccentColor").opacity(0.15))
                            .foregroundStyle(Color("AccentColor"))
                            .clipShape(Capsule())
                        }
                    }
                }
                
                Spacer()
            }
            .padding(20)
            .frame(height: 300)
        }
    }
}

struct EmptyEditorView: View {
    var body: some View {
        VStack(spacing: 20) {
            Image(systemName: "note.text")
                .font(.system(size: 64))
                .foregroundStyle(.secondary.opacity(0.5))
            Text("Select a note")
                .font(.title2)
                .foregroundStyle(.secondary)
            Text("or create a new one to get started")
                .font(.subheadline)
                .foregroundStyle(.tertiary)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

struct FlowLayout: Layout {
    var spacing: CGFloat = 8
    
    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let result = FlowResult(
            in: proposal.replacingUnspecifiedDimensions().width,
            subviews: subviews,
            spacing: spacing
        )
        return result.size
    }
    
    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        let result = FlowResult(
            in: bounds.width,
            subviews: subviews,
            spacing: spacing
        )
        for (index, subview) in subviews.enumerated() {
            subview.place(at: CGPoint(x: bounds.minX + result.positions[index].x, y: bounds.minY + result.positions[index].y), proposal: .unspecified)
        }
    }
    
    struct FlowResult {
        var size: CGSize = .zero
        var positions: [CGPoint] = []
        
        init(in maxWidth: CGFloat, subviews: Subviews, spacing: CGFloat) {
            var x: CGFloat = 0
            var y: CGFloat = 0
            var rowHeight: CGFloat = 0
            
            for subview in subviews {
                let size = subview.sizeThatFits(.unspecified)
                if x + size.width > maxWidth && x > 0 {
                    x = 0
                    y += rowHeight + spacing
                    rowHeight = 0
                }
                positions.append(CGPoint(x: x, y: y))
                rowHeight = max(rowHeight, size.height)
                x += size.width + spacing
                self.size.width = max(self.size.width, x)
            }
            self.size.height = y + rowHeight
        }
    }
}
