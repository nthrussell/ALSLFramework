//
//  MockAPIService.swift
//  ALSLFramework
//
//  Created by Minhajul Arafin Russel on 6/8/25.
//

import Testing
@testable import ALSLFramework

class MockAPIService: ShoppingListAPIService {
    var remoteItems: [ShoppingItemModel] = []
    
    func fetchShoppingItems() async throws -> [ShoppingItemModel] {
        remoteItems
    }
    
    func uploadShoppingItems(_ items: [ShoppingItemModel]) async throws -> Bool {
        for item in items {
            if let index = remoteItems.firstIndex(where: { $0.name == item.name }) {
                remoteItems[index] = item
            } else {
                remoteItems.append(item)
            }
        }
        
        return true
    }
    
    func deleteShoppingItem(_ item: ShoppingItemModel) async throws -> Bool {
        remoteItems.removeAll { $0.name == item.name }
        return true
    }
}
