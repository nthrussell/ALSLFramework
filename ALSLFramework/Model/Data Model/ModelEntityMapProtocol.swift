//
//  ModelEntityMapProtocol.swift
//  ALSLFramework
//
//  Created by Minhajul Arafin Russel on 5/8/25.
//

import Foundation
import CoreData

internal protocol ModelEntityMapProtocol {
    associatedtype EntityType: NSManagedObject

    func mapToEntity(_ context: NSManagedObjectContext) -> EntityType
    static func mapFromEntity(_ entity: EntityType) -> Self
    func updateEntity(_ entity: EntityType)
}
