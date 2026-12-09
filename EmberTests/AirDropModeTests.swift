import Testing
@testable import Ember

struct AirDropModeTests {
    @Test func eachStoredValueGivesItsMode() {
        #expect(AirDropMode(stored: "Off") == .off)
        #expect(AirDropMode(stored: "Contacts Only") == .contactsOnly)
        #expect(AirDropMode(stored: "Everyone") == .everyone)
    }

    @Test func eachModeGivesItsValueBack() {
        for mode in AirDropMode.allCases {
            #expect(AirDropMode(stored: mode.storedValue) == mode)
        }
    }

    @Test func anUnknownOrMissingValueGivesNoMode() {
        #expect(AirDropMode(stored: nil) == nil)
        #expect(AirDropMode(stored: "Somebody") == nil)
        #expect(AirDropMode(stored: 1) == nil)
    }

    @Test func everyoneSaysItLastsTenMinutes() {
        #expect(AirDropMode.everyone.menuTitle == "Everyone for 10 Minutes")
        #expect(AirDropMode.contactsOnly.menuTitle == "Contacts Only")
        #expect(AirDropMode.everyoneDuration == .seconds(600))
    }

    @Test func afterTenMinutesOnlyEveryoneTurnsBackToContactsOnly() {
        #expect(AirDropMode.modeAfterEveryone(current: .everyone) == .contactsOnly)
        #expect(AirDropMode.modeAfterEveryone(current: .off) == nil)
        #expect(AirDropMode.modeAfterEveryone(current: .contactsOnly) == nil)
        #expect(AirDropMode.modeAfterEveryone(current: nil) == nil)
    }
}
