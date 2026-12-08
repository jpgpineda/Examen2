//
//  ProfileCoordinator.swift
//  Bankodemia
//
//  Created by javier pineda on 17/11/26.
//

import UIKit

final class ProfileCoordinator: Coordinator {
    let navigationController = UINavigationController()
    private let factory: ViewControllerFactory
    private let onLogout: () -> Void

    init(factory: ViewControllerFactory, onLogout: @escaping () -> Void) {
        self.factory = factory
        self.onLogout = onLogout
        navigationController.tabBarItem = UITabBarItem(
            title: "Perfil",
            image: UIImage(systemName: "person"),
            selectedImage: UIImage(systemName: "person.fill")
        )
    }

    func start() {
        let profile = factory.makeProfileViewController(onLogout: onLogout)
        navigationController.setViewControllers([profile], animated: false)
    }
}
