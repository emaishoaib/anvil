import Testing
@testable import MouseKit

struct HIDPPTests {
    @Test func aRequestIsALongReportWithItsFunctionAndSoftwareID() {
        let report = HIDPPRequest.featureIndex(of: 0x0005, on: 2).report
        #expect(report.count == 20)
        #expect(Array(report.prefix(6)) == [0x11, 0x02, 0x00, 0x0B, 0x00, 0x05])
        #expect(report.dropFirst(6).allSatisfy { $0 == 0 })
    }

    @Test func aRequestGivenItsOwnSoftwareIDSendsThatOne() {
        var request = HIDPPRequest.featureIndex(of: 0x0005, on: 2)
        request.softwareID = 0x03
        #expect(request.report[3] == 0x03)
    }

    @Test func eachExchangeGetsADifferentSoftwareIDThanTheOneBeforeAndNeverZero() {
        let ids = (0..<40).map(HIDPPRequest.softwareID(forExchange:))
        #expect(ids.allSatisfy { (1...15).contains($0) })
        #expect(zip(ids, ids.dropFirst()).allSatisfy { $0 != $1 })
    }

    @Test func aLateReplyToTheRequestBeforeIsNotAnAnswerToTheNextOne() {
        var earlier = HIDPPRequest.featureIndex(of: 0x2121, on: 2)
        earlier.softwareID = HIDPPRequest.softwareID(forExchange: 1)
        var next = HIDPPRequest.featureIndex(of: 0x1D4B, on: 2)
        next.softwareID = HIDPPRequest.softwareID(forExchange: 2)
        let lateReply: [UInt8] = [0x11, 0x02, 0x00, earlier.functionAndSoftwareID, 0x0A] + Array(repeating: 0, count: 15)
        #expect(HIDPPReply(report: lateReply, answering: earlier) != nil)
        #expect(HIDPPReply(report: lateReply, answering: next) == nil)
    }

    @Test func anAnswerToTheRequestGivesItsParameters() {
        let request = HIDPPRequest.featureIndex(of: 0x0005, on: 2)
        let report: [UInt8] = [0x11, 0x02, 0x00, 0x0B, 0x07, 0x00, 0x01] + Array(repeating: 0, count: 13)
        #expect(HIDPPReply(report: report, answering: request)?.parameters?.first == 0x07)
    }

    @Test func anErrorAboutTheRequestIsAnError() {
        let request = HIDPPRequest.protocolVersion(of: 4)
        let newerError: [UInt8] = [0x11, 0x04, 0xFF, 0x00, 0x1B, 0x05] + Array(repeating: 0, count: 14)
        let olderError: [UInt8] = [0x10, 0x04, 0x8F, 0x00, 0x1B, 0x09, 0x00]
        #expect(HIDPPReply(report: newerError, answering: request) == .error(0x05))
        #expect(HIDPPReply(report: olderError, answering: request) == .error(0x09))
    }

    @Test func aReportForAnotherDeviceOrAnotherAppIsIgnored() {
        let request = HIDPPRequest.protocolVersion(of: 1)
        let otherDevice: [UInt8] = [0x11, 0x02, 0x00, 0x1B, 0x04, 0x05]
        let otherApp: [UInt8] = [0x11, 0x01, 0x00, 0x1C, 0x04, 0x05]
        #expect(HIDPPReply(report: otherDevice, answering: request) == nil)
        #expect(HIDPPReply(report: otherApp, answering: request) == nil)
    }

    @Test func turningOnWirelessNotificationsWritesTheReceiversNotificationRegisterAsAShortReport() {
        #expect(HIDPPRequest.enableWirelessNotifications.report == [0x10, 0xFF, 0x80, 0x00, 0x00, 0x01, 0x00])
    }

    @Test func theReceiverConfirmingTheRegisterWriteIsAnAnswer() {
        let confirmation: [UInt8] = [0x10, 0xFF, 0x80, 0x00, 0x00, 0x00, 0x00]
        #expect(HIDPPReply(report: confirmation, answering: .enableWirelessNotifications) == .answer([0x00, 0x00, 0x00]))
    }

    @Test func theReceiverRefusingTheRegisterWriteIsAnError() {
        let refusal: [UInt8] = [0x10, 0xFF, 0x8F, 0x80, 0x00, 0x03, 0x00]
        #expect(HIDPPReply(report: refusal, answering: .enableWirelessNotifications) == .error(0x03))
    }

    @Test func aNameIsJoinedFromItsPartsAndCutToItsLength() {
        let parts: [[UInt8]] = [Array("MX Master 3S".utf8) + [0, 0, 0, 0], Array(repeating: 0, count: 16)]
        #expect(LogitechDevice.name(from: parts, length: 12) == "MX Master 3S")
    }
}
