//
//  Untitled.swift
//  ALSLFramework
//
//  Created by Minhajul Arafin Russel on 5/8/25.
//

import Foundation
import Combine

internal final class ShoppingListViewModel {
    private let repository: ShoppingListRepositoryService
    
    @Published var itemArray = [ShoppingItemModel]()
    @Published var searchText: String = ""
    @Published var showPurchasedItems = false
    @Published var sortAscending = true
    
    @Published var isLoading = false
    @Published var error: Error?
    
    var displayedItems: [ShoppingItemModel] {
        let filteredItems = showPurchasedItems ? itemArray : itemArray.filter { !$0.isBought }
        
        let searchedItems: [ShoppingItemModel]
        if searchText.isEmpty {
            searchedItems = filteredItems
        } else {
            let query = searchText.lowercased()
            searchedItems = filteredItems.filter {
                $0.name.lowercased().contains(query) ||
                ($0.note?.lowercased().contains(query) ?? false)
            }
        }
        
        return searchedItems.sorted {
            guard let date1 = $0.buyingDate, let date2 = $1.buyingDate else {
                return sortAscending
            }
            return sortAscending ? date1 < date2 : date1 > date2
        }
    }
    
    var reloadPublisher: AnyPublisher<Void, Never> {
        Publishers.CombineLatest3($showPurchasedItems, $searchText, $sortAscending)
            .map { _ in () }
            .eraseToAnyPublisher()
    }
    
    var cancellable = Set<AnyCancellable>()
    
    init(repository: ShoppingListRepositoryService = DefaultShoppingListRepositoryService()) {
        self.repository = repository
    }
    
    func getAllItems() async throws {
        isLoading = true
        error = nil
        
        do {
            itemArray = try await repository.fetchItems()
        } catch {
            self.error = error
        }
        
        isLoading = false
    }
    
    func saveItem(data: ShoppingItemModel) async throws {
        do {
            try await repository.saveItem(data)
            try await getAllItems()
        } catch {
            self.error = error
        }
    }
    
    func updateItem(oldData: ShoppingItemModel, newData: ShoppingItemModel) async throws {
        do {
            try await repository.updateItem(oldItem: oldData, newItem: newData)
            try await getAllItems()
        } catch {
            self.error = error
        }
    }
    
    func deleteItem(data: ShoppingItemModel) async throws {
        do {
            try await repository.deleteItem(data)
            try await getAllItems()
        } catch {
            self.error = error
        }
    }
    
    func syncWithRemote() async {
        isLoading = true
        do {
            try await repository.syncWithRemote()
            try await getAllItems()
        } catch {
            self.error = error
        }
        isLoading = false
    }
}
