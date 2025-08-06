//
//  Untitled.swift
//  ALSLFramework
//
//  Created by Minhajul Arafin Russel on 5/8/25.
//

import Foundation
import Combine

internal final class ShoppingListViewModel {
    var storageService: ShoppingListStorageService
    
    @Published var itemArray = [ShoppingItemModel]()
    @Published var searchText: String = ""
    @Published var showPurchasedItems = false
    @Published var sortAscending = true
    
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
    
    
    init(storageService: ShoppingListStorageService = DefaultShoppingListStorageService()) {
        self.storageService = storageService
    }
    
    func getAllItems() throws {
        let allData = try storageService.fetchAll()
        itemArray = allData
    }
    
    func saveItem(data: ShoppingItemModel) throws {
        try storageService.saveData(data: data)
    }
    
    func updateItem(oldData: ShoppingItemModel, newData: ShoppingItemModel) throws {
        try storageService.updateData(oldData: oldData, newData: newData)
    }
    
    func deleteItem(data: ShoppingItemModel) throws {
        try storageService.deleteFromList(data: data)
    }
}
