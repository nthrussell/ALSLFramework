//
//  ShoppingListViewController.swift
//  ALSLFramework
//
//  Created by Minhajul Arafin Russel on 5/8/25.
//

import UIKit
import CoreData

final class ShoppingListViewController: UIViewController {
    private var shoppingListView: ShoppingListView!
    private var viewModel: ShoppingListViewModel!
    private var addItemView: AddItemView!
    
    public override func viewDidLoad() {
        super.viewDidLoad()
        setupNavigationBar()
        
        let didSaveNotification = NSManagedObjectContext.didSaveObjectsNotification
        NotificationCenter.default.addObserver(self,
                                               selector: #selector(getAllItems),
                                               name: didSaveNotification,
                                               object: nil)
    }
    
    public override func loadView() {
        viewModel = ShoppingListViewModel()
        shoppingListView = ShoppingListView(viewModel: viewModel)
        shoppingListView.onTapEdit = { [weak self] item in
            guard let self = self else { return }
            showAddItemView(with: item)
        }
        
        self.view = shoppingListView
    }
    
    public override func viewDidAppear(_ animated: Bool) {
        getAllItems()
    }
    
    private func setupNavigationBar() {
        navigationItem.title = "Shopping List"
        
        let addButton = UIBarButtonItem(
            image: UIImage(systemName: "plus"),
            style: .plain,
            target: self,
            action: #selector(addButtonTapped))
        
        navigationItem.rightBarButtonItem = addButton
    }
    
    @objc private func addButtonTapped() {
        showAddItemView(with: nil)
    }
    
    @objc private func getAllItems() {
        Task {
            do {
                try await viewModel.getAllItems()
                shoppingListView.tableView.reloadData()
            } catch {
                Logger.log("Could not getAllItems: \(error)")
            }
        }
    }
}

extension ShoppingListViewController {
    private func showAddItemView(with item: ShoppingItemModel?) {
        addItemView = AddItemView()
        guard let addItemView = addItemView else { return }
        addItemView.translatesAutoresizingMaskIntoConstraints = false
        
        view.addSubview(addItemView)
        
        if let item = item {
            addItemView.nameTextField.text = item.name
            addItemView.quantity = item.quantity
            addItemView.quantityLabel.text = "Quantity: \(item.quantity)"
            addItemView.noteTextField.text = item.note
            addItemView.boughtSwitch.isOn = item.isBought
            addItemView.buyingDate = item.buyingDate ?? Date()
        }
        
        NSLayoutConstraint.activate([
            addItemView.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            addItemView.centerYAnchor.constraint(equalTo: view.centerYAnchor),
            addItemView.widthAnchor.constraint(equalToConstant: 250),
            addItemView.heightAnchor.constraint(equalToConstant: 300)
        ])
        
        addItemView.onAddTapped = { [weak self] newItem in
            guard let self = self else { return }
            
            if (newItem.name.isEmpty) || (newItem.quantity == 0) {
                Logger.log("name or quantity can not be empty")
                return
            }
            
            dismissAddItemView()

            if let oldItem = item {
                handleUpdateItem(oldItem: oldItem, newItem: newItem)
            } else {
                handleAddItem(item: newItem)
            }
        }
        
        addItemView.onCloseTapped = { [weak self] in
            guard let self = self else { return }
            dismissAddItemView()
        }
        
        addItemView.alpha = 0
        addItemView.transform = CGAffineTransform(scaleX: 0.8, y: 0.8)
        UIView.animate(withDuration: 0.3) {
            addItemView.alpha = 1
            addItemView.transform = .identity
        }
    }
    
    private func dismissAddItemView() {
        guard let addItemView = addItemView else { return }
        
        UIView.animate(withDuration: 0.2, animations: {
            addItemView.alpha = 0
            addItemView.transform = CGAffineTransform(scaleX: 0.8, y: 0.8)
        }) { _ in
            addItemView.removeFromSuperview()
            self.addItemView = nil
        }
    }
    
    private func handleAddItem(item: ShoppingItemModel) {
        Task {
            do {
                try await viewModel.saveItem(data: item)
            } catch {
                Logger.log("Could not save item: \(error)")
            }
        }
    }
    
    private func handleUpdateItem(oldItem: ShoppingItemModel, newItem: ShoppingItemModel) {
        Task {
            do {
                try await viewModel.updateItem(oldData: oldItem, newData: newItem)
            } catch {
                Logger.log("Could not update item: \(error)")
            }
        }
    }

}

extension ShoppingListViewController: ShoppingListFactoryProtocol {
    public func present(from parent: UIViewController) {
        let navController = UINavigationController(rootViewController: self)
        parent.present(navController, animated: true)
    }
}

#Preview {
    let rootVC = ShoppingListViewController()
    let navController = UINavigationController(rootViewController: rootVC)
    return navController
}
