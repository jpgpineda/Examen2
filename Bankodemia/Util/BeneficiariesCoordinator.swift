//
//  BeneficiariesCoordinator.swift
//  Bankodemia
//
//  Created by javier pineda on 03/12/26.
//

import UIKit

final class BeneficiariesCoordinator: Coordinator {
    let navigationController = UINavigationController()
    private let factory: ViewControllerFactory

    init(factory: ViewControllerFactory) {
        self.factory = factory
        navigationController.tabBarItem = UITabBarItem(
            title: "Beneficiarios",
            image: UIImage(systemName: "person.2"),
            selectedImage: UIImage(systemName: "person.2.fill")
        )
    }

    func start() {
        let list = factory.makeBeneficiariesViewController(
            onAddBeneficiary: { [weak self] in
                self?.showForm(for: nil)
            },
            onEditBeneficiary: { [weak self] beneficiary in
                self?.showForm(for: beneficiary)
            }
        )
        navigationController.setViewControllers([list], animated: false)
    }

    private func showForm(for beneficiary: Beneficiary?) {
        let form = factory.makeBeneficiaryFormViewController(beneficiary: beneficiary) { [weak self] in
            self?.navigationController.popViewController(animated: true)
        }
        navigationController.pushViewController(form, animated: true)
    }
}
