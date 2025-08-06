//
//  ShoppingListRepositoryService.swift
//  ALSLFramework
//
//  Created by Minhajul Arafin Russel on 6/8/25.
//

import Foundation
import CoreData
import Combine

protocol ShoppingListRepositoryService {
    var storageService: ShoppingListStorageService { get set }
    var apiService: ShoppingListAPIService { get set }
    
    func fetchItems() async throws -> [ShoppingItemModel]
    func saveItem(_ item: ShoppingItemModel) async throws
    func updateItem(oldItem: ShoppingItemModel, newItem: ShoppingItemModel) async throws
    func deleteItem(_ item: ShoppingItemModel) async throws
    func syncWithRemote() async throws
}

class DefaultShoppingListRepositoryService: ShoppingListRepositoryService {
    var storageService: ShoppingListStorageService
    var apiService: ShoppingListAPIService
    
    private let syncActor = ShoppingListSyncActor()
    
    init(
        storageService: ShoppingListStorageService = DefaultShoppingListStorageService(),
        apiService: ShoppingListAPIService = DefaultShoppingListAPIService()
    ) {
        self.storageService = storageService
        self.apiService = apiService
    }
    
    func fetchItems() async throws -> [ShoppingItemModel] {
        let localItems = try storageService.fetchAll()
        
        if !localItems.isEmpty {
            Task {
                try? await syncWithRemote()
            }
            return localItems
        }
        
        let remoteItems = try await apiService.fetchShoppingItems()
        try await saveItemsToLocalStorage(remoteItems)
        return remoteItems
    }
    
    func saveItem(_ item: ShoppingItemModel) async throws {
        try storageService.saveData(data: item)
        
        do {
            var _ = try await apiService.uploadShoppingItems([item])
        } catch {
            Logger.log("error uploading item: \(error.localizedDescription)")
        }
    }
    
    func updateItem(oldItem: ShoppingItemModel, newItem: ShoppingItemModel) async throws {
        try storageService.updateData(oldData: oldItem, newData: newItem)
        
        do {
            var _ =  try await apiService.uploadShoppingItems([newItem])
        } catch {
            Logger.log("error updating Item item: \(error.localizedDescription)")
        }
    }
    
    func deleteItem(_ item: ShoppingItemModel) async throws {
        try storageService.deleteFromList(data: item)
        
        do {
            var _ = try await apiService.deleteShoppingItem(item)
        } catch {
            Logger.log("error deleting Item item: \(error.localizedDescription)")
        }
    }
    
    func syncWithRemote() async throws {
        try await syncActor.sync {
            let localItems = try self.storageService.fetchAll()
            let remoteItems = try await self.apiService.fetchShoppingItems()
            
            // Merge strategy: last-write-wins based on buyingDate
            let mergedItems = self.mergeItems(local: localItems, remote: remoteItems)
            
            // Save merged result to local storage
            try await self.saveItemsToLocalStorage(mergedItems)
            
            // Upload any local changes that might be newer than remote
            let localChanges = self.findLocalChanges(local: localItems, remote: remoteItems)
            
            if !localChanges.isEmpty {
                let _ = try await self.apiService.uploadShoppingItems(localChanges)
            }
        }
    }
    
}

extension DefaultShoppingListRepositoryService {
    private func saveItemsToLocalStorage(_ items: [ShoppingItemModel]) async throws {
        let existingItems = try storageService.fetchAll()
        for item in existingItems {
            try storageService.deleteFromList(data: item)
        }
        
        for item in items {
            try storageService.saveData(data: item)
        }
    }
    
    private func mergeItems(local: [ShoppingItemModel], remote: [ShoppingItemModel]) -> [ShoppingItemModel] {
        var combined = [ShoppingItemModel]()
        var allNames = Set<String>()
        
        // Add all remote items (newest first based on buyingDate)
        for item in remote.sorted(by: { ($0.buyingDate ?? Date.distantPast) > ($1.buyingDate ?? Date.distantPast) }) {
            if !allNames.contains(item.name) {
                combined.append(item)
                allNames.insert(item.name)
            }
        }
        
        // Add local items that aren't in remote or are newer than remote
        for item in local.sorted(by: { ($0.buyingDate ?? Date.distantPast) > ($1.buyingDate ?? Date.distantPast) }) {
            if !allNames.contains(item.name) {
                combined.append(item)
                allNames.insert(item.name)
            } else if let localDate = item.buyingDate,
                      let remoteItem = remote.first(where: { $0.name == item.name }),
                      let remoteDate = remoteItem.buyingDate,
                      localDate > remoteDate {
                // Replace with local version if it's newer
                if let index = combined.firstIndex(where: { $0.name == item.name }) {
                    combined[index] = item
                }
            }
        }
        
        return combined
    }
    
    private func findLocalChanges(local: [ShoppingItemModel], remote: [ShoppingItemModel]) -> [ShoppingItemModel] {
        var changes = [ShoppingItemModel]()
        
        for localItem in local {
            if let remoteItem = remote.first(where: { $0.name == localItem.name }) {
                // Item exists in both - check if local is newer
                if let localDate = localItem.buyingDate,
                   let remoteDate = remoteItem.buyingDate,
                   localDate > remoteDate {
                    changes.append(localItem)
                }
            } else {
                // Item only exists locally
                changes.append(localItem)
            }
        }
        
        return changes
    }
}

actor ShoppingListSyncActor {
    private var isSyncing = false
    
    func sync(operation: @Sendable () async throws -> Void) async throws {
        guard !isSyncing else { return }
        isSyncing = true
        defer { isSyncing = false }
        
        try await operation()
    }
}
