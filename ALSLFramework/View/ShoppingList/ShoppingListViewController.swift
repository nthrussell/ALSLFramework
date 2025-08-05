//
//  ShoppingListViewController.swift
//  ALSLFramework
//
//  Created by Minhajul Arafin Russel on 5/8/25.
//

import UIKit

public class ShoppingListViewController: UIViewController {
    var shoppingListView: ShoppingListView!
    var viewModel: ShoppingListViewModel!
    var addItemView: AddItemView!
    
    public override func viewDidLoad() {
        super.viewDidLoad()
        setupNavigationBar()
    }
    
    public override func loadView() {
        viewModel = ShoppingListViewModel()
        shoppingListView = ShoppingListView(viewModel: viewModel)
        self.view = shoppingListView
    }
    
    public func setupNavigationBar() {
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
    
    private func handleAddItem(item: ShoppingItem) {
        print("name:\(item.name), quantity:\(item.quantity), note:\(item.note ?? ""), isBought:\(item.isBought)")
        
        shoppingListView.tableView.reloadData()
    }
}

#Preview {
    let rootVC = ShoppingListViewController()
    let navController = UINavigationController(rootViewController: rootVC)
    return navController
}
