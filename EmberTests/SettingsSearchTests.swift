import Testing
@testable import Ember

struct SettingsSearchTests {
    @Test func anEmptySearchListsEveryPageAndTintsNothing() {
        #expect(SettingsSearch.pages(for: "") == SettingsPage.allCases)
        #expect(SettingsSearch.pages(for: "  ") == SettingsPage.allCases)
        #expect(SettingsSearch.matches("").isEmpty)
    }

    @Test func aSettingIsFoundByItsNameIgnoringCase() {
        #expect(SettingsSearch.matches("LAUNCH") == [.launchAtLogin])
    }

    @Test func aSettingIsFoundByAnExtraWord() {
        #expect(SettingsSearch.matches("startup") == [.launchAtLogin])
        #expect(SettingsSearch.pages(for: "spotify") == [.music])
    }

    @Test func pagesKeepTheirSidebarOrder() {
        // "Still show alerts", "In the notch, show first", "Show shuffle", "Show repeat", "Show the countdown in
        // the notch", "Show Calendar Events", "Show Reminders", "Show an example", "Show
        // Volume & Brightness in the Pill", Keep awake's "Show in the panel".
        #expect(SettingsSearch.matches("show") == [.showsMenuBarIcon, .alertsInFullScreen, .lastingPriority, .showOn,
                                                   .activitiesWhileHidden, .songOnChange, .timerInWings,
                                                   .timesUpExample, .calendarEvents, .reminders, .headsUpExample, .keepAwakeStyle,
                                                   .batteryExample, .volumeInPill, .brightnessInPill, .showWelcome])
        #expect(SettingsSearch.pages(for: "show") == [.general, .displays, .music, .timer, .calendar, .keepAwake, .battery, .levels, .about])
    }

    @Test func theLayoutAndThePlayerButtonsAreFound() {
        #expect(SettingsSearch.matches("compact") == [.musicStyle, .timerStyle])
        #expect(SettingsSearch.matches("layout") == [.musicStyle, .timerStyle])
        #expect(SettingsSearch.matches("shuffle") == [.musicButtons])
        #expect(SettingsSearch.matches("repeat") == [.musicButtons])
        #expect(SettingsItem.musicButtons.page == .music)
        #expect(SettingsItem.musicStyle.page == .music)
        #expect(SettingsItem.timerStyle.page == .timer)
    }

    @Test func aPageIsFoundByItsOwnName() {
        #expect(SettingsSearch.pages(for: "general") == [.general])
        #expect(SettingsSearch.matches("general").isEmpty)
    }

    @Test func noMatchListsNoPages() {
        #expect(SettingsSearch.pages(for: "xyzzy").isEmpty)
    }

    @Test func everyPageHasASetting() {
        for page in SettingsPage.allCases {
            #expect(SettingsItem.allCases.contains { $0.page == page }, "\(page) has no setting")
        }
    }

    @Test func theShelfIsFoundByItsNameAndByAirDrop() {
        #expect(SettingsSearch.matches("shelf") == [.shelf, .screenshotsToShelf, .shelfCooldown])
        #expect(SettingsSearch.pages(for: "airdrop") == [.shelf])
    }

    @Test func theClipboardIsFoundByWhatItDoes() {
        for word in ["clipboard", "copy", "paste", "history"] {
            #expect(SettingsSearch.pages(for: word) == [.clipboard], "\(word)")
        }
    }

    @Test func howManyCopiesAreKeptIsFound() {
        #expect(SettingsSearch.matches("how many") == [.clipboardLimit])
        #expect(SettingsItem.clipboardLimit.page == .clipboard)
    }

    @Test func eachGroupsPagesSitTogether() {
        let groups = SettingsPage.allCases.map(\.group)
        let order = SettingsGroup.allCases
        #expect(groups == groups.sorted { order.firstIndex(of: $0)! < order.firstIndex(of: $1)! })
    }

    @Test func eachFeaturesColourIsOnItsOwnPage() {
        #expect(SettingsItem.musicColor.page == .music)
        #expect(SettingsItem.timerColor.page == .timer && SettingsItem.timesUpColor.page == .timer)
        #expect(SettingsItem.calendarColor.page == .calendar)
        #expect(SettingsItem.shelfColor.page == .shelf)
        #expect(SettingsItem.clipboardColor.page == .clipboard && SettingsItem.keepAwakeColor.page == .keepAwake)
        for item in [SettingsItem.pluggedInColor, .unpluggedColor, .lowColor, .veryLowColor] {
            #expect(item.page == .battery)
        }
    }

    @Test func thePanelsTabsShareOneHeader() {
        #expect(SettingsPage.allCases.filter { $0.group == .tabs } == [.music, .timer, .calendar, .shelf, .clipboard, .keepAwake])
        #expect(SettingsGroup.tabs.title == "Tabs")
    }

    @Test func permissionsSitsUnderSystemAndFeedbackAndAboutUnderHelp() {
        #expect(SettingsPage.allCases.filter { $0.group == .system } == [.battery, .levels, .permissions])
        #expect(SettingsPage.allCases.filter { $0.group == .help } == [.feedback, .about])
        #expect(SettingsGroup.system.title == "System" && SettingsGroup.help.title == "Help")
    }

    @Test func theScreenshotSwitchAndTheTabCooldownAreFound() {
        #expect(SettingsSearch.matches("screenshot") == [.hidesInCaptures, .screenshotsToShelf])
        #expect(SettingsSearch.matches("cooldown") == [.tabCooldown, .shelfCooldown])
    }

    @Test func hoverOrClickIsOneRowFoundByEither() {
        #expect(SettingsItem.opensOnHover.title == "Open the panel with")
        #expect(SettingsSearch.firstMatch(on: .general, for: "hover") == .opensOnHover)
        #expect(SettingsSearch.firstMatch(on: .general, for: "click") == .opensOnHover)
    }

    @Test func theDefaultTabIsFound() {
        #expect(SettingsSearch.matches("default tab") == [.opensOnTab])
    }

    @Test func everyGlowSwitchAndStrengthIsFound() {
        #expect(SettingsSearch.matches("resting") == [.alwaysOnGlow, .restGlowStrength, .restGlowSpread, .restGlowFade])
        #expect(SettingsSearch.matches("live activity") == [.activityGlow, .activityGlowStrength, .activityGlowSpread,
                                                               .activityGlowFade, .musicGlow, .timerGlow, .batteryGlow, .calendarGlow])
        #expect(SettingsSearch.matches("intensity") == [.restGlowStrength, .activityGlowStrength, .panelGlowStrength])
        #expect(SettingsSearch.pages(for: "panel glow") == [.glow])
        #expect(SettingsSearch.matches("distance") == [.restGlowSpread, .activityGlowSpread, .panelGlowSpread])
        #expect(SettingsSearch.matches("fade") == [.restGlowFade, .activityGlowFade, .panelGlowFade,
                                                   .musicGlow, .timerGlow, .batteryGlow, .calendarGlow])
    }

    @Test func eachFeaturesGlowIsFoundOnItsOwnPage() {
        #expect(SettingsSearch.matches("custom") == [.glowColor, .musicGlow, .timerGlow, .batteryGlow, .calendarGlow])
        #expect(SettingsItem.musicGlow.page == .music && SettingsItem.timerGlow.page == .timer)
        #expect(SettingsItem.batteryGlow.page == .battery && SettingsItem.calendarGlow.page == .calendar)
    }

    @Test func theGlowSwitchAndColourAreFound() {
        let colours: Set<SettingsItem> = [.glowColor, .musicColor, .timerColor, .timesUpColor, .calendarColor, .shelfColor,
                                          .clipboardColor, .keepAwakeColor,
                                          .pluggedInColor, .unpluggedColor, .lowColor, .veryLowColor]
        #expect(SettingsSearch.matches("colour") == colours)
        #expect(SettingsSearch.matches("color") == colours)
        #expect(SettingsSearch.matches("no glow") == [.glowOn])
    }

    @Test func theSpeedsAreFound() {
        #expect(SettingsSearch.matches("animation") == [.openSpeed, .closeSpeed])
    }

    @Test func theTabsArrangementIsFound() {
        #expect(SettingsSearch.matches("tabs") == [.tabArrangement])
        #expect(SettingsSearch.matches("arrange") == [.tabArrangement])
    }

    @Test func theCountdownSwitchAndTheBatteryExampleAreFound() {
        #expect(SettingsSearch.matches("countdown") == [.timer, .timerInWings, .timerColor])
        #expect(SettingsSearch.matches("demo") == [.timesUpExample, .headsUpExample, .batteryExample])
    }

    @Test func timesUpsSoundAndHidingAPausedTimerAreFound() {
        #expect(SettingsSearch.matches("sound").isSuperset(of: [.timesUpSound]))
        #expect(SettingsSearch.matches("paused") == [.hidesPausedTimer])
        #expect(SettingsItem.timesUpSound.page == .timer && SettingsItem.timesUpExample.page == .timer)
    }

    @Test func theLiveActivityPriorityIsFound() {
        #expect(SettingsSearch.matches("priority") == [.lastingPriority])
    }

    @Test func theWidthIsFound() {
        #expect(SettingsSearch.matches("wider") == [.panelWidth])
    }

    @Test func theKeyboardShortcutIsFound() {
        #expect(SettingsSearch.matches("hotkey") == [.panelShortcut])
    }

    @Test func theAboutPageIsFoundByItsVersionAndLicence() {
        #expect(SettingsSearch.matches("license") == [.aboutEmber])
        #expect(SettingsSearch.pages(for: "version") == [.about])
        #expect(SettingsPage.allCases.last == .about)
    }

    @Test func thePermissionsPageIsFoundAndSitsBeforeFeedback() {
        #expect(SettingsSearch.matches("privacy").contains(.permissionsList))
        #expect(Array(SettingsPage.allCases.suffix(3)) == [.permissions, .feedback, .about])
    }

    @Test func thePrivacyAndFullScreenSwitchesAreFound() {
        #expect(SettingsSearch.matches("screen sharing") == [.hidesInCaptures])
        #expect(SettingsSearch.matches("full-screen") == [.hidesInFullScreen, .alertsInFullScreen])
    }

    @Test func eachBatteryAlertsSwitchAndTheLowBatterySoundAreFound() {
        #expect(SettingsSearch.matches("unplugged") == [.unpluggedAlert])
        #expect(SettingsSearch.matches("very low") == [.veryLowAlert])
        #expect(SettingsSearch.matches("low battery sound") == [.lowBatterySound])
        for item in [SettingsItem.pluggedInAlert, .unpluggedAlert, .lowAlert, .veryLowAlert, .lowBatterySound] {
            #expect(item.page == .battery)
        }
    }

    @Test func theHeadsUpsAndTheListsHidingAreFound() {
        #expect(SettingsSearch.matches("all-day") == [.hidesAllDayEvents])
        #expect(SettingsSearch.matches("completed") == [.hidesCompletedReminders])
        #expect(SettingsSearch.matches("minutes before") == [.headsUps])
        for item in [SettingsItem.headsUps, .headsUpSound, .headsUpExample, .hidesAllDayEvents, .hidesCompletedReminders] {
            #expect(item.page == .calendar)
        }
    }

    @Test func volumeAndBrightnessHaveASwitchEach() {
        #expect(SettingsSearch.matches("volume") == [.volumeInPill])
        #expect(SettingsSearch.matches("brightness") == [.brightnessInPill])
        #expect(SettingsSearch.pages(for: "mute") == [.levels])
    }

    @Test func theMenuBarIconAndTheTrackpadTapAreFound() {
        #expect(SettingsSearch.matches("menu bar icon") == [.showsMenuBarIcon])
        #expect(SettingsSearch.matches("haptic") == [.tapsTrackpadOnOpen])
        #expect(SettingsItem.showsMenuBarIcon.page == .general && SettingsItem.tapsTrackpadOnOpen.page == .general)
    }

    @Test func theSongWhenItChangesIsFound() {
        #expect(SettingsSearch.matches("when it changes") == [.songOnChange])
        #expect(SettingsSearch.matches("skip").contains(.songOnChange))
        #expect(SettingsItem.songOnChange.page == .music)
    }

    @Test func keepAwakeHasItsOwnPageAmongTheTabsAfterTheClipboard() {
        #expect(SettingsSearch.pages(for: "caffeinate") == [.keepAwake])
        #expect(SettingsSearch.matches("lid closed") == [.keepAwakeLidClosed])
        #expect(SettingsSearch.matches("pop-up") == [.keepAwakeStyle])
        #expect(SettingsSearch.matches("trash") == [.shelfTrashesFiles])
        #expect(SettingsSearch.matches("delete") == [.shelfTrashesFiles])
        #expect(SettingsItem.keepAwakeStyle.page == .keepAwake)
        #expect(SettingsItem.keepAwakeTimes.page == .keepAwake)
        let pages = SettingsPage.allCases
        #expect(pages[pages.firstIndex(of: .clipboard)! + 1] == .keepAwake)
        #expect(SettingsPage.keepAwake.group == .tabs)
    }

    @Test func theWelcomeCanBeShownAgainFromAbout() {
        #expect(SettingsSearch.matches("onboarding") == [.showWelcome])
        #expect(SettingsItem.showWelcome.page == .about)
    }

    @Test func aSearchScrollsToTheFirstMatchOnThePage() {
        #expect(SettingsSearch.firstMatch(on: .music, for: "style") == .musicStyle)
        #expect(SettingsSearch.firstMatch(on: .timer, for: "style") == .timerStyle)
        #expect(SettingsSearch.firstMatch(on: .music, for: "custom") == .musicGlow)
        #expect(SettingsSearch.firstMatch(on: .general, for: "style") == nil)
        #expect(SettingsSearch.firstMatch(on: .music, for: "") == nil)
    }

    @Test func settingsAreListedPageByPageTopToBottom() {
        let pages = SettingsItem.allCases.map(\.page)
        let order = SettingsPage.allCases
        #expect(pages == pages.sorted { order.firstIndex(of: $0)! < order.firstIndex(of: $1)! })
        func above(_ first: SettingsItem, _ second: SettingsItem) -> Bool {
            SettingsItem.allCases.firstIndex(of: first)! < SettingsItem.allCases.firstIndex(of: second)!
        }
        #expect(above(.tabCooldown, .tapsTrackpadOnOpen) && above(.tabPlacement, .tabArrangement) && above(.tabArrangement, .panelWidth))
        #expect(above(.musicStyle, .musicColor) && above(.musicColor, .musicGlow))
        #expect(above(.hidesPausedTimer, .timerColor) && above(.timesUpExample, .timerGlow))
        #expect(above(.batteryInPanel, .batteryAlerts))
        #expect(above(.pluggedInAlert, .pluggedInColor) && above(.pluggedInColor, .unpluggedAlert))
    }

    @Test func theTabPositionIsFoundBySidebarRailAndTopRow() {
        #expect(SettingsSearch.matches("sidebar") == [.tabPlacement])
        #expect(SettingsSearch.matches("rail") == [.tabPlacement])
        #expect(SettingsSearch.matches("top row") == [.tabArrangement, .tabPlacement])
        #expect(SettingsItem.tabPlacement.page == .general)
    }

    @Test func theDisplaysSettingsAreFound() {
        #expect(SettingsSearch.pages(for: "monitor") == [.displays])
        #expect(SettingsSearch.matches("auto-hide") == [.hidesAutomatically, .activitiesWhileHidden])
        #expect(SettingsSearch.matches("capsule") == [.drawnShape, .islandWidth, .capsuleGlow])
        #expect(SettingsSearch.matches("drawn notch") == [.drawnShape])
    }
}
