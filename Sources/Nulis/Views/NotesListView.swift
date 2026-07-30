import SwiftUI

struct NotesListView: View {
    @ObservedObject var viewModel: NotesViewModel
    @State private var showingExport = false
    
    var body: some View {
        VStack(spacing: 0) {
            VStack(spacing: 12) {
                HStack {
                    Image(systemName: "magnifyingglass")
                        .foregroundStyle(.secondary)
                    TextField("Search notes...", text: $viewModel.searchText)
                        .textFieldStyle(.plain)
                }
                .padding(10)
                .background(Color("CardColor"))
                .clipShape(RoundedRectangle(cornerRadius: 10))
                
                HStack {
                    Text("\(viewModel.filteredNotes.count) notes")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    Spacer()
                    Menu {
                        ForEach(NotesViewModel.SortOrder.allCases, id: \.self) { order in
                            Button {
                                viewModel.sortOrder = order
                            } label: {
                                HStack {
                                    Text(order.rawValue)
                                    if viewModel.sortOrder == order {
                                        Image(systemName: "checkmark")
                                    }
                                }
                            }
                        }
                    } label: {
                        Image(systemName: "arrow.up.arrow.down")
                            .font(.caption)
                    }
                }
            }
            .padding(16)
            
            Divider()
            
            if viewModel.filteredNotes.isEmpty {
                EmptyNotesView()
            } else {
                ScrollView {
                    LazyVStack(spacing: 8) {
                        ForEach(viewModel.filteredNotes) { note in
                            NoteRowView(note: note, viewModel: viewModel)
                                .onTapGesture {
                                    viewModel.selectedNote = note
                                }
                        }
                    }
                    .padding(16)
                }
            }
        }
        .frame(minWidth: 250)
    }
}

struct NoteRowView: View {
    let note: Note
    @ObservedObject var viewModel: NotesViewModel
    
    var noteTags: [Tag] {
        viewModel.noteTags(for: note)
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text(note.title.isEmpty ? "Untitled" : note.title)
                    .font(.headline)
                    .lineLimit(1)
                Spacer()
                Text(note.updatedAt, style: .relative)
                    .font(.caption2)
                    .foregroundStyle(.tertiary)
            }
            
            if !note.content.isEmpty {
                Text(note.preview)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .lineLimit(2)
            }
            
            if !noteTags.isEmpty {
                HStack(spacing: 6) {
                    ForEach(noteTags.prefix(3), id: \.id) { tag in
                        Text(tag.name)
                            .font(.caption2)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 3)
                            .background(Color("AccentColor").opacity(0.15))
                            .foregroundStyle(Color("AccentColor"))
                            .clipShape(Capsule())
                    }
                    if noteTags.count > 3 {
                        Text("+\(noteTags.count - 3)")
                            .font(.caption2)
                            .foregroundStyle(.secondary)
                    }
                }
            }
        }
        .padding(14)
        .background(Color("CardColor"))
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }
}

struct EmptyNotesView: View {
    var body: some View {
        VStack(spacing: 16) {
            Image(systemName: "note.text")
                .font(.system(size: 48))
                .foregroundStyle(.secondary)
            Text("No notes")
                .font(.headline)
            Text("Create a new note to get started")
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}
