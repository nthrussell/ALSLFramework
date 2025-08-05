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
    func saveContext() {
        do {
            try persistentContainer.viewContext.save()
        } catch {
            persistentContainer.viewContext.rollback()
        }
    }
}

extension StorageProvider {
    func getAllData() -> [ShoppingList] {
        let fetchRequest: NSFetchRequest<ShoppingList> = ShoppingList.fetchRequest()
        fetchRequest.sortDescriptors = [NSSortDescriptor(key: "name", ascending: true)]
        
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
            
            let pokemonsDetails = try persistentContainer.viewContext.fetch(fetchRequest)
            for pokemon in pokemonsDetails {
                persistentContainer.viewContext.delete(pokemon)
            }
            saveContext()
        } catch {
            debugPrint("CoreData Delete Error:\(error)")
        }
    }
}
