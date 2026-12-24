import AppKit

extension AppDelegate {
    /// Brings the pill and every feature in line with the Settings window's choices. Safe to
    /// call at any time: starting what runs, or stopping what is stopped, does nothing.
    func applySettings() {
        islands.showOn = settings.showOn
        islands.configure { [settings] island in
            island.timing = settings.pillTiming
            island.opensOnHover = settings.opensOnHover
            island.tapsTrackpadOnOpen = settings.tapsTrackpadOnOpen
            island.glow = settings.glow
            island.openSize = settings.panelSize
            island.openSideRoom = settings.openSideRoom
            island.capsuleWidth = settings.islandWidth
            island.drawnShape = settings.drawnShape
            island.drawnNotchWidth = settings.drawnNotchWidth
            island.autoHide = settings.autoHide
            island.hidesInCaptures = settings.hidesInCaptures
            island.hidesInFullScreen = settings.hidesInFullScreen
            island.alertsInFullScreen = settings.alertsInFullScreen
            island.acceptsFileDrags = settings.shelfOn
        }
        nowPlaying.defaultGlow = settings.glowColor
        nowPlaying.chosenColor = settings.featureColors[.music]
        timer.color = settings.featureColors[.timer] ?? TimerLook.color
        timer.timesUpColor = settings.featureColors[.timesUp] ?? TimerLook.timesUpColor
        timer.sound = settings.timesUpSound
        calendar.headsUpColor = settings.featureColors[.calendar]
        calendar.headsUpSound = settings.headsUpSound
        calendar.headsUpMinutes = settings.headsUpMinutes
        calendar.hidesAllDayEvents = settings.hidesAllDayEvents
        calendar.hidesCompletedReminders = settings.hidesCompletedReminders
        battery.shownAlerts = settings.shownBatteryAlerts
        battery.alertColors = BatteryAlert.allCases.reduce(into: [:]) { $0[$1] = settings.featureColors[$1.colorSlot] }
        panelHotKey.register(settings.panelShortcut)
        panelSelection.defaultTab = settings.opensOnTab
        panelSelection.returnCooldown = settings.tabCooldown
        if settings.shelfOn && settings.screenshotsToShelf { screenshots.start() } else { screenshots.stop() }
        clipboard.limit = settings.clipboardLimit
        if settings.clipboardOn { clipboard.start() } else { clipboard.stop() }
        if settings.musicOn { nowPlaying.start() } else { nowPlaying.stop() }
        if settings.calendarOn { calendar.start() } else { calendar.stop() }
        if settings.batteryAlertsOn || settings.batteryInPanelOn { battery.start() } else { battery.stop() }
        if !settings.timerOn { turnTimerOff() }
        if !settings.keepAwakeOn { keepAwake.stop() }
        showLastingActivity()   // the countdown in or out of the notch
    }

    /// Cancels the timer and silences "Time's up", so nothing of it stays in the wings.
    private func turnTimerOff() {
        if !timer.countdown.isStopped { timer.cancel() }
        timer.stopRinging()
        if timerActivity != nil {
            timerActivity = nil
            showLastingActivity()
        }
    }
}
