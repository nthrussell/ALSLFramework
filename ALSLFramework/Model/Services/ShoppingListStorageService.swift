//
//  ShoppingListStorageService.swift
//  ALSLFramework
//
//  Created by Minhajul Arafin Russel on 5/8/25.
//

import CoreData

internal protocol ShoppingListStorageService {
    init(storageProvider: StorageProvider)
    func fetchAll() throws -> [ShoppingItemModel]
    func saveData(data: ShoppingItemModel) throws
    func deleteFromList(data: ShoppingItemModel) throws
}

internal class DefaultShoppingListStorageService: ShoppingListStorageService {
    private let storageProvider: StorageProvider
    
    required init(storageProvider: StorageProvider = StorageProvider()) {
        self.storageProvider = storageProvider
    }
    
    func fetchAll() throws -> [ShoppingItemModel] {
        let value: [ShoppingList] = storageProvider.getAllData()
        return value.map { ShoppingItemModel.mapFromEntity($0) }
    }
    
    func saveData(data: ShoppingItemModel) throws {
        _ = data.mapToEntity(storageProvider.persistentContainer.viewContext)
        storageProvider.saveContext()
    }
    
    func deleteFromList(data: ShoppingItemModel) throws {
        storageProvider.delete(name: data.name)
    }
}
