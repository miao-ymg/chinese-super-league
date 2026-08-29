//
//  MatchStatsDTO.swift
//  ChineseSuperLeague
//
//  Created by Sam Miao on 29.08.26.
//

struct MatchStatsDTO: Decodable {
    let possession: HomeAwayValuesDTO
    let passes: HomeAwayValuesDTO
    let passesCompleted: HomeAwayValuesDTO
    let shots: HomeAwayValuesDTO
    let shotsOnTarget: HomeAwayValuesDTO
    let duelsWon: HomeAwayValuesDTO
    let offsides: HomeAwayValuesDTO
    let corners: HomeAwayValuesDTO
    let fouls: HomeAwayValuesDTO
    let yellowCards: HomeAwayValuesDTO
}
