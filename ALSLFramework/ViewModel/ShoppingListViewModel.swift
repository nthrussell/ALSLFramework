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
    
    var displayedItems: [ShoppingItemModel] {
        return showPurchasedItems ? itemArray : itemArray.filter { !$0.isBought }
    }
    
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
