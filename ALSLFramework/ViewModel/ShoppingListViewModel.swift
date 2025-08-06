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
    @Published var showPurchasedItems = false
    @Published var searchText: String = ""
    
    var displayedItems: [ShoppingItemModel] {
        let filteredItems = showPurchasedItems ? itemArray : itemArray.filter { !$0.isBought }
        
        guard !searchText.isEmpty else { return filteredItems }
        
        let searchLowercased = searchText.lowercased()
        return filteredItems.filter {
            $0.name.lowercased().contains(searchLowercased) ||
            ($0.note?.lowercased().contains(searchLowercased) ?? false)
        }
    }
    
    var reloadPublisher: AnyPublisher<Void, Never> {
        Publishers.CombineLatest($showPurchasedItems, $searchText)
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
