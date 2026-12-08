//
//  UIViewController+Ext.swift
//  Bankodemia
//
//  Created by javier pineda on 29/10/26.
//

import UIKit

extension UIViewController {
    private var loaderViewTag: Int { 987_654 }

    /// Lugares donde pudo quedar un loader. El tag es la fuente de verdad y no
    /// `children`: el loader se agrega como hijo de un view controller pero su
    /// vista puede colgar de otro, y buscarlo en el lugar equivocado hacía que
    /// `hideLoader()` no encontrara nada que quitar. Como la vista del loader
    /// es blanca y opaca a pantalla completa, uno pegado se ve exactamente
    /// igual que una pantalla vacía.
    private var loaderHostCandidates: [UIView] {
        [viewIfLoaded,
         navigationController?.viewIfLoaded,
         tabBarController?.viewIfLoaded].compactMap { $0 }
    }

    #if DEBUG
    /// Diagnóstico: indica si quedó un loader tapando la pantalla.
    var hasStuckLoader: Bool {
        loaderHostCandidates.contains { $0.viewWithTag(loaderViewTag) != nil }
    }
    #endif

    func showLoader() {
        guard loaderHostCandidates.allSatisfy({ $0.viewWithTag(loaderViewTag) == nil }) else { return }

        let loader = LoaderViewController(nibName: "LoaderViewController", bundle: nil)
        let host: UIView = view

        addChild(loader)
        loader.view.tag = loaderViewTag
        loader.view.translatesAutoresizingMaskIntoConstraints = false
        loader.view.alpha = 0
        host.addSubview(loader.view)

        NSLayoutConstraint.activate([
            loader.view.topAnchor.constraint(equalTo: host.topAnchor),
            loader.view.bottomAnchor.constraint(equalTo: host.bottomAnchor),
            loader.view.leadingAnchor.constraint(equalTo: host.leadingAnchor),
            loader.view.trailingAnchor.constraint(equalTo: host.trailingAnchor)
        ])

        loader.didMove(toParent: self)
        UIView.animate(withDuration: 0.2) {
            loader.view.alpha = 1
        }
    }

    func hideLoader() {
        for child in children.compactMap({ $0 as? LoaderViewController }) {
            child.willMove(toParent: nil)
            child.removeFromParent()
        }
        if let navigationController = navigationController {
            for child in navigationController.children.compactMap({ $0 as? LoaderViewController }) {
                child.willMove(toParent: nil)
                child.removeFromParent()
            }
        }

        // Se quita sin animación a propósito: un fundido que no termina deja la
        // pantalla tapada, y eso es peor que perder la transición.
        for host in loaderHostCandidates {
            while let loaderView = host.viewWithTag(loaderViewTag) {
                loaderView.removeFromSuperview()
            }
        }
    }

    func showErrorAlert(title: String = "Error",
                        message: String,
                        buttonTitle: String = "Aceptar",
                        onDismiss: (() -> Void)? = nil) {
        guard Thread.isMainThread else {
            DispatchQueue.main.async {
                [weak self] in
                self?.showErrorAlert(title: title, message: message, buttonTitle: buttonTitle, onDismiss: onDismiss)
            }
            return
        }
        
        let presenter = topMostViewController()
        guard !(presenter is UIAlertController) else { return }
        let alert = UIAlertController(title: title, message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: buttonTitle, style: .default, handler: { _ in
            onDismiss?()
        }))
        presenter.present(alert, animated: true)
    }
    
    func showErrorAlert(_ error: Error,
                        title: String = "Error",
                        onDismiss: (() -> Void)? = nil) {
        showErrorAlert(message: error.localizedDescription,
                       onDismiss: onDismiss)
    }
    
    private func topMostViewController() -> UIViewController {
        if let presented = presentedViewController {
            return presented.topMostViewController()
        }
        if let navigation = self as? UINavigationController,
           let visible = navigation.visibleViewController {
            return visible.topMostViewController()
        }
        if let tabBar = self as? UITabBarController,
           let selected = tabBar.selectedViewController {
            return selected.topMostViewController()
        }
        return self
    }
}
