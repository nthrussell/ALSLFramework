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
    func updateData(oldData: ShoppingItemModel, newData: ShoppingItemModel) throws
    func deleteFromList(data: ShoppingItemModel) throws
}

internal class DefaultShoppingListStorageService: ShoppingListStorageService {
    private let storageProvider: StorageProvider
    
    required init(storageProvider: StorageProvider = StorageProvider()) {
        self.storageProvider = storageProvider
    }
    
    func checkIfExists(data: ShoppingItemModel) throws -> Bool {
        try storageProvider.checkIfExists(name: data.name)
    }
    
    func fetchAll() throws -> [ShoppingItemModel] {
        let value: [ShoppingList] = storageProvider.getAllData()
        return value.map { ShoppingItemModel.mapFromEntity($0) }
    }
    
    func saveData(data: ShoppingItemModel) throws {
        let dataExists = try checkIfExists(data: data)
        if dataExists { return }
        
        _ = data.mapToEntity(storageProvider.persistentContainer.viewContext)
        try storageProvider.saveContext()
    }
    
    func updateData(oldData: ShoppingItemModel, newData: ShoppingItemModel) throws {
        guard let existingItem = storageProvider.fetchFirstItem(byName: oldData.name) else {
            throw StorageError.itemNotFound
        }
        
        newData.updateEntity(existingItem)
        try storageProvider.saveContext()
    }
    
    func deleteFromList(data: ShoppingItemModel) throws {
        storageProvider.delete(name: data.name)
    }
}

extension DefaultShoppingListStorageService {
    private func updateEntity(_ entity: ShoppingList, with model: ShoppingItemModel) {
        entity.name = model.name
    }
}
