import Foundation

public struct LedgerTextParser: Sendable {
    private struct AmountCandidate {
        let amount: Decimal
        let range: NSRange
        let score: Int
    }

    private let now: @Sendable () -> Date
    private let calendar: Calendar
    private let classifier: CategoryClassifier

    public init(
        calendar: Calendar = Calendar(identifier: .gregorian),
        now: @escaping @Sendable () -> Date = { Date() },
        merchantCategoryPreferences: [String: String] = [:]
    ) {
        self.calendar = calendar
        self.now = now
        self.classifier = CategoryClassifier(merchantCategoryPreferences: merchantCategoryPreferences)
    }

    public func parse(_ rawText: String, source: EntrySource) -> ParsedLedgerEntry {
        let text = rawText.trimmingCharacters(in: .whitespacesAndNewlines)
        let candidates = amountCandidates(in: text)
        let amount = candidates.max { $0.score < $1.score }
        let transactionDate = parseDate(in: text)
        let merchant = extractMerchant(from: text, amountRanges: candidates.map(\.range))
        let (category, categoryConfidence) = classifier.classify(text: text, merchant: merchant)
        let needsCategoryConfirmation = category == .other || categoryConfidence < 0.65

        let confidence = confidenceScore(
            hasAmount: amount != nil,
            hasMerchant: merchant?.isEmpty == false,
            categoryConfidence: categoryConfidence,
            amountCandidateCount: candidates.count
        )
        let status: ParseStatus
        if amount == nil {
            status = .needsAmount
        } else if needsCategoryConfirmation {
            status = .needsConfirmation
        } else if confidence >= 0.78 {
            status = .complete
        } else {
            status = .needsConfirmation
        }

        return ParsedLedgerEntry(
            amount: amount?.amount,
            categoryID: category.id,
            categoryConfidence: categoryConfidence,
            merchant: merchant,
            transactionDate: transactionDate,
            note: makeNote(from: text, merchant: merchant),
            source: source,
            originalText: text,
            confidence: confidence,
            status: status,
            candidateAmounts: candidates.map(\.amount)
        )
    }

    private func amountCandidates(in text: String) -> [AmountCandidate] {
        let pattern = #"(?:(¥|￥)\s*)?([0-9]+(?:\.[0-9]{1,2})?)\s*(元|块|人民币)?"#
        guard let regex = try? NSRegularExpression(pattern: pattern) else { return [] }
        let nsText = text as NSString
        return regex.matches(in: text, range: NSRange(location: 0, length: nsText.length)).compactMap { match in
            let number = nsText.substring(with: match.range(at: 2))
            guard let amount = Decimal(string: number), amount > 0 else { return nil }
            let after = match.range.location + match.range.length < nsText.length
                ? nsText.substring(with: NSRange(location: match.range.location + match.range.length, length: 1))
                : ""
            let beforeStart = max(0, match.range.location - 8)
            let before = nsText.substring(with: NSRange(location: beforeStart, length: match.range.location - beforeStart))
            let fullMatch = nsText.substring(with: match.range)

            let isLikelyDate = after == "月" || after == "日"
            if isLikelyDate, !fullMatch.contains("元"), !fullMatch.contains("¥"), !fullMatch.contains("￥") {
                return nil
            }

            var score = 1
            if fullMatch.contains("元") || fullMatch.contains("块") || fullMatch.contains("¥") || fullMatch.contains("￥") {
                score += 2
            }
            if ["实付", "支付", "消费", "扣款", "交易金额", "付款", "花费", "支出", "付了"].contains(where: { before.contains($0) }) {
                score += 5
            }
            if ["优惠", "红包", "积分", "减免", "原价"].contains(where: { before.contains($0) }) {
                score -= 3
            }
            return AmountCandidate(amount: amount, range: match.range, score: score)
        }
    }

