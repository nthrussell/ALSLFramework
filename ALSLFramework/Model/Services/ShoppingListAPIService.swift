//
//  ShoppingListAPIService.swift
//  ALSLFramework
//
//  Created by Minhajul Arafin Russel on 6/8/25.
//

protocol ShoppingListAPIService {
    func fetchShoppingItems() async throws -> [ShoppingItemModel]
    func uploadShoppingItems(_ items: [ShoppingItemModel]) async throws
    func deleteShoppingItem(_ item: ShoppingItemModel) async throws
}

class DefaultShoppingListAPIService: ShoppingListAPIService {
    let client: HTTPClient
    
    init(client: HTTPClient = HTTPClient()) {
        self.client = client
    }
    
    func fetchShoppingItems() async throws -> [ShoppingItemModel] {
        let router = ShoppingListRouter.fetchShoppingItems
        let response: [ShoppingItemModel] = try await client.request(with: router)
        return response
    }
    
    func uploadShoppingItems(_ items: [ShoppingItemModel]) async throws {
        let router = ShoppingListRouter.uploadShoppingItems(items)
        let _ = try await client.request(with: router)
    }
    
    func deleteShoppingItem(_ item: ShoppingItemModel) async throws {
        let router = ShoppingListRouter.deleteShoppingItem(item)
        let _ = try await client.request(with: router)
    }
}
