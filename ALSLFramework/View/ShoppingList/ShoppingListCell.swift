//
//  ShoppingListCell.swift
//  ALSLFramework
//
//  Created by Minhajul Arafin Russel on 5/8/25.
//

import UIKit

internal class ShoppingListCell: UITableViewCell {
    static let identifier = "\(ShoppingListCell.self)"
    
    private(set) lazy var cellContainerView: UIView = {
       let view = UIView()
        view.backgroundColor = .white.withAlphaComponent(0.7)
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()
    
    private(set) lazy var nameLabel:UILabel = {
       let label = UILabel()
        label.font = UIFont.systemFont(ofSize: 16, weight: .medium)
        label.textAlignment = .left
        label.textColor = .black
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private(set) lazy var quantityLabel:UILabel = {
       let label = UILabel()
        label.font = UIFont.boldSystemFont(ofSize: 17)
        label.textAlignment = .left
        label.textColor = .blue
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private(set) lazy var noteLabel:UILabel = {
       let label = UILabel()
        label.font = UIFont.systemFont(ofSize: 14)
        label.textAlignment = .left
        label.textColor = .gray
        label.numberOfLines = 2
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private(set) lazy var itemBoughtLabel:UILabel = {
       let label = UILabel()
        label.font = UIFont.boldSystemFont(ofSize: 14)
        label.textAlignment = .left
        label.textColor = .black
        label.numberOfLines = 2
        label.text = "Bought:"
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private(set) lazy var switchButton: UISwitch = {
        let switchButton = UISwitch()
        switchButton.isEnabled = false
        switchButton.translatesAutoresizingMaskIntoConstraints = false
        return switchButton
    }()
    
    private(set) lazy var timeLabel:UILabel = {
       let label = UILabel()
        label.font = UIFont.systemFont(ofSize: 13, weight: .medium)
        label.textAlignment = .left
        label.textColor = .darkGray
        label.numberOfLines = 1
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        
        contentView.addSubview(cellContainerView)
        cellContainerView.addSubview(nameLabel)
        cellContainerView.addSubview(quantityLabel)
        cellContainerView.addSubview(noteLabel)
        cellContainerView.addSubview(itemBoughtLabel)
        cellContainerView.addSubview(switchButton)
        cellContainerView.addSubview(timeLabel)
        
        setupLayouts()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    func setupLayouts() {
        NSLayoutConstraint.activate([
            cellContainerView.topAnchor.constraint(equalTo: topAnchor, constant: 4),
            cellContainerView.leftAnchor.constraint(equalTo: leftAnchor),
            cellContainerView.rightAnchor.constraint(equalTo: rightAnchor),
            cellContainerView.bottomAnchor.constraint(equalTo: bottomAnchor, constant: -4)
        ])
        
        NSLayoutConstraint.activate([
            nameLabel.topAnchor.constraint(equalTo: cellContainerView.topAnchor, constant: 10),
            nameLabel.leftAnchor.constraint(equalTo: cellContainerView.leftAnchor, constant: 16),
            nameLabel.rightAnchor.constraint(equalTo: quantityLabel.leftAnchor, constant: 4),
        ])
        
        NSLayoutConstraint.activate([
            quantityLabel.topAnchor.constraint(equalTo: nameLabel.topAnchor),
            quantityLabel.rightAnchor.constraint(equalTo: cellContainerView.rightAnchor, constant: -16),
        ])
        
        NSLayoutConstraint.activate([
            noteLabel.topAnchor.constraint(equalTo: nameLabel.bottomAnchor, constant: 10),
            noteLabel.leftAnchor.constraint(equalTo: cellContainerView.leftAnchor, constant: 16),
            noteLabel.rightAnchor.constraint(equalTo: cellContainerView.rightAnchor, constant: 4),
        ])
        
        NSLayoutConstraint.activate([
            timeLabel.topAnchor.constraint(equalTo: noteLabel.bottomAnchor, constant: 10),
            timeLabel.leftAnchor.constraint(equalTo: cellContainerView.leftAnchor, constant: 16),
            timeLabel.widthAnchor.constraint(equalToConstant: 200)
        ])
        
        NSLayoutConstraint.activate([
            itemBoughtLabel.topAnchor.constraint(equalTo: timeLabel.topAnchor),
            itemBoughtLabel.rightAnchor.constraint(equalTo: switchButton.leftAnchor, constant: -14),
            itemBoughtLabel.centerYAnchor.constraint(equalTo: timeLabel.centerYAnchor)

        ])
        
        NSLayoutConstraint.activate([
            switchButton.topAnchor.constraint(equalTo: itemBoughtLabel.topAnchor),
            switchButton.rightAnchor.constraint(equalTo: cellContainerView.rightAnchor, constant: -16),
            switchButton.centerYAnchor.constraint(equalTo: itemBoughtLabel.centerYAnchor)
        ])
    }
}

#Preview {
    let vm = ShoppingListViewModel()
    let item1 = ShoppingItemModel(
        name: "Item is very big item",
        quantity: 2,
        note: "some very important note some very important note some very important note",
        isBought: false,
        buyingDate: Date()
    )
    let item2 = ShoppingItemModel(
        name: "Item is small big",
        quantity: 2,
        note: "some very important note some very important note some very important note",
        isBought: true,
        buyingDate: Date()
    )
    let item3 = ShoppingItemModel(
        name: "Item is medium item",
        quantity: 2,
        note: "some very important note some very important note some very important note",
        isBought: false,
        buyingDate: Date()
    )
    let item4 = ShoppingItemModel(
        name: "Item is super item",
        quantity: 2,
        note: "some very important note some very important note some very important note",
        isBought: true,
        buyingDate: Date()
    )
    vm.itemArray = [item1, item2, item3, item4]
    return ShoppingListView(viewModel: vm)
}
