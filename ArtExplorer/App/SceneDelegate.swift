//
//  SceneDelegate.swift
//  ArtExplorer
//

import UIKit

class SceneDelegate: UIResponder, UIWindowSceneDelegate {

    var window: UIWindow?

    // Window and the first screen come from Main.storyboard (see Info.plist),
    // so we don't need to create anything here.
    func scene(_ scene: UIScene, willConnectTo session: UISceneSession, options connectionOptions: UIScene.ConnectionOptions) {
        guard scene is UIWindowScene else { return }
    }
}
