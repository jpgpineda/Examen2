//
//  TransactionCell.swift
//  Bankodemia
//
//  Created by javier pineda on 03/12/26.
//

import UIKit

final class TransactionCell: UITableViewCell {
    static let reuseIdentifier = "TransactionCell"

    @IBOutlet private weak var iconImageView: UIImageView!
    @IBOutlet private weak var titleLabel: UILabel!
    @IBOutlet private weak var subtitleLabel: UILabel!
    @IBOutlet private weak var amountLabel: UILabel!

    static var nib: UINib {
        UINib(nibName: "TransactionCell", bundle: nil)
    }

    func configure(with item: HomeTransactionItem) {
        titleLabel.text = item.title
        subtitleLabel.text = item.detail
        amountLabel.text = item.amount
        amountLabel.textColor = item.isIncoming ? .systemGreen : .label
        iconImageView.image = UIImage(systemName: item.isIncoming ? "arrow.down" : "arrow.up")
    }
}
