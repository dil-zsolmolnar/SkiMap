import Foundation

@MainActor
@Observable
final class SkiAreaMapStore {
    private(set) var skiAreas: [SkiArea.Item] = []

    private let repository: SkiAreaRepository

    init(repository: SkiAreaRepository) {
        self.repository = repository
    }

    func load() {
        skiAreas = repository.skiAreas
    }
}
