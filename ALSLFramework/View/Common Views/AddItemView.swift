//
//  AddItemView.swift
//  ALSLFramework
//
//  Created by Minhajul Arafin Russel on 5/8/25.
//

import UIKit

struct ShoppingItem {
    var name: String
    var quantity: Int
    var note: String?
    var isBought: Bool
}

class AddItemView: UIView {
    
    private(set) lazy var containerView: UIView = {
        let view = UIView()
        view.backgroundColor = .black.withAlphaComponent(0.65)
        view.layer.cornerRadius = 12
        view.layer.masksToBounds = true
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()
        
    private(set) lazy var nameTextField: UITextField = {
        let textField = UITextField()
        textField.placeholder = "Item name"
        textField.borderStyle = .roundedRect
        textField.translatesAutoresizingMaskIntoConstraints = false
        return textField
    }()
    
    private(set) lazy var quantityLabel: UILabel = {
        let label = UILabel()
        label.text = "Quantity: 1"
        label.textColor = .white
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private(set) lazy var increaseQuantityButton: UIButton = {
        let button = UIButton(type: .system)
        button.setTitle("+", for: .normal)
        button.titleLabel?.font = UIFont.boldSystemFont(ofSize: 30)
        button.setTitleColor(.white, for: .normal)
        button.addTarget(self, action: #selector(increaseQuantity), for: .touchUpInside)
        button.translatesAutoresizingMaskIntoConstraints = false
        return button
    }()
    
    private(set) lazy var noteTextField: UITextField = {
        let textField = UITextField()
        textField.placeholder = "Notes (optional)"
        textField.borderStyle = .roundedRect
        textField.translatesAutoresizingMaskIntoConstraints = false
        return textField
    }()
    
    private(set) lazy var boughtSwitch: UISwitch = {
        let switchControl = UISwitch()
        switchControl.isOn = false
        switchControl.translatesAutoresizingMaskIntoConstraints = false
        return switchControl
    }()
    
    private(set) lazy var boughtLabel: UILabel = {
        let label = UILabel()
        label.text = "Bought:"
        label.textColor = .white
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private(set) lazy var addButton: UIButton = {
        let button = UIButton(type: .system)
        button.setTitle("Add", for: .normal)
        button.backgroundColor = .systemBlue
        button.setTitleColor(.white, for: .normal)
        button.layer.cornerRadius = 8
        button.addTarget(self, action: #selector(addButtonTapped), for: .touchUpInside)
        button.translatesAutoresizingMaskIntoConstraints = false
        return button
    }()
    
    private(set) lazy var closeButton: UIButton = {
        let button = UIButton(type: .system)
        button.setTitle("Close", for: .normal)
        button.backgroundColor = .systemRed
        button.setTitleColor(.white, for: .normal)
        button.layer.cornerRadius = 8
        button.addTarget(self, action: #selector(closeButtonTapped), for: .touchUpInside)
        button.translatesAutoresizingMaskIntoConstraints = false
        return button
    }()
    
    private(set) lazy var buttonStackView: UIStackView = {
        let stackView = UIStackView(arrangedSubviews: [closeButton, addButton])
        stackView.axis = .horizontal
        stackView.distribution = .fillEqually
        stackView.spacing = 16
        stackView.translatesAutoresizingMaskIntoConstraints = false
        return stackView
    }()
    
    private var quantity: Int = 1
    var onAddTapped: ((ShoppingItem) -> Void)?
    var onCloseTapped: (() -> Void)?
        
    override init(frame: CGRect) {
        super.init(frame: frame)
        setupView()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
        
    private func setupView() {
        backgroundColor = .white
        layer.cornerRadius = 12
        layer.masksToBounds = true
        
        addSubview(containerView)
        
        containerView.addSubview(nameTextField)
        containerView.addSubview(quantityLabel)
        containerView.addSubview(increaseQuantityButton)
        containerView.addSubview(noteTextField)
        containerView.addSubview(boughtLabel)
        containerView.addSubview(boughtSwitch)
        containerView.addSubview(buttonStackView)
        
        setupConstraints()
    }
    
    private func setupConstraints() {
        let padding: CGFloat = 16
        
        NSLayoutConstraint.activate([
            containerView.centerXAnchor.constraint(equalTo: centerXAnchor),
            containerView.centerYAnchor.constraint(equalTo: centerYAnchor),
            containerView.topAnchor.constraint(equalTo: topAnchor),
            containerView.leadingAnchor.constraint(equalTo: leadingAnchor),
            containerView.trailingAnchor.constraint(equalTo: trailingAnchor),
            containerView.bottomAnchor.constraint(equalTo: bottomAnchor),
        ])
        
        NSLayoutConstraint.activate([
            nameTextField.topAnchor.constraint(equalTo: containerView.topAnchor, constant: padding),
            nameTextField.leadingAnchor.constraint(equalTo: containerView.leadingAnchor, constant: padding),
            nameTextField.trailingAnchor.constraint(equalTo: containerView.trailingAnchor, constant: -padding),
            nameTextField.heightAnchor.constraint(equalToConstant: 40),
        ])
        
        NSLayoutConstraint.activate([
            quantityLabel.topAnchor.constraint(equalTo: nameTextField.bottomAnchor, constant: padding),
            quantityLabel.leadingAnchor.constraint(equalTo: containerView.leadingAnchor, constant: padding)
        ])
        
        NSLayoutConstraint.activate([
            increaseQuantityButton.centerYAnchor.constraint(equalTo: quantityLabel.centerYAnchor),
            increaseQuantityButton.leadingAnchor.constraint(equalTo: quantityLabel.trailingAnchor, constant: 8),
            increaseQuantityButton.widthAnchor.constraint(equalToConstant: 30)
        ])
        
        NSLayoutConstraint.activate([
            noteTextField.topAnchor.constraint(equalTo: quantityLabel.bottomAnchor, constant: padding),
            noteTextField.leadingAnchor.constraint(equalTo: containerView.leadingAnchor, constant: padding),
            noteTextField.trailingAnchor.constraint(equalTo: containerView.trailingAnchor, constant: -padding),
            noteTextField.heightAnchor.constraint(equalToConstant: 40)
        ])
        
        NSLayoutConstraint.activate([
            boughtLabel.topAnchor.constraint(equalTo: noteTextField.bottomAnchor, constant: padding),
            boughtLabel.leadingAnchor.constraint(equalTo: containerView.leadingAnchor, constant: padding)
        ])
        
        NSLayoutConstraint.activate([
            boughtSwitch.centerYAnchor.constraint(equalTo: boughtLabel.centerYAnchor),
            boughtSwitch.leadingAnchor.constraint(equalTo: boughtLabel.trailingAnchor, constant: 8)
        ])
        
        NSLayoutConstraint.activate([
            buttonStackView.topAnchor.constraint(equalTo: boughtLabel.bottomAnchor, constant: padding),
            buttonStackView.leadingAnchor.constraint(equalTo: containerView.leadingAnchor, constant: padding),
            buttonStackView.trailingAnchor.constraint(equalTo: containerView.trailingAnchor, constant: -padding),
            buttonStackView.bottomAnchor.constraint(equalTo: containerView.bottomAnchor, constant: -padding),
            buttonStackView.heightAnchor.constraint(equalToConstant: 44)
        ])
    }
        
    @objc private func increaseQuantity() {
        quantity += 1
        quantityLabel.text = "Quantity: \(quantity)"
    }
    
    @objc private func addButtonTapped() {
        let name = nameTextField.text ?? ""
        let note = noteTextField.text?.isEmpty ?? true ? nil : noteTextField.text
        let isBought = boughtSwitch.isOn
        
        let item = ShoppingItem(
            name: name,
            quantity: quantity,
            note: note,
            isBought: isBought
        )
        onAddTapped?(item)
    }
    
    @objc private func closeButtonTapped() {
        onCloseTapped?()
    }
}

#Preview {
    AddItemView()
}
