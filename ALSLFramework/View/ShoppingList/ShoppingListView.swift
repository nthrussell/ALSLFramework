//
//  ShoppingListView.swift
//  ALSLFramework
//
//  Created by Minhajul Arafin Russel on 5/8/25.
//

import UIKit
import Combine

internal class ShoppingListView: UIView {
    
    private(set) lazy var searchBar:UISearchBar = {
        let searchbar = UISearchBar()
        searchbar.searchBarStyle = .default
        searchbar.delegate = self
        searchbar.translatesAutoresizingMaskIntoConstraints = false
        return searchbar
    }()
    
    private(set) lazy var boughtItemLabel:UILabel = {
       let label = UILabel()
        label.font = UIFont.boldSystemFont(ofSize: 18)
        label.textAlignment = .left
        label.textColor = .black
        label.numberOfLines = 2
        label.text = "Bought Items:"
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private(set) lazy var boughtSwitchButton: UISwitch = {
        let switchButton = UISwitch()
        switchButton.isEnabled = true
        switchButton.addTarget(self, action: #selector(boughtSwitchValueChanged(_:)), for: .valueChanged)
        switchButton.translatesAutoresizingMaskIntoConstraints = false
        return switchButton
    }()
    
    private(set) lazy var sortLabel:UILabel = {
       let label = UILabel()
        label.font = UIFont.boldSystemFont(ofSize: 18)
        label.textAlignment = .left
        label.textColor = .black
        label.numberOfLines = 2
        label.text = "Sory by ascending:"
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private(set) lazy var sortSwitchButton: UISwitch = {
        let switchButton = UISwitch()
        switchButton.isEnabled = true
        switchButton.addTarget(self, action: #selector(sortSwitchValueChanged(_:)), for: .valueChanged)
        switchButton.translatesAutoresizingMaskIntoConstraints = false
        return switchButton
    }()
    
    private(set) lazy var tableView:UITableView = {
        let tableView = UITableView()
        tableView.dataSource = self
        tableView.delegate = self
        tableView.register(ShoppingListCell.self, forCellReuseIdentifier: ShoppingListCell.identifier)
        tableView.translatesAutoresizingMaskIntoConstraints = false
        return tableView
    }()
    
    var viewModel: ShoppingListViewModel!
    var onTapEdit: ((ShoppingItemModel) -> Void)?
    var cancellable = Set<AnyCancellable>()
    
    init(frame: CGRect = .zero, viewModel: ShoppingListViewModel) {
        self.viewModel = viewModel
        super.init(frame: frame)
        backgroundColor = .white
        
        addSubview(searchBar)
        addSubview(boughtItemLabel)
        addSubview(boughtSwitchButton)
        addSubview(sortLabel)
        addSubview(sortSwitchButton)
        addSubview(tableView)
       
        setupLayout()
        reloadPublisher()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    func setupLayout() {
        
        NSLayoutConstraint.activate([
            searchBar.topAnchor.constraint(equalTo: safeAreaLayoutGuide.topAnchor),
            searchBar.leftAnchor.constraint(equalTo: leftAnchor),
            searchBar.rightAnchor.constraint(equalTo: rightAnchor),
            searchBar.heightAnchor.constraint(equalToConstant: 50)
        ])
        
        NSLayoutConstraint.activate([
            boughtItemLabel.topAnchor.constraint(equalTo: searchBar.bottomAnchor, constant: 10),
            boughtItemLabel.leftAnchor.constraint(equalTo: leftAnchor, constant: 16),
            boughtItemLabel.widthAnchor.constraint(equalToConstant: 100),
            boughtItemLabel.heightAnchor.constraint(equalToConstant: 80),
        ])
        
        NSLayoutConstraint.activate([
            boughtSwitchButton.leftAnchor.constraint(equalTo: boughtItemLabel.rightAnchor, constant: 16),
            boughtSwitchButton.centerYAnchor.constraint(equalTo: boughtItemLabel.centerYAnchor)
        ])
        
        NSLayoutConstraint.activate([
            sortLabel.topAnchor.constraint(equalTo: searchBar.bottomAnchor, constant: 10),
            sortLabel.leftAnchor.constraint(equalTo: boughtSwitchButton.rightAnchor, constant: 16),
            sortLabel.widthAnchor.constraint(equalToConstant: 100),
            sortLabel.heightAnchor.constraint(equalToConstant: 80),
        ])
        
        NSLayoutConstraint.activate([
            sortSwitchButton.leftAnchor.constraint(equalTo: sortLabel.rightAnchor, constant: 16),
            sortSwitchButton.centerYAnchor.constraint(equalTo: boughtItemLabel.centerYAnchor)
        ])
        
        NSLayoutConstraint.activate([
            tableView.topAnchor.constraint(equalTo: boughtItemLabel.bottomAnchor, constant: 10),
            tableView.leftAnchor.constraint(equalTo: leftAnchor),
            tableView.rightAnchor.constraint(equalTo: rightAnchor),
            tableView.bottomAnchor.constraint(equalTo: safeAreaLayoutGuide.bottomAnchor)
        ])
    }
}

extension ShoppingListView {
    @objc private func boughtSwitchValueChanged(_ sender: UISwitch) {
        let switchState = sender.isOn
        viewModel?.showPurchasedItems = switchState
    }
    
    @objc private func sortSwitchValueChanged(_ sender: UISwitch) {
        let switchState = sender.isOn
        viewModel?.sortAscending = switchState
    }
    
    func reloadPublisher() {
        viewModel?.reloadPublisher
            .receive(on: DispatchQueue.main)
            .sink { [weak self] _ in
                self?.tableView.reloadData()
            }
            .store(in: &cancellable)
    }
}

extension ShoppingListView: UITableViewDataSource {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        guard let viewModel = viewModel else { return 0 }
        return viewModel.displayedItems.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(
            withIdentifier: ShoppingListCell.identifier,
            for: indexPath
        ) as! ShoppingListCell
        
        guard let viewModel = viewModel else { return cell }
        let data = viewModel.displayedItems[indexPath.row]
        
        cell.nameLabel.text = data.name
        cell.quantityLabel.text = "Qty: \(data.quantity)"
        cell.noteLabel.text = data.note ?? ""
        cell.timeLabel.text = data.formattedDate
        cell.switchButton.isOn = data.isBought
        
        return cell
    }
}

extension ShoppingListView: UITableViewDelegate {
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return 130
    }
    
    func tableView(_ tableView: UITableView, trailingSwipeActionsConfigurationForRowAt indexPath: IndexPath) -> UISwipeActionsConfiguration? {
        
        let delete = UIContextualAction(style: .destructive, title: "Delete") { [weak self] (_, _, completion) in
            self?.deleteItem(at: indexPath)
            completion(true)
        }
        
        let edit = UIContextualAction(style: .normal, title: "Edit") { [weak self] (_, _, completion) in
            self?.editItem(at: indexPath)
            completion(true)
        }
        edit.backgroundColor = .systemBlue
        
        return UISwipeActionsConfiguration(actions: [delete, edit])
    }
    
    private func deleteItem(at indexPath: IndexPath) {
        guard let viewModel = viewModel else { return }
        let data = viewModel.displayedItems[indexPath.row]

        Task {
            do {
                try await viewModel.deleteItem(data: data)
            } catch {
                Logger.log("Deleting data error: \(error)")
            }
        }
    }
    
    private func editItem(at indexPath: IndexPath) {
        guard let viewModel = viewModel else { return }
        let data = viewModel.displayedItems[indexPath.row]
        onTapEdit?(data)
    }
    
}

extension ShoppingListView: UISearchBarDelegate {
    func searchBar(_ searchBar: UISearchBar, textDidChange searchText: String) {
        viewModel?.searchText = searchText
    }
    
    func searchBarSearchButtonClicked(_ searchBar: UISearchBar) {
        searchBar.resignFirstResponder()
    }
    
    func searchBarCancelButtonClicked(_ searchBar: UISearchBar) {
        searchBar.text = ""
        viewModel?.searchText = ""
        searchBar.resignFirstResponder()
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
