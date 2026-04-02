import Foundation

enum ProtocolSearchEngine {
    private static let synonymMap: [String: String] = [
        "mi": "heart attack",
        "acs": "chest pain",
        "cva": "stroke",
        "sob": "respiratory distress",
        "od": "overdose",
        "ams": "altered mental status",
        "copd": "asthma copd",
        "peds": "pediatric",
        "cp": "chest pain",
        "cardiac": "cardiac arrest"
    ]

    static func search(_ protocols: [EMSProtocol], query: String) -> [EMSProtocol] {
        let normalized = normalize(query)
        guard normalized.isEmpty == false else {
            return protocols.sorted { $0.priorityRank < $1.priorityRank }
        }

        let queryTerms = expandedTerms(for: normalized)

        let scored = protocols.compactMap { protocolItem -> (EMSProtocol, Int)? in
            let haystack = normalize((protocolItem.searchableTerms + [protocolItem.overview]).joined(separator: " "))
            let tokens = Set(haystack.split(separator: " ").map(String.init))

            var score = 0
            for term in queryTerms {
                if haystack.contains(term) { score += 3 }
                if tokens.contains(term) { score += 2 }
                if protocolItem.title.lowercased().contains(term) { score += 2 }
                if protocolItem.aliases.contains(where: { normalize($0).contains(term) }) { score += 2 }
            }

            guard score > 0 else { return nil }
            score += max(0, 100 - protocolItem.priorityRank)
            return (protocolItem, score)
        }

        return scored
            .sorted {
                if $0.1 == $1.1 {
                    return $0.0.priorityRank < $1.0.priorityRank
                }
                return $0.1 > $1.1
            }
            .map(\.0)
    }

    private static func expandedTerms(for query: String) -> [String] {
        var terms = query.split(separator: " ").map(String.init)
        for term in terms {
            if let mapped = synonymMap[term] {
                terms.append(contentsOf: mapped.split(separator: " ").map(String.init))
            }
        }
        return Array(Set(terms))
    }

    static func normalize(_ text: String) -> String {
        let lower = text.lowercased()
        let cleaned = lower
            .replacingOccurrences(of: "/", with: " ")
            .replacingOccurrences(of: "-", with: " ")
            .replacingOccurrences(of: ",", with: " ")
            .replacingOccurrences(of: ".", with: " ")

        return cleaned
            .split(whereSeparator: { $0.isWhitespace })
            .joined(separator: " ")
    }
}
