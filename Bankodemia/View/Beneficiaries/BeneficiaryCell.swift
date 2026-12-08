//
//  BeneficiaryCell.swift
//  Bankodemia
//
//  Created by javier pineda on 03/12/26.
//

import UIKit

final class BeneficiaryCell: UITableViewCell {
    static let reuseIdentifier = "BeneficiaryCell"

    @IBOutlet private weak var aliasLabel: UILabel!
    @IBOutlet private weak var nameLabel: UILabel!
    @IBOutlet private weak var accountLabel: UILabel!

    static var nib: UINib {
        UINib(nibName: "BeneficiaryCell", bundle: nil)
    }

    func configure(with item: BeneficiaryItem) {
        aliasLabel.text = item.alias
        nameLabel.text = item.fullName
        accountLabel.text = item.accountNumber
    }
}
