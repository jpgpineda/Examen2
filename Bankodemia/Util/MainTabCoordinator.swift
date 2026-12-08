//
//  MainTabCoordinator.swift
//  Bankodemia
//
//  Created by javier pineda on 17/11/26.
//

import UIKit

final class MainTabCoordinator: Coordinator {
    let tabBarController = UITabBarController()
    
    private let factory: ViewControllerFactory
    private let onLogout: () -> Void
    private var children: [Coordinator] = []
    
    init(factory: ViewControllerFactory,
         onLogout: @escaping () -> Void) {
        self.factory = factory
        self.onLogout = onLogout
    }
    
    func start() {
        let home = HomeCoordinator(factory: factory)
        let beneficiaries = BeneficiariesCoordinator(factory: factory)
        let profile = ProfileCoordinator(factory: factory, onLogout: onLogout)
        
        children = [home, beneficiaries, profile]
        children.forEach { $0.start() }
        
        tabBarController.viewControllers = [
            home.navigationController,
            beneficiaries.navigationController,
            profile.navigationController
        ]
        configureAppearance()
    }
    
    private func configureAppearance() {
        let appearance = UITabBarAppearance()
        appearance.configureWithDefaultBackground()
        tabBarController.tabBar.standardAppearance = appearance
        tabBarController.tabBar.scrollEdgeAppearance = appearance
    }
}
