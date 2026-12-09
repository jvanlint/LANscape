import Foundation

enum ConnectionTestState: Equatable {
    case idle
    case testing
    case success(String)
    case failure(String)
}
