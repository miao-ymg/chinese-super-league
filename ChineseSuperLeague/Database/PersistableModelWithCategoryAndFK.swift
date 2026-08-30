//
//  PersistableModelWithCategoryAndFK.swift
//  ChineseSuperLeague
//
//  Created by Sam Miao on 30.08.26.
//

import SwiftData

/// `PersistableModel` with foreign key, category provided externally
protocol PersistableModelWithCategoryAndFK: PersistentModel {
    associatedtype DTO: Decodable
    associatedtype FK: PersistentModel
    init(from dto: DTO, foreignKey: FK, category: String)
}
