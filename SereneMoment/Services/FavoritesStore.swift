import Foundation

/// Persists the user's saved wallpaper ids in `UserDefaults`.
@Observable
final class FavoritesStore {
    private let key = "serenemoment.favorites.v1"
    private(set) var ids: Set<String>

    init() {
        let saved = UserDefaults.standard.array(forKey: key) as? [String] ?? []
        ids = Set(saved)
    }

    func isFavorite(_ id: String) -> Bool { ids.contains(id) }

    func toggle(_ id: String) {
        if ids.contains(id) { ids.remove(id) } else { ids.insert(id) }
        UserDefaults.standard.set(Array(ids), forKey: key)
    }
}
