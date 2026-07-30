import SwiftUI

struct SidebarView: View {
    @ObservedObject var viewModel: NotesViewModel
    @State private var showingNewTagSheet = false
    @State private var newTagName = ""
    
    var body: some View {
        VStack(spacing: 0) {
            VStack(spacing: 12) {
                HStack {
                    Image(systemName: "note.text")
                        .font(.title2)
                        .foregroundStyle(Color("AccentColor"))
                    Text("Nulis")
                        .font(.title2)
                        .fontWeight(.semibold)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, 16)
                .padding(.top, 20)
                
                Button {
                    viewModel.createNote()
                } label: {
                    HStack {
                        Image(systemName: "plus.circle.fill")
                        Text("New Note")
                    }
                    .font(.subheadline.weight(.medium))
                    .foregroundStyle(.white)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 10)
                    .background(Color("AccentColor"))
                    .clipShape(Capsule())
                }
                .buttonStyle(.plain)
                .padding(.horizontal, 16)
            }
            
            Divider()
                .padding(.vertical, 12)
            
            ScrollView {
                VStack(alignment: .leading, spacing: 4) {
                    Button {
                        viewModel.selectedTag = nil
                    } label: {
                        HStack {
                            Image(systemName: "tray.full")
                                .foregroundStyle(.secondary)
                            Text("All Notes")
                                .foregroundStyle(viewModel.selectedTag == nil ? .primary : .secondary)
                            Spacer()
                            Text("\(viewModel.notes.count)")
                                .font(.caption)
                                .foregroundStyle(.tertiary)
                        }
                        .font(.subheadline)
                        .padding(.horizontal, 16)
                        .padding(.vertical, 8)
                    }
                    .buttonStyle(.plain)
                    
                    Text("Tags")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(.secondary)
                        .padding(.horizontal, 16)
                        .padding(.top, 8)
                        .padding(.bottom, 4)
                    
                    ForEach(viewModel.rootTags) { tag in
                        TagRowView(tag: tag, viewModel: viewModel)
                    }
                    
                    Button {
                        showingNewTagSheet = true
                    } label: {
                        HStack {
                            Image(systemName: "plus")
                            Text("New Tag")
                        }
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                        .padding(.horizontal, 16)
                        .padding(.vertical, 8)
                    }
                    .buttonStyle(.plain)
                }
            }
            
            Spacer()
            
            ThemeToggle()
                .padding(16)
        }
        .frame(width: 220)
        .background(Color("BackgroundColor").opacity(0.95))
        .sheet(isPresented: $showingNewTagSheet) {
            NewTagSheet(newTagName: $newTagName) {
                if !newTagName.isEmpty {
                    viewModel.createTag(name: newTagName)
                    newTagName = ""
                }
            }
            .presentationDetents([.height(200)])
        }
    }
}

struct TagRowView: View {
    let tag: Tag
    @ObservedObject var viewModel: NotesViewModel
    
    var isSelected: Bool {
        viewModel.selectedTag?.id == tag.id
    }
    
    var tagNotesCount: Int {
        viewModel.notes.filter { $0.tagIds.contains(tag.id) }.count
    }
    
    var body: some View {
        Button {
            viewModel.selectedTag = tag
        } label: {
            HStack {
                Image(systemName: "tag.fill")
                    .foregroundStyle(Color("AccentColor"))
                    .font(.caption)
                Text(tag.displayName)
                    .foregroundStyle(isSelected ? .primary : .secondary)
                Spacer()
                Text("\(tagNotesCount)")
                    .font(.caption2)
                    .foregroundStyle(.tertiary)
            }
            .font(.subheadline)
            .padding(.horizontal, 16)
            .padding(.vertical, 6)
            .background(isSelected ? Color("AccentColor").opacity(0.1) : Color.clear)
            .clipShape(RoundedRectangle(cornerRadius: 6))
        }
        .buttonStyle(.plain)
    }
}

struct NewTagSheet: View {
    @Binding var newTagName: String
    let onCreate: () -> Void
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        VStack(spacing: 16) {
            Text("New Tag")
                .font(.headline)
            
            TextField("Tag name", text: $newTagName)
                .textFieldStyle(.roundedBorder)
                .autocorrectionDisabled()
            
            HStack {
                Button("Cancel") {
                    dismiss()
                }
                .keyboardShortcut(.cancelAction)
                
                Spacer()
                
                Button("Create") {
                    onCreate()
                    dismiss()
                }
                .keyboardShortcut(.defaultAction)
                .buttonStyle(.borderedProminent)
            }
        }
        .padding()
        .frame(width: 300)
    }
}

struct ThemeToggle: View {
    @AppStorage("darkMode") private var darkMode = true
    
    var body: some View {
        Button {
            darkMode.toggle()
        } label: {
            HStack {
                Image(systemName: darkMode ? "sun.max.fill" : "moon.fill")
                    .foregroundStyle(Color("AccentColor"))
                Text(darkMode ? "Light Mode" : "Dark Mode")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
        .buttonStyle(.plain)
    }
}