    private func parseDate(in text: String) -> Date {
        let today = now()
        if text.contains("前天") {
            return calendar.date(byAdding: .day, value: -2, to: today) ?? today
        }
        if text.contains("昨天") {
            return calendar.date(byAdding: .day, value: -1, to: today) ?? today
        }
        if let explicit = matchDate(pattern: #"(\d{4})[-/](\d{1,2})[-/](\d{1,2})"#, in: text, hasYear: true) {
            return explicit
        }
        if let monthDay = matchDate(pattern: #"(\d{1,2})月(\d{1,2})日?"#, in: text, hasYear: false) {
            return monthDay
        }
        if let lastWeekday = parseLastWeekday(in: text) {
            return lastWeekday
        }
        return today
    }

    private func matchDate(pattern: String, in text: String, hasYear: Bool) -> Date? {
        guard let regex = try? NSRegularExpression(pattern: pattern),
              let match = regex.firstMatch(in: text, range: NSRange(location: 0, length: (text as NSString).length)) else {
            return nil
        }
        let nsText = text as NSString
        let current = calendar.dateComponents([.year], from: now())
        let year: Int
        let monthIndex: Int
        let dayIndex: Int
        if hasYear {
            year = Int(nsText.substring(with: match.range(at: 1))) ?? current.year ?? 2026
            monthIndex = 2
            dayIndex = 3
        } else {
            year = current.year ?? 2026
            monthIndex = 1
            dayIndex = 2
        }
        let month = Int(nsText.substring(with: match.range(at: monthIndex))) ?? 1
        let day = Int(nsText.substring(with: match.range(at: dayIndex))) ?? 1
        return DateComponents(calendar: calendar, year: year, month: month, day: day).date
    }

    private func parseLastWeekday(in text: String) -> Date? {
        guard text.contains("上周") else { return nil }
        let mapping: [String: Int] = ["日": 1, "天": 1, "一": 2, "二": 3, "三": 4, "四": 5, "五": 6, "六": 7]
        guard let target = mapping.first(where: { text.contains("上周\($0.key)") })?.value else { return nil }
        let today = now()
        let weekday = calendar.component(.weekday, from: today)
        let daysBack = 7 + ((weekday - target + 7) % 7)
        return calendar.date(byAdding: .day, value: -daysBack, to: today)
    }

    private func extractMerchant(from text: String, amountRanges: [NSRange]) -> String? {
        var cleaned = text as NSString
        let sortedRanges = amountRanges.sorted { $0.location > $1.location }
        let mutable = NSMutableString(string: cleaned)
        for range in sortedRanges where range.location + range.length <= mutable.length {
            mutable.replaceCharacters(in: range, with: "")
        }
        let datePatterns = [
            #"今天|昨天|前天|上周[一二三四五六日天]"#,
            #"\d{4}[-/]\d{1,2}[-/]\d{1,2}"#,
            #"\d{1,2}月\d{1,2}日?"#
        ]
        for pattern in datePatterns {
            if let regex = try? NSRegularExpression(pattern: pattern) {
                regex.replaceMatches(in: mutable, range: NSRange(location: 0, length: mutable.length), withTemplate: "")
            }
        }
        cleaned = mutable
        let words = cleaned
            .replacingOccurrences(of: "人民币", with: "")
            .replacingOccurrences(of: "元", with: "")
            .replacingOccurrences(of: "块", with: "")
            .replacingOccurrences(of: "订单", with: "")
            .replacingOccurrences(of: "实付", with: "")
            .replacingOccurrences(of: "支付", with: "")
            .replacingOccurrences(of: "消费", with: "")
            .components(separatedBy: CharacterSet(charactersIn: " ，,。；;：:\n\t"))
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { !$0.isEmpty && !["原价", "优惠", "红包", "交易金额"].contains($0) }

        return words.first.map { String($0.prefix(16)) }
    }

    private func makeNote(from text: String, merchant: String?) -> String? {
        guard let merchant, !merchant.isEmpty else { return text.isEmpty ? nil : text }
        return text == merchant ? nil : text
    }

    private func confidenceScore(
        hasAmount: Bool,
        hasMerchant: Bool,
        categoryConfidence: Double,
        amountCandidateCount: Int
    ) -> Double {
        guard hasAmount else { return 0.2 }
        var confidence = 0.5
        if hasMerchant { confidence += 0.18 }
        confidence += min(categoryConfidence, 1) * 0.25
        if amountCandidateCount > 1 { confidence -= 0.08 }
        return min(max(confidence, 0), 1)
    }
}
