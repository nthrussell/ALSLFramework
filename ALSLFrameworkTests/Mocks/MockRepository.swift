//
//  MockRepository.swift
//  ALSLFramework
//
//  Created by Minhajul Arafin Russel on 6/8/25.
//

import Testing
@testable import ALSLFramework

class MockRepository: ShoppingListRepositoryService {
    var storageService: ShoppingListStorageService
    var apiService: ShoppingListAPIService
    
    var fetchItemsResult: Result<[ShoppingItemModel], Error> = .success([])
    var saveItemResult: Result<Void, Error> = .success(())
    var updateItemResult: Result<Void, Error> = .success(())
    var deleteItemResult: Result<Void, Error> = .success(())
    var syncWithRemoteResult: Result<Void, Error> = .success(())
    
    var savedItems: [ShoppingItemModel] = []
    var deletedItemName: String?
    
    init() {
        self.storageService = MockStorageService()
        self.apiService = MockAPIService()
    }
    
    func fetchItems() async throws -> [ShoppingItemModel] {
        try fetchItemsResult.get()
    }
    
    func saveItem(_ item: ShoppingItemModel) async throws {
        savedItems.append(item)
        try saveItemResult.get()
    }
    
    func updateItem(oldItem: ShoppingItemModel, newItem: ShoppingItemModel) async throws {
        savedItems.removeAll { $0.name == oldItem.name }
        savedItems.append(newItem)
        try updateItemResult.get()
    }
    
    func deleteItem(_ item: ShoppingItemModel) async throws {
        deletedItemName = item.name
        try deleteItemResult.get()
    }
    
    func syncWithRemote() async throws {
        try syncWithRemoteResult.get()
    }
}
