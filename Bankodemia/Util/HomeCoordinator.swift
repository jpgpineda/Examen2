//
//  HomeCoordinator.swift
//  Bankodemia
//
//  Created by javier pineda on 17/11/26.
//

import Foundation
import UIKit

protocol Coordinator: AnyObject {
    func start()
}

final class HomeCoordinator: Coordinator {
    let navigationController = UINavigationController()
    private let factory: ViewControllerFactory
    
    init(factory: ViewControllerFactory) {
        self.factory = factory
        navigationController.tabBarItem = UITabBarItem(title: "Inicio",
                                                       image: UIImage(systemName: "house"),
                                                       selectedImage: UIImage(systemName: "house.fill"))
    }
    
    func start() {
        let home = factory.makeHomeViewController()
        // animated:true sobre un navigation controller que todavía no está en
        // la ventana deja la vista sin instalar: la pantalla sale en blanco
        // hasta que algo fuerza un layout (cambiar de pestaña y volver).
        navigationController.setViewControllers([home], animated: false)
    }
}
