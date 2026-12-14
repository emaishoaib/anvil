import MouseKit

enum LogitechDiscovery {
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

    static func device(at index: UInt8, on channel: HIDPPChannel) async -> LogitechDevice? {
        guard let version = await channel.send(.protocolVersion(of: index))?.parameters, version.first ?? 0 >= 2,
              let nameFeature = await featureLookup(of: HIDPPRequest.deviceNameFeature, at: index, on: channel).index,
              let length = await channel.send(.nameLength(of: index, nameFeature: nameFeature))?.parameters?.first
        else { return nil }
        var parts: [[UInt8]] = []
        while parts.map(\.count).reduce(0, +) < Int(length),
              let part = await channel.send(.namePart(of: index, nameFeature: nameFeature, from: parts.map(\.count).reduce(0, +)))?.parameters {
            parts.append(part)
        }
        let kind = await channel.send(.kind(of: index, nameFeature: nameFeature))?.parameters?.first.flatMap(LogitechDeviceKind.init(rawValue:))
        return LogitechDevice(
            channel: channel.id,
            name: LogitechDevice.name(from: parts, length: Int(length)),
            kind: kind,
            deviceIndex: index,
            controlsFeature: await featureLookup(of: HIDPPRequest.reprogrammableControlsFeature, at: index, on: channel).index,
            wheelFeature: await featureLookup(of: HIDPPRequest.wheelFeature, at: index, on: channel).index,
            wirelessStatusFeature: await featureLookup(of: HIDPPRequest.wirelessStatusFeature, at: index, on: channel).index,
            smartShiftFeature: await smartShiftFeature(at: index, on: channel),
            batteryFeature: await featureLookup(of: HIDPPRequest.unifiedBatteryFeature, at: index, on: channel).index,
            dpiFeature: await featureLookup(of: HIDPPRequest.adjustableDPIFeature, at: index, on: channel).index,
            thumbWheelFeature: await featureLookup(of: HIDPPRequest.thumbWheelFeature, at: index, on: channel).index
        )
    }

    private static func smartShiftFeature(at index: UInt8, on channel: HIDPPChannel) async -> SmartShiftFeature? {
        for version in SmartShiftFeature.Version.allCases {
            if let featureIndex = await featureLookup(of: version.id, at: index, on: channel).index {
                return SmartShiftFeature(index: featureIndex, version: version)
            }
        }
        return nil
    }

    private static func featureLookup(of feature: UInt16, at index: UInt8, on channel: HIDPPChannel) async -> FeatureLookup {
        FeatureLookup(reply: await channel.send(.featureIndex(of: feature, on: index)))
    }
}
