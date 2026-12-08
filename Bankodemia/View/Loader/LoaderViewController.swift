//
//  LoaderViewController.swift
//  Bankodemia
//
//  Created by javier pineda on 29/10/26.
//

import UIKit
import Lottie

class LoaderViewController: UIViewController {

    @IBOutlet weak var animationContainer: UIView!
    private var animationView: LottieAnimationView?
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupView()
    }
    
    private func setupView() {
        // El archivo del bundle es loader_2.json: con "loader" Lottie no
        // encuentra nada y el loader se ve como una pantalla blanca vacía.
        let animation = LottieAnimationView(name: "loader_2")
        animation.loopMode = .loop
        animation.contentMode = .scaleAspectFit
        animation.translatesAutoresizingMaskIntoConstraints = false
        animationContainer.addSubview(animation)
        
        NSLayoutConstraint.activate([
            animation.topAnchor.constraint(equalTo: animationContainer.topAnchor),
            animation.bottomAnchor.constraint(equalTo: animationContainer.bottomAnchor),
            animation.leadingAnchor.constraint(equalTo: animationContainer.leadingAnchor),
            animation.trailingAnchor.constraint(equalTo: animationContainer.trailingAnchor)
        ])
        animationView = animation
        animationView?.play()
    }

    deinit {
        animationView?.stop()
    }
}
