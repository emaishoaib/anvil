/// What a device said when asked where one of its features is: at an index, not on the device, or nothing before the wait ran out. A refusal counts as the feature not being there, since the device did answer.
public enum FeatureLookup: Equatable, Sendable {
    case found(UInt8)
    case missing
    case unanswered

    public init(reply: HIDPPReply?) {
        guard let reply else {
            self = .unanswered
            return
        }
        guard let index = reply.parameters?.first, index != 0 else {
            self = .missing
            return
        }
        self = .found(index)
    }

    /// The feature's index, or nil when the device lacks the feature or never said.
    public var index: UInt8? {
        guard case .found(let index) = self else { return nil }
        return index
    }
}
