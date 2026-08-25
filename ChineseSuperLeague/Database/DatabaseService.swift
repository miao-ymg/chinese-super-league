//
//  DatabaseService.swift
//  ChineseSuperLeague
//
//  Created by Sam Miao on 04.07.26.
//

import Foundation
import SwiftData
import os

@MainActor
enum DatabaseService {
    private static let context = modelContainer.mainContext

    /// Generic SwiftData storage method for any model type
    static func store<M: PersistableModel>(as type: M.Type, dtos: [M.DTO]) throws {
        let modelType = String(describing: M.self)
        Logger().info("Storing '\(modelType)' entities in DB ..")

        for dto in dtos {
            let entity = M(from: dto)
            context.insert(entity)
        }
        try context.save()
        Logger().info("Successfully stored '\(modelType)' entities!")
    }

    /// SwiftData storage method for model types with foreign keys
    static func store<M: PersistableModelWithFK>(as type: M.Type, dtos: [M.DTO], foreignKey: M.FK) throws {
        let modelType = String(describing: M.self)
        Logger().info("Storing '\(modelType)' entities in DB ..")

        for dto in dtos {
            let entity = M(from: dto, foreignKey: foreignKey)
            context.insert(entity)
        }
        try context.save()
        Logger().info("Successfully stored '\(modelType)' entities!")
    }

    // (Temporary)
    static func deleteEvents() throws {
         try context.delete(model: GoalEvent.self)
         try context.delete(model: CardEvent.self)
         try context.delete(model: SubstitutionEvent.self)
         try context.delete(model: VideoAssistEvent.self)
         try context.delete(model: MissEvent.self)
    }

    /// Checks whether the store contains any entities of the given model type
    static func hasNoEntries<M: PersistentModel>(
        for type: M.Type,
        where predicate: Predicate<M>? = nil
    ) throws -> Bool {
        var descriptor = FetchDescriptor<M>(predicate: predicate)
        descriptor.fetchLimit = 1
        return try context.fetch(descriptor).isEmpty
    }

    /// Query all entities of the given model type from the database, optionally filtered by a predicate
    static func queryAll<M: PersistentModel>(
        for type: M.Type,
        where predicate: Predicate<M>? = nil
    ) throws -> [M] {
        let descriptor = FetchDescriptor<M>(predicate: predicate)
        return try context.fetch(descriptor)
    }
}
