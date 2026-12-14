import Testing
@testable import MouseKit

struct FeatureLookupTests {
    @Test func anAnswerWithAnIndexFindsTheFeatureThere() {
        #expect(FeatureLookup(reply: .answer([0x07, 0x00, 0x01])) == .found(0x07))
        #expect(FeatureLookup(reply: .answer([0x07, 0x00, 0x01])).index == 0x07)
    }

    @Test func anAnswerOfIndexZeroMeansTheDeviceLacksTheFeature() {
        #expect(FeatureLookup(reply: .answer([0x00, 0x00, 0x00])) == .missing)
    }

    @Test func aRefusalMeansTheDeviceLacksTheFeature() {
        #expect(FeatureLookup(reply: .error(0x05)) == .missing)
    }

    @Test func noReplyIsUnansweredAndGivesNoIndex() {
        #expect(FeatureLookup(reply: nil) == .unanswered)
        #expect(FeatureLookup(reply: nil).index == nil)
    }
}
