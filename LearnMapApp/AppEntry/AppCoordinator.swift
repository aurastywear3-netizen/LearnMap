import Foundation
import Combine

final class AppCoordinator: ObservableObject {
    enum RootDestination: String, Sendable {
        case workspace
    }

    @Published var rootDestination: RootDestination = .workspace
}
