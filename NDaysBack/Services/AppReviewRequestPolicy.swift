//
//  AppReviewRequestPolicy.swift
//  NDaysBack
//

import Foundation

struct AppReviewRequestPolicy {
    static let requiredMeaningfulEvents = 3

    private enum Key {
        static let meaningfulEventCount = "appReview.meaningfulEventCount"
        static let lastRequestEventCount = "appReview.lastRequestEventCount"
        static let lastRequestedVersion = "appReview.lastRequestedVersion"
    }

    private let defaults: UserDefaults
    private let appVersion: String

    init(
        defaults: UserDefaults = .standard,
        appVersion: String = Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "unknown"
    ) {
        self.defaults = defaults
        self.appVersion = appVersion
    }

    /// Records a completed, value-producing action and reports whether this is
    /// an appropriate opportunity to ask StoreKit for a review.
    @discardableResult
    func recordMeaningfulEvent() -> Bool {
        let eventCount = defaults.integer(forKey: Key.meaningfulEventCount) + 1
        defaults.set(eventCount, forKey: Key.meaningfulEventCount)

        let lastRequestEventCount = defaults.integer(forKey: Key.lastRequestEventCount)
        let eventsSinceLastRequest = max(eventCount - lastRequestEventCount, 0)
        let lastRequestedVersion = defaults.string(forKey: Key.lastRequestedVersion)

        return eventCount >= Self.requiredMeaningfulEvents
            && eventsSinceLastRequest >= Self.requiredMeaningfulEvents
            && lastRequestedVersion != appVersion
    }

    /// Call immediately before asking StoreKit to present its system review UI.
    func markReviewRequestMade() {
        defaults.set(
            defaults.integer(forKey: Key.meaningfulEventCount),
            forKey: Key.lastRequestEventCount
        )
        defaults.set(appVersion, forKey: Key.lastRequestedVersion)
    }
}
