//
//  StorageProvider.swift
//  ALSLFramework
//
//  Created by Minhajul Arafin Russel on 5/8/25.
//

import CoreData

internal enum StoreType {
    case inMemory, persisted
}

internal enum StorageError: Error {
    case itemNotFound
    case fetchError(Error)
    case saveFailed(Error)
}

internal class StorageProvider {
    var persistentContainer: NSPersistentContainer
    
    static var managedObjectModel: NSManagedObjectModel = {
        let bundle = Bundle(for: StorageProvider.self)
        guard let url = bundle.url(forResource: "SLDataModel", withExtension: "momd") else {
            fatalError("Failed to find SLDataModel.momd")
        }
        
        guard let model = NSManagedObjectModel(contentsOf: url) else {
            fatalError("Failed to load model from: \(url)")
        }
        
        return model
    }()
    
    init(storeType: StoreType = .persisted) {
        persistentContainer = NSPersistentContainer(name: "SLDataModel", managedObjectModel: Self.managedObjectModel)
        
        if storeType == .inMemory {
            persistentContainer.persistentStoreDescriptions.first?.url = URL(fileURLWithPath: "/dev/null")
        }
        
        persistentContainer.loadPersistentStores { description, error in
            if let error = error {
                fatalError("CoreData failed to load with error:\(error)")
            }
        }
    }
}

extension StorageProvider {
    func checkIfExists(name: String) throws -> Bool {
        let fetchRequest: NSFetchRequest<ShoppingList> = ShoppingList.fetchRequest()
        fetchRequest.predicate = NSPredicate(format: "name == %@", name)
        
        let data = try? persistentContainer.viewContext.fetch(fetchRequest)
        guard let item = data, item.count > 0 else { return false }
        let ifExists = item.first?.name == name
        return ifExists
    }
}

extension StorageProvider {
    func fetchFirstItem(byName name: String) -> ShoppingList? {
        let fetchRequest: NSFetchRequest<ShoppingList> = ShoppingList.fetchRequest()
        fetchRequest.predicate = NSPredicate(format: "name == %@", name)
        fetchRequest.fetchLimit = 1
        
        do {
            let results = try persistentContainer.viewContext.fetch(fetchRequest)
            return results.first
        } catch {
            debugPrint("CoreData fetchShoppingList error: \(error)")
            return nil
        }
    }
}

extension StorageProvider {
    func saveContext() throws {
        guard persistentContainer.viewContext.hasChanges else { return }
        do {
            try persistentContainer.viewContext.save()
        } catch {
            persistentContainer.viewContext.rollback()
            throw StorageError.saveFailed(error)
        }
    }
}


extension StorageProvider {
    func getAllData() -> [ShoppingList] {
        let fetchRequest: NSFetchRequest<ShoppingList> = ShoppingList.fetchRequest()
        fetchRequest.sortDescriptors = [NSSortDescriptor(key: "buyingDate", ascending: true)]
        
        do {
            return try persistentContainer.viewContext.fetch(fetchRequest)
        } catch {
            debugPrint("CoreData fetching Error:\(error)")
            return []
        }
    }
}

extension StorageProvider {
    func delete(name: String) {
        do {
            let fetchRequest: NSFetchRequest<ShoppingList> = ShoppingList.fetchRequest()
            fetchRequest.predicate = NSPredicate(format: "name == %@", name)
            
            let items = try persistentContainer.viewContext.fetch(fetchRequest)
            for item in items {
                persistentContainer.viewContext.delete(item)
            }
            try saveContext()
        } catch {
            debugPrint("CoreData Delete Error:\(error)")
        }
    }
}
