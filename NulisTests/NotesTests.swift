import XCTest
@testable import Nulis

final class NoteTests: XCTestCase {
    
    func testNoteCreation() {
        let note = Note(title: "Test Note", content: "Test content")
        
        XCTAssertFalse(note.title.isEmpty)
        XCTAssertEqual(note.title, "Test Note")
        XCTAssertEqual(note.content, "Test content")
        XCTAssertNotNil(note.id)
        XCTAssertNotNil(note.createdAt)
        XCTAssertNotNil(note.updatedAt)
    }
    
    func testNotePreview() {
        let shortContent = "Short"
        let note1 = Note(title: "Test", content: shortContent)
        XCTAssertEqual(note1.preview, shortContent)
        
        let longContent = String(repeating: "a", count: 150)
        let note2 = Note(title: "Test", content: longContent)
        XCTAssertEqual(note2.preview.count, 103) // 100 + "..."
    }
    
    func testWordCount() {
        let note = Note(title: "Test", content: "one two three four five")
        XCTAssertEqual(note.wordCount, 5)
    }
}

final class TagTests: XCTestCase {
    
    func testTagCreation() {
        let tag = Tag(name: "TestTag")
        
        XCTAssertEqual(tag.name, "TestTag")
        XCTAssertNil(tag.parentTag)
        XCTAssertTrue(tag.childTags.isEmpty)
        XCTAssertTrue(tag.notes.isEmpty)
    }
    
    func testTagDisplayName() {
        let parent = Tag(name: "Parent")
        let child = Tag(name: "Child", parentTag: parent)
        
        XCTAssertEqual(parent.displayName, "Parent")
        XCTAssertEqual(child.displayName, "Parent/Child")
    }
    
    func testTagFullPath() {
        let grandparent = Tag(name: "Grandparent")
        let parent = Tag(name: "Parent", parentTag: grandparent)
        let child = Tag(name: "Child", parentTag: parent)
        
        XCTAssertEqual(grandparent.fullPath, "Grandparent")
        XCTAssertEqual(parent.fullPath, "Grandparent/Parent")
        XCTAssertEqual(child.fullPath, "Grandparent/Parent/Child")
    }
}

final class ExportServiceTests: XCTestCase {
    
    func testExportMarkdown() {
        let note = Note(title: "Test", content: "# Heading\n\nSome content")
        let result = ExportService.shared.export(note: note, format: .markdown)
        
        XCTAssertEqual(result, "# Heading\n\nSome content")
    }
    
    func testExportText() {
        let note = Note(title: "Test", content: "Some content")
        let result = ExportService.shared.export(note: note, format: .text)
        
        XCTAssertTrue(result.contains("Test"))
        XCTAssertTrue(result.contains("Some content"))
        XCTAssertTrue(result.contains("======="))
    }
    
    func testExportHtmlContainsDoctype() {
        let note = Note(title: "Test", content: "Content")
        let result = ExportService.shared.export(note: note, format: .html)
        
        XCTAssertTrue(result.contains("<!DOCTYPE html>"))
        XCTAssertTrue(result.contains("<html"))
        XCTAssertTrue(result.contains("</html>"))
    }
}
