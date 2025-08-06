//
//  Untitled.swift
//  ALSLFramework
//
//  Created by Minhajul Arafin Russel on 6/8/25.
//

import Testing
@testable import ALSLFramework

class MockStorageService: ShoppingListStorageService {
    var storedItems: [ShoppingItemModel] = []
    
    required init(storageProvider: StorageProvider = StorageProvider()) {}
    
    func checkIfExists(data: ShoppingItemModel) throws -> Bool {
        storedItems.contains { $0.name == data.name }
    }
    
    func fetchAll() throws -> [ShoppingItemModel] {
        storedItems
    }
    
    func saveData(data: ShoppingItemModel) throws {
        if try !checkIfExists(data: data) {
            storedItems.append(data)
        }
    }
    
    func updateData(oldData: ShoppingItemModel, newData: ShoppingItemModel) throws {
        storedItems.removeAll { $0.name == oldData.name }
        storedItems.append(newData)
    }
    
    func deleteFromList(data: ShoppingItemModel) throws {
        storedItems.removeAll { $0.name == data.name }
    }
}
