//
//  ProfileViewProtocol.swift
//  Bankodemia
//
//  Created by Facultad de Contaduría y Administración on 08/12/26.
//

import Foundation

protocol ProfileViewProtocol: AnyObject {
    func setLoading(_ isLoading: Bool)
    func showProfile(_ profile: UserProfile)
    func showEmptyProfile(message: String)
    func showError(message: String)
}
