import Foundation
import SwiftUI
import Combine

@MainActor
final class NotesViewModel: ObservableObject {
    @Published var selectedNote: Note?
    @Published var selectedTag: Tag?
    @Published var searchText: String = ""
    @Published var sortOrder: SortOrder = .updatedAt
    @Published var notes: [Note] = []
    @Published var tags: [Tag] = []
    @Published var isLoading: Bool = false
    @Published var errorMessage: String?
    
    enum SortOrder: String, CaseIterable {
        case updatedAt = "Last Updated"
        case createdAt = "Created"
        case title = "Title"
    }
    
    private let storage = FileStorageService.shared
    
    var filteredNotes: [Note] {
        var result = notes
        
        if let tag = selectedTag {
            result = result.filter { $0.tagIds.contains(tag.id) }
        }
        
        if !searchText.isEmpty {
            let search = searchText.lowercased()
            result = result.filter { note in
                note.title.lowercased().contains(search) ||
                note.content.lowercased().contains(search) ||
                hasTagMatching(search, in: note)
            }
        }
        
        switch sortOrder {
        case .updatedAt:
            result.sort { $0.updatedAt > $1.updatedAt }
        case .createdAt:
            result.sort { $0.createdAt > $1.createdAt }
        case .title:
            result.sort { $0.title.localizedCaseInsensitiveCompare($1.title) == .orderedAscending }
        }
        
        return result
    }
    
    var rootTags: [Tag] {
        tags.filter { $0.parentTagId == nil }.sorted { $0.name < $1.name }
    }
    
    init() {
        Task {
            await loadData()
        }
    }
    
    func loadData() async {
        isLoading = true
        do {
            let data = await storage.loadData()
            notes = data.notes
            tags = data.tags
        }
        isLoading = false
    }
    
    func createNote(title: String = "Untitled", content: String = "") {
        let newNote = Note(title: title, content: content)
        
        Task {
            do {
                try await storage.addNote(newNote)
                await loadData()
                if let savedNote = notes.first(where: { $0.title == title && $0.content == content }) {
                    selectedNote = savedNote
                }
            } catch {
                errorMessage = error.localizedDescription
            }
        }
    }
    
    func updateNote(_ note: Note) {
        Task {
            do {
                try await storage.updateNote(note)
                await loadData()
            } catch {
                errorMessage = error.localizedDescription
            }
        }
    }
    
    func deleteNote(_ note: Note) {
        Task {
            do {
                try await storage.deleteNote(note)
                await loadData()
                if selectedNote?.id == note.id {
                    selectedNote = nil
                }
            } catch {
                errorMessage = error.localizedDescription
            }
        }
    }
    
    func addTag(_ tagName: String, to note: Note) {
        Task {
            do {
                var existingTag = tags.first { $0.name == tagName }
                if existingTag == nil {
                    existingTag = await storage.createTag(name: tagName)
                }
                if let tag = existingTag {
                    try await storage.addTag(tag.id, to: note.id)
                    await loadData()
                }
            } catch {
                errorMessage = error.localizedDescription
            }
        }
    }
    
    func removeTag(_ tag: Tag, from note: Note) {
        Task {
            do {
                try await storage.removeTag(tag.id, from: note.id)
                await loadData()
            } catch {
                errorMessage = error.localizedDescription
            }
        }
    }
    
    func createTag(name: String, parent: Tag? = nil) {
        Task {
            _ = await storage.createTag(name: name, parentTagId: parent?.id)
            await loadData()
        }
    }
    
    func deleteTag(_ tag: Tag) {
        Task {
            do {
                try await storage.deleteTag(tag)
                await loadData()
            } catch {
                errorMessage = error.localizedDescription
            }
        }
    }
    
    func exportNote(_ note: Note, format: ExportFormat) async -> String {
        await storage.exportNote(note, format: format)
    }
    
    func noteTags(for note: Note) -> [Tag] {
        tags.filter { note.tagIds.contains($0.id) }
    }
    
    private func hasTagMatching(_ search: String, in note: Note) -> Bool {
        let noteTags = tags.filter { note.tagIds.contains($0.id) }
        return noteTags.contains { $0.name.lowercased().contains(search) }
    }
    
    func tag(for id: UUID) -> Tag? {
        tags.first { $0.id == id }
    }
}
