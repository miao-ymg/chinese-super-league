//
//  MatchStat.swift
//  ChineseSuperLeague
//
//  Created by Sam Miao on 29.08.26.
//

import SwiftData
import Foundation

@Model
class MatchStat: PersistableModelWithCategoryAndFK {
    @Attribute(.unique) var id: UUID
    var match: Match

    var type: String
    var home: Int?
    var away: Int?

    required init(from dto: HomeAwayValuesDTO, foreignKey: Match, category: String) {
        self.id = UUID()
        self.match = foreignKey
        self.type = category
        self.home = dto.home
        self.away = dto.away
    }
}
