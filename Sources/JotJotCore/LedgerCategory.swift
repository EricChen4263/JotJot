import Foundation

public enum LedgerCategory: String, CaseIterable, Codable, Identifiable, Sendable {
    case food
    case transport
    case shopping
    case entertainment
    case housing
    case medical
    case education
    case travel
    case digital
    case daily
    case other

    public var id: String { rawValue }

    public var displayName: String {
        switch self {
        case .food: "餐饮"
        case .transport: "交通"
        case .shopping: "购物"
        case .entertainment: "娱乐"
        case .housing: "住房"
        case .medical: "医疗"
        case .education: "教育"
        case .travel: "旅行"
        case .digital: "数码"
        case .daily: "日用"
        case .other: "其他"
        }
    }

    public var systemImage: String {
        switch self {
        case .food: "fork.knife"
        case .transport: "tram.fill"
        case .shopping: "bag"
        case .entertainment: "sparkles"
        case .housing: "house"
        case .medical: "cross.case"
        case .education: "book"
        case .travel: "airplane"
        case .digital: "desktopcomputer"
        case .daily: "leaf"
        case .other: "ellipsis.circle"
        }
    }

    public static func category(for id: String) -> LedgerCategory? {
        allCases.first { $0.id == id }
    }
}

public struct CategoryClassifier: Sendable {
    private let merchantCategoryPreferences: [String: String]

    public init(merchantCategoryPreferences: [String: String] = [:]) {
        self.merchantCategoryPreferences = merchantCategoryPreferences
    }

    public func classify(text: String, merchant: String?) -> (LedgerCategory, Double) {
        if let merchant,
           let preferredID = merchantCategoryPreferences[Self.normalize(merchant)],
           let preferred = LedgerCategory.category(for: preferredID) {
            return (preferred, 1)
        }

        let haystack = "\(merchant ?? "") \(text)".lowercased()
        for rule in Self.rules {
            if rule.keywords.contains(where: { haystack.localizedCaseInsensitiveContains($0) }) {
                return (rule.category, 0.86)
            }
        }
        return (.other, 0.45)
    }

    public static func normalize(_ merchant: String) -> String {
        merchant
            .trimmingCharacters(in: .whitespacesAndNewlines)
            .lowercased()
    }

    private static let rules: [(category: LedgerCategory, keywords: [String])] = [
        (.food, ["星巴克", "咖啡", "午饭", "晚饭", "早餐", "餐", "饭", "美团", "饿了么", "麦当劳", "肯德基", "奶茶", "面包", "便利店"]),
        (.transport, ["地铁", "公交", "滴滴", "打车", "出租车", "高铁", "火车", "停车", "加油", "充电"]),
        (.shopping, ["淘宝", "天猫", "京东", "拼多多", "购物", "衣服", "鞋", "优衣库", "商场"]),
        (.entertainment, ["电影", "游戏", "演出", "音乐", "会员", "剧本", "ktv", "酒吧"]),
        (.housing, ["房租", "物业", "水费", "电费", "燃气", "宽带", "维修"]),
        (.medical, ["医院", "药", "门诊", "挂号", "体检", "牙科"]),
        (.education, ["课程", "书", "学费", "培训", "考试"]),
        (.travel, ["酒店", "机票", "旅行", "景区", "民宿"]),
        (.digital, ["apple", "苹果", "app store", "数码", "手机", "电脑", "耳机"]),
        (.daily, ["日用", "超市", "纸巾", "洗衣", "清洁", "家居"])
    ]
}
