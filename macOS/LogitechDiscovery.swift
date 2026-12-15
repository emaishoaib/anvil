import MouseKit

enum LogitechDiscovery {
    private struct UnansweredQuestion: Error {}

    /// Finds the device on a direct connection, or else treats the channel as a receiver, asks it to report reconnects, and finds the devices paired to it. A Bluetooth channel is never treated as a receiver, because its device answers on every slot and would be found once for each.
    static func devices(on channel: HIDPPChannel) async -> [LogitechDevice] {
        if let direct = await device(at: HIDPPRequest.directDeviceIndex, on: channel) { return [direct] }
        guard !channel.isBluetooth else { return [] }
        _ = await channel.send(.enableWirelessNotifications)
        var found: [LogitechDevice] = []
        for slot in HIDPPRequest.receiverSlots {
            if let device = await device(at: slot, on: channel) { found.append(device) }
        }
        return found
    }

    /// Asks the device at an index everything Anvil needs to know about it. A device that leaves any question unanswered counts as not found, rather than being kept with only some of its features, so it is looked for again.
    static func device(at index: UInt8, on channel: HIDPPChannel) async -> LogitechDevice? {
        try? await answeredDevice(at: index, on: channel)
    }

    private static func answeredDevice(at index: UInt8, on channel: HIDPPChannel) async throws -> LogitechDevice? {
        guard let version = try await answer(to: .protocolVersion(of: index), on: channel).parameters, version.first ?? 0 >= 2,
              let nameFeature = try await featureIndex(of: HIDPPRequest.deviceNameFeature, at: index, on: channel),
              let length = try await answer(to: .nameLength(of: index, nameFeature: nameFeature), on: channel).parameters?.first
        else { return nil }
        var parts: [[UInt8]] = []
        while parts.map(\.count).reduce(0, +) < Int(length),
              let part = try await answer(to: .namePart(of: index, nameFeature: nameFeature, from: parts.map(\.count).reduce(0, +)), on: channel).parameters {
            parts.append(part)
        }
        let kind = try await answer(to: .kind(of: index, nameFeature: nameFeature), on: channel).parameters?.first.flatMap(LogitechDeviceKind.init(rawValue:))
        return LogitechDevice(
            channel: channel.id,
            name: LogitechDevice.name(from: parts, length: Int(length)),
            kind: kind,
            deviceIndex: index,
            controlsFeature: try await featureIndex(of: HIDPPRequest.reprogrammableControlsFeature, at: index, on: channel),
            wheelFeature: try await featureIndex(of: HIDPPRequest.wheelFeature, at: index, on: channel),
            wirelessStatusFeature: try await featureIndex(of: HIDPPRequest.wirelessStatusFeature, at: index, on: channel),
            smartShiftFeature: try await smartShiftFeature(at: index, on: channel),
            batteryFeature: try await featureIndex(of: HIDPPRequest.unifiedBatteryFeature, at: index, on: channel),
            dpiFeature: try await featureIndex(of: HIDPPRequest.adjustableDPIFeature, at: index, on: channel),
            thumbWheelFeature: try await featureIndex(of: HIDPPRequest.thumbWheelFeature, at: index, on: channel)
        )
    }

    private static func smartShiftFeature(at index: UInt8, on channel: HIDPPChannel) async throws -> SmartShiftFeature? {
        for version in SmartShiftFeature.Version.allCases {
            if let featureIndex = try await featureIndex(of: version.id, at: index, on: channel) {
                return SmartShiftFeature(index: featureIndex, version: version)
            }
        }
        return nil
    }

    /// The feature's index on the device, or nil when the device does not have it.
    private static func featureIndex(of feature: UInt16, at index: UInt8, on channel: HIDPPChannel) async throws -> UInt8? {
        let lookup = FeatureLookup(reply: await channel.send(.featureIndex(of: feature, on: index)))
        guard lookup != .unanswered else { throw UnansweredQuestion() }
        return lookup.index
    }

    private static func answer(to request: HIDPPRequest, on channel: HIDPPChannel) async throws -> HIDPPReply {
        guard let reply = await channel.send(request) else { throw UnansweredQuestion() }
        return reply
    }
}
