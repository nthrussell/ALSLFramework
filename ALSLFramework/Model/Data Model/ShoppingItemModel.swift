//
//  ShoppingItem.swift
//  ALSLFramework
//
//  Created by Minhajul Arafin Russel on 5/8/25.
//
import Foundation
import CoreData

internal struct ShoppingItemModel {
    var name: String
    var quantity: Int
    var note: String?
    var isBought: Bool
    var buyingDate: Date?
}

extension ShoppingItemModel: ModelEntityMapProtocol {
    typealias EntityType = ShoppingList

    func mapToEntity(_ context: NSManagedObjectContext) -> EntityType {
        let list: ShoppingList = .init(context: context)
        list.name = name
        list.quantity = Int64(quantity)
        list.note = note
        list.isBought = isBought
        list.buyingDate = buyingDate
        return list
    }
    
    static func mapFromEntity(_ entity: EntityType) -> ShoppingItemModel {
        return .init(
            name: entity.name ?? "",
            quantity: Int(entity.quantity),
            note: entity.note,
            isBought: entity.isBought,
            buyingDate: entity.buyingDate
        )
    }
}
