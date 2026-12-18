import Foundation
import Testing
@testable import Ember

/// Removing and clearing, with Settings → Shelf → "Removing a file moves it to the Trash"
/// off and on. The Trash is stood in for, so no test file reaches the real one.
struct ShelfModelTests {
    /// A new folder with one file per name.
    private func files(_ names: String...) throws -> [URL] {
        let folder = FileManager.default.temporaryDirectory.appending(path: "ShelfModelTests-\(UUID().uuidString)")
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        return try names.map { name in
            let url = folder.appending(path: name)
            try Data("shelf".utf8).write(to: url)
            return url
        }
    }

    private func names(_ urls: [URL]) -> Set<String> { Set(urls.map(\.lastPathComponent)) }

    @Test func removingOnlyTakesTheItemOffTheShelfUnlessTrashingIsChosen() throws {
        var trashed: [URL] = []
        let model = ShelfModel(trash: { trashed.append($0) })
        model.add(try files("a.txt"))
        model.remove([try #require(model.items.first).id])
        #expect(model.items.isEmpty)
        #expect(trashed.isEmpty)
    }

    @Test func removingWithTrashingMovesTheFilesToTheTrash() throws {
        var trashed: [URL] = []
        let model = ShelfModel(trash: { trashed.append($0) })
        model.add(try files("a.txt", "b.txt", "c.txt"))
        let gone = Set(model.items.filter { $0.name != "b.txt" }.map(\.id))
        model.remove(gone, trashing: true)
        #expect(names(trashed) == ["a.txt", "c.txt"])
        #expect(model.items.map(\.name) == ["b.txt"])
    }

    @Test func clearingWithTrashingMovesEveryFileThereToTheTrash() throws {
        var trashed: [URL] = []
        let model = ShelfModel(trash: { trashed.append($0) })
        let urls = try files("a.txt", "b.txt")
        model.add(urls)
        model.clear()
        #expect(trashed.isEmpty)
        model.add(urls)
        // A file already deleted is missing: it only leaves the shelf.
        try FileManager.default.removeItem(at: urls[0])
        model.clear(trashing: true)
        #expect(names(trashed) == ["b.txt"])
        #expect(model.items.isEmpty)
    }
}
