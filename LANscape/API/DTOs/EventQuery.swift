import Foundation

/// Request body for `POST /v2/api/site/{site}/system-log/all`.
/// `categories` and `keys` are both honoured by the controller as filters.
nonisolated struct EventQuery: Encodable, Sendable {
    var timestampFrom: Int64
    var timestampTo: Int64
    var pageSize: Int
    var pageNumber: Int
    var categories: [String]?
    var keys: [String]?
}
