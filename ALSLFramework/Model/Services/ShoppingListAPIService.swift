//
//  ShoppingListAPIService.swift
//  ALSLFramework
//
//  Created by Minhajul Arafin Russel on 6/8/25.
//

protocol ShoppingListAPIService {
    func fetchShoppingItems() async throws -> [ShoppingItemModel]
    func uploadShoppingItems(_ items: [ShoppingItemModel]) async throws -> Bool
    func deleteShoppingItem(_ item: ShoppingItemModel) async throws -> Bool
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
    
    func uploadShoppingItems(_ items: [ShoppingItemModel]) async throws -> Bool {
        let router = ShoppingListRouter.uploadShoppingItems(items)
        let response: Bool = try await client.request(with: router)
        return response
    }
    
    func deleteShoppingItem(_ item: ShoppingItemModel) async throws -> Bool {
        let router = ShoppingListRouter.deleteShoppingItem(item)
        let response: Bool = try await client.request(with: router)
        return response
    }
}
