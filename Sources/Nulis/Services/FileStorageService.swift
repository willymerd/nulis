import Foundation

actor FileStorageService {
    static let shared = FileStorageService()
    
    private let fileManager = FileManager.default
    private let encoder = JSONEncoder()
    private let decoder = JSONDecoder()
    
    private var documentsDirectory: URL {
        fileManager.urls(for: .documentDirectory, in: .userDomainMask)[0]
    }
    
    private var notesFileURL: URL {
        documentsDirectory.appendingPathComponent("nulis_data.json")
    }
    
    private var iCloudContainerURL: URL? {
        fileManager.url(forUbiquityContainerIdentifier: "iCloud.com.nulis.app")
    }
    
    private init() {
        encoder.outputFormatting = .prettyPrinted
        encoder.dateEncodingStrategy = .iso8601
        decoder.dateDecodingStrategy = .iso8601
    }
    
    func loadData() -> NotesData {
        guard fileManager.fileExists(atPath: notesFileURL.path) else {
            return NotesData()
        }
        
        do {
            let data = try Data(contentsOf: notesFileURL)
            return try decoder.decode(NotesData.self, from: data)
        } catch {
            print("Error loading data: \(error)")
            return NotesData()
        }
    }
    
    func saveData(_ data: NotesData) throws {
        let data = try encoder.encode(data)
        try data.write(to: notesFileURL, options: .atomic)
        
        if let iCloudURL = iCloudContainerURL {
            let iCloudNotesURL = iCloudURL.appendingPathComponent("Documents/nulis_data.json")
            try? fileManager.createDirectory(at: iCloudNotesURL.deletingLastPathComponent(), withIntermediateDirectories: true)
            try? data.write(to: iCloudNotesURL, options: .atomic)
        }
    }
    
    func createNote(title: String = "Untitled", content: String = "") -> Note {
        Note(title: title, content: content)
    }
    
    func addNote(_ note: Note) throws {
        var data = loadData()
        data.notes.insert(note, at: 0)
        try saveData(data)
    }
    
    func updateNote(_ note: Note) throws {
        var data = loadData()
        if let index = data.notes.firstIndex(where: { $0.id == note.id }) {
            var updatedNote = note
            updatedNote.updatedAt = .now
            data.notes[index] = updatedNote
            try saveData(data)
        }
    }
    
    func deleteNote(_ note: Note) throws {
        var data = loadData()
        data.notes.removeAll { $0.id == note.id }
        try saveData(data)
    }
    
    func createTag(name: String, parentTagId: UUID? = nil) -> Tag {
        var data = loadData()
        let tag = Tag(name: name, parentTagId: parentTagId)
        data.tags.append(tag)
        try? saveData(data)
        return tag
    }
    
    func deleteTag(_ tag: Tag) throws {
        var data = loadData()
        data.tags.removeAll { $0.id == tag.id }
        data.notes.forEach { note in
            if note.tagIds.contains(tag.id) {
                var updatedNote = note
                updatedNote.tagIds.removeAll { $0 == tag.id }
                try? updateNote(updatedNote)
            }
        }
        try saveData(data)
    }
    
    func addTag(_ tagId: UUID, to noteId: UUID) throws {
        var data = loadData()
        if let noteIndex = data.notes.firstIndex(where: { $0.id == noteId }) {
            if !data.notes[noteIndex].tagIds.contains(tagId) {
                data.notes[noteIndex].tagIds.append(tagId)
                data.notes[noteIndex].updatedAt = .now
                try saveData(data)
            }
        }
    }
    
    func removeTag(_ tagId: UUID, from noteId: UUID) throws {
        var data = loadData()
        if let noteIndex = data.notes.firstIndex(where: { $0.id == noteId }) {
            data.notes[noteIndex].tagIds.removeAll { $0 == tagId }
            data.notes[noteIndex].updatedAt = .now
            try saveData(data)
        }
    }
    
    func exportNote(_ note: Note, format: ExportFormat) -> String {
        switch format {
        case .markdown:
            return note.content
        case .text:
            return """
            \(note.title)
            \(String(repeating: "=", count: note.title.count))
            
            Created: \(note.createdAt.formatted(date: .abbreviated, time: .shortened))
            Updated: \(note.updatedAt.formatted(date: .abbreviated, time: .shortened))
            
            \(note.content)
            """
        case .html:
            return htmlFromMarkdown(note)
        }
    }
    
    private func htmlFromMarkdown(_ note: Note) -> String {
        var html = """
        <!DOCTYPE html>
        <html lang="en">
        <head>
            <meta charset="UTF-8">
            <meta name="viewport" content="width=device-width, initial-scale=1.0">
            <title>\(escapeHtml(note.title))</title>
            <style>
                body {
                    font-family: -apple-system, BlinkMacSystemFont, 'Segoe UI', Roboto, sans-serif;
                    max-width: 800px;
                    margin: 40px auto;
                    padding: 20px;
                    line-height: 1.6;
                }
                h1 { font-size: 2em; margin-bottom: 0.5em; }
                h2 { font-size: 1.5em; margin-top: 1.5em; }
                code { background: #f4f4f4; padding: 2px 6px; border-radius: 4px; }
                pre { background: #f4f4f4; padding: 16px; border-radius: 8px; overflow-x: auto; }
                blockquote { border-left: 4px solid #ddd; margin: 0; padding-left: 16px; color: #666; }
            </style>
        </head>
        <body>
        <h1>\(escapeHtml(note.title))</h1>
        <p><em>Created: \(note.createdAt.formatted()) | Updated: \(note.updatedAt.formatted())</em></p>
        """
        
        html += processMarkdown(note.content)
        
        html += """
        </body>
        </html>
        """
        
        return html
    }
    
    private func processMarkdown(_ content: String) -> String {
        var result = escapeHtml(content)
        
        let patterns: [(String, String)] = [
            ("### (.*?)\\n", "<h3>$1</h3>"),
            ("## (.*?)\\n", "<h2>$1</h2>"),
            ("# (.*?)\\n", "<h1>$1</h1>"),
            ("> (.*?)\\n", "<blockquote>$1</blockquote>"),
            ("- (.*?)\\n", "<li>$1</li>"),
            ("`([^`]+)`", "<code>$1</code>"),
            ("\\[([^\\]]+)\\]\\(([^\\)]+)\\)", "<a href=\"$2\">$1</a>")
        ]
        
        for (pattern, replacement) in patterns {
            if let regex = try? NSRegularExpression(pattern: pattern, options: []) {
                result = regex.stringByReplacingMatches(
                    in: result,
                    options: [],
                    range: NSRange(result.startIndex..., in: result),
                    withTemplate: replacement
                )
            }
        }
        
        result = result.replacingOccurrences(of: "\n", with: "<br>")
        
        return result
    }
    
    private func escapeHtml(_ string: String) -> String {
        var result = string
        result = result.replacingOccurrences(of: "&", with: "&amp;")
        result = result.replacingOccurrences(of: "<", with: "&lt;")
        result = result.replacingOccurrences(of: ">", with: "&gt;")
        result = result.replacingOccurrences(of: "\"", with: "&quot;")
        return result
    }
}

enum ExportFormat: String, CaseIterable {
    case markdown = "md"
    case text = "txt"
    case html = "html"
    
    var displayName: String {
        switch self {
        case .markdown: return "Markdown (.md)"
        case .text: return "Plain Text (.txt)"
        case .html: return "HTML (.html)"
        }
    }
}
