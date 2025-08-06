//
//  ShoppingListRouter.swift
//  ALSLFramework
//
//  Created by Minhajul Arafin Russel on 6/8/25.
//

enum ShoppingListRouter: Endpoint {
    case fetchShoppingItems
    case uploadShoppingItems(_ items: [ShoppingItemModel])
    case deleteShoppingItem(_ item: ShoppingItemModel)
    
    var path: String {
        switch self {
        case .fetchShoppingItems:
            return "/fetch-shopping-items"
        case .uploadShoppingItems:
            return "/upload-shopping-items"
        case .deleteShoppingItem:
            return "/delete-shopping-item"
        }
    }
    
    var method: HTTPMethod {
        switch self {
        case .fetchShoppingItems:
            return .get
        case .uploadShoppingItems:
            return .post
        case .deleteShoppingItem:
            return .delete
        }
    }
    
    var headers: [String : Any]? {
        return nil
    }
    
    var parameters: [String : Any]? {
        switch self {
        case .fetchShoppingItems:
            return nil
        case .uploadShoppingItems(let items):
            return ["items": "\(items[0].name)"]
        case .deleteShoppingItem(let item):
            return ["item": "\(item.name)"]
        }
    }
    
    var body: [String : Any]? {
        return nil
    }
}
