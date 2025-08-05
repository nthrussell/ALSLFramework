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
        showAddItemView()
    }
    
    @objc private func getAllItems() {
        do {
            try viewModel.getAllItems()
            shoppingListView.tableView.reloadData()
        } catch {
            print("Could not getAllItems: \(error)")
        }
    }
}

extension ShoppingListViewController {
    private func showAddItemView() {
        addItemView = AddItemView()
        guard let addItemView = addItemView else { return }
        addItemView.translatesAutoresizingMaskIntoConstraints = false
        
        view.addSubview(addItemView)
        
        NSLayoutConstraint.activate([
            addItemView.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            addItemView.centerYAnchor.constraint(equalTo: view.centerYAnchor),
            addItemView.widthAnchor.constraint(equalToConstant: 250),
            addItemView.heightAnchor.constraint(equalToConstant: 300)
        ])
        
        addItemView.onAddTapped = { [weak self] item in
            guard let self = self else { return }
            dismissAddItemView()
            handleAddItem(item: item)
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
        do {
            try viewModel.saveItem(data: item)
        } catch {
            print("Could not save item: \(error)")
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
