//
//  ShoppingItem.swift
//  ALSLFramework
//
//  Created by Minhajul Arafin Russel on 5/8/25.
//
import Foundation
import CoreData

internal struct ShoppingItemModel: Codable {
    var name: String
    var quantity: Int
    var note: String?
    var isBought: Bool
    var buyingDate: Date?
    
    var formattedDate: String {
        let inputFormatter = DateFormatter()
        inputFormatter.dateFormat = "yyyy-MM-dd'T'HH:mm:ss"
        inputFormatter.timeZone = TimeZone(abbreviation: "UTC")
        
        guard let date = buyingDate else { return "" }
        
        let outputFormatter = DateFormatter()
        outputFormatter.dateFormat = "HH:mm - dd MMMM yyyy"
        
        return outputFormatter.string(from: date)
    }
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
    
    func updateEntity(_ entity: EntityType) {
        entity.name = name
        entity.quantity = Int64(quantity)
        entity.note = note
        entity.isBought = isBought
        entity.buyingDate = buyingDate
    }
}
