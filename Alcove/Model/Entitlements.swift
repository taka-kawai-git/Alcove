import Foundation

/// 課金状態に応じた機能ゲート判定を一元化する型。
/// View側は判定ロジックを持たず、この型に問い合わせるだけにする。
struct Entitlements {
    /// 無料プランで使えるカテゴリ数の上限
    static let freeCategoryLimit = 7

    let isPremium: Bool

    // MARK: - Category

    /// ロック対象カテゴリのID集合。
    /// 配列の並び順に依存しないよう、常に createdAt 昇順の先頭 freeCategoryLimit 件を無料枠とする。
    func lockedCategoryIDs(in categories: [Category]) -> Set<UUID> {
        guard !isPremium else { return [] }
        let ordered = categories.sorted { $0.createdAt < $1.createdAt }
        return Set(ordered.dropFirst(Self.freeCategoryLimit).map(\.id))
    }

    func isLocked(_ category: Category, in categories: [Category]) -> Bool {
        lockedCategoryIDs(in: categories).contains(category.id)
    }

    /// 新しいカテゴリを追加できるか
    func canAddCategory(currentCount: Int) -> Bool {
        isPremium || currentCount < Self.freeCategoryLimit
    }

    // MARK: - Card Design

    func isLocked(design: CardDesign) -> Bool {
        !isPremium && !design.isFree
    }

    /// 永続化された designStyle 値からの判定。
    /// 不明な値（廃止済みスタイル等）はロックしない（表示側のフォールバックに委ねる）。
    func isLocked(designStyle: Int) -> Bool {
        guard let design = CardDesign(rawValue: designStyle) else { return false }
        return isLocked(design: design)
    }
}