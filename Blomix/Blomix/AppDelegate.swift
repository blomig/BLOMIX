//
//  AppDelegate.swift
//  Blomix
//

import UIKit

@main
@MainActor
final class AppDelegate: UIResponder, UIApplicationDelegate {

    func application(
        _ application: UIApplication,
        didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
    ) -> Bool {
        // Avant Watch, ScoreManager et la télémétrie : une installation neuve
        // découvre l’Encre. Une installation déjà là garde son mode.
        BlomixLook.seedDefaultIfNeeded()
        BlomixWatchScoreInbox.shared.activate()
        return true
    }
}
