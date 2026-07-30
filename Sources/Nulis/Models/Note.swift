import Foundation

struct Note: Identifiable, Codable, Equatable, Hashable {
    var id: UUID
    var title: String
    var content: String
    var tagIds: [UUID]
    var createdAt: Date
    var updatedAt: Date
    
    init(id: UUID = UUID(), title: String, content: String = "", tagIds: [UUID] = []) {
        self.id = id
        self.title = title
        self.content = content
        self.tagIds = tagIds
        self.createdAt = .now
        self.updatedAt = .now
    }
    
    var preview: String {
        let maxLength = 100
        if content.count <= maxLength {
            return content.isEmpty ? "No content" : content
        }
        return String(content.prefix(maxLength)) + "..."
    }
    
    var wordCount: Int {
        content.split(separator: " ").count
    }
    
    static func == (lhs: Note, rhs: Note) -> Bool {
        lhs.id == rhs.id
    }
    
    func hash(into hasher: inout Hasher) {
        hasher.combine(id)
    }
}

struct Tag: Identifiable, Codable, Equatable, Hashable {
    var id: UUID
    var name: String
    var parentTagId: UUID?
    
    init(id: UUID = UUID(), name: String, parentTagId: UUID? = nil) {
        self.id = id
        self.name = name
        self.parentTagId = parentTagId
    }
    
    var displayName: String {
        name
    }
    
    func hash(into hasher: inout Hasher) {
        hasher.combine(id)
    }
}

struct NotesData: Codable {
    var notes: [Note]
    var tags: [Tag]
    var version: Int
    
    init(notes: [Note] = [], tags: [Tag] = [], version: Int = 1) {
        self.notes = notes
        self.tags = tags
        self.version = version
    }
}
