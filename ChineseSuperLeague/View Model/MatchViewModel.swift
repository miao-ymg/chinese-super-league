//
//  MatchViewModel.swift
//  ChineseSuperLeague
//
//  Created by Sam Miao on 15.08.26.
//

import Foundation
import os


struct PlayerEvents: Identifiable {
    let team: String
    let player: (
        id: Int,
        firstName: String,
        lastName: String?
    )
    var events: [(
        timeElapsed: (Int, Int?),
        type: String
    )]

    var id: Int { player.id }
}


@MainActor
class MatchViewModel: ObservableObject {
    var match: Match
    var home: Team?
    var away: Team?

    var matchId: Int { self.match.id }
    var status: MatchStatus { MatchStatus(match.status) }

    @Published var events: [MatchEvent] = []
    @Published var stats: [String: (home: Int, away: Int)] = [:]

    var summaryHeight: CGFloat = 0
    var highlightsHeight: CGFloat = 0

    init(match: Match, home: Team?, away: Team?) {
        self.match = match
        self.home = home
        self.away = away
    }


    // --- Data synching functions ---

    /// Sync details & events for the selected match
    func syncDetails() async {
        do {
            // TODO: Conditions when to sync
            guard try DatabaseService.hasNoEntries(
                for: MatchEvent.self,
                where: #Predicate { $0.match.id == matchId }
            ) else {
                Logger().info("INFO: Match details have already been synched")
                return
            }

            // API request
            let matchDetails: MatchDetailsDTO = try await NetworkClient.fetch(path: "/matches/\(match.id)")

            // Store match details
            try DatabaseService.store(as: MatchDetails.self, dtos: [matchDetails])

            // Store match events
            try DatabaseService.store(as: GoalEvent.self, dtos: matchDetails.events.filter { $0.eventType == "goal" }, foreignKey: match)
            try DatabaseService.store(as: CardEvent.self, dtos: matchDetails.events.filter { $0.eventType == "card" }, foreignKey: match)
            try DatabaseService.store(as: SubstitutionEvent.self, dtos: matchDetails.events.filter { $0.eventType == "sub" }, foreignKey: match)
            try DatabaseService.store(as: VideoAssistEvent.self, dtos: matchDetails.events.filter { $0.eventType == "var" }, foreignKey: match)
            try DatabaseService.store(as: MissEvent.self, dtos: matchDetails.events.filter { $0.eventType == "miss" }, foreignKey: match)
        } catch {
            Logger().error("Failed synching details & events for the selected match: \(error)")
        }
    }

    /// Sync stats for the selected match
    func syncStats() async {
        do {
            // TODO: Conditions when to sync
            guard try DatabaseService.hasNoEntries(
                for: MatchStat.self,
                where: #Predicate { $0.match.id == matchId }
            ) else {
                Logger().info("INFO: Match stats have already been synched")
                return
            }

            // API request
            let matchStats: MatchStatsDTO = try await NetworkClient.fetch(path: "/matches/\(match.id)/stats")

            // Store match stats
            for stat in Mirror(reflecting: matchStats).children {
                guard let type = stat.label?.camelToUpperSnakeCase, // Convert stat variable name to string ID
                      let dto = stat.value as? HomeAwayValuesDTO,
                      dto.home != nil, dto.away != nil else { continue } // Avoid writing empty models into DB

                try DatabaseService.store(as: MatchStat.self, dtos: [dto], foreignKey: match, category: type)
            }
        } catch {
            Logger().error("Failed synching stats for the selected match: \(error)")
        }
    }


    // --- Data loading functions ---

    /// Load events for the selected match
    func loadEvents() {
        do {
            events = try DatabaseService.queryAll(
                for: MatchEvent.self,
                where: #Predicate { $0.match.id == matchId }
            )
            .sorted { $0.seqNumber < $1.seqNumber }
        } catch {
            Logger().error("Failed loading events for the selected match: \(error)")
        }
    }

    /// Load stats for the selected match
    func loadStats() {
        do {
            let models = try DatabaseService.queryAll(
                for: MatchStat.self,
                where: #Predicate { $0.match.id == matchId }
            )

            stats = Dictionary(uniqueKeysWithValues: models.compactMap {
                ($0.type, ($0.home, $0.away)) as? (String, (Int, Int))
            })
        } catch {
            Logger().error("Failed loading stats for the selected match: \(error)")
        }
    }


    // --- Match toolbar functions ---

    var primaryToolbarText: String {
        if status == .notStarted {
            return match.date.day
        } else if status == .live, let regular = match.timeRegular {
            return minuteOfPlay(regular: regular, added: match.timeAdded)
        } else {
            return status.fullString
        }
    }

    var secondaryToolbarText: String {
        if status == .notStarted &&
            !Calendar.current.isDateInToday(match.date) &&
            !Calendar.current.isDateInTomorrow(match.date) {
            return " • " + match.date.date
        } else {
            return ""
        }
    }


    // --- Match highlight functions ---

    /// All goals in this match
    func getGoals() -> [PlayerEvents] {
        return events
            .filter { $0.type == "goal" }
            .compactMap { $0 as? GoalEvent }
            // Group goals for players with multiple goals
            .reduce(into: [PlayerEvents]()) { goalscorers, goal in
                let player = (goal.goalscorerId, goal.goalscorerFirstName, goal.goalscorerLastName)
                let event = (
                    timeElapsed: (goal.timeRegular, goal.timeAdded),
                    type: goal.goalType
                )

                if let index = goalscorers.firstIndex(where: { $0.player == player }) {
                    goalscorers[index].events.append(event)
                } else {
                    goalscorers.append(
                        PlayerEvents(team: goal.team, player: player, events: [event])
                    )
                }
            }
    }

    /// All red cards in this match
    func getRedCards() -> [PlayerEvents] {
        return events
            .filter { $0.type == "card" }
            .compactMap { $0 as? CardEvent }
            .filter { $0.cardType == "red" || $0.cardType == "yellow_red" }
            .map { redCard in
                PlayerEvents(
                    team: redCard.team,
                    player: (redCard.playerId, redCard.playerFirstName, redCard.playerLastName),
                    events: [(
                        timeElapsed: (redCard.timeRegular, redCard.timeAdded),
                        type: "redCard"
                    )]
                )
            }
    }

    /// Split an events list into home & away teams
    func splitByTeam(events: [PlayerEvents]) -> (home: [PlayerEvents], away: [PlayerEvents]) {
        return (events.filter { $0.team == "home" }, events.filter { $0.team == "away" })
    }

    /// Decide whether to display match highlights section
    func hasHighlights(_ goals: [PlayerEvents], _ redCards: [PlayerEvents]) -> Bool {
        return !goals.isEmpty || !redCards.isEmpty
    }

    /// Convert an events list to a string representation
    static func eventsToString(_ events: [(
        timeElapsed: (Int, Int?),
        type: String
    )]) -> String {
        return events
            .map { "\(minuteOfPlay(regular: $0.timeElapsed.0, added: $0.timeElapsed.1))\(eventTypeSuffix($0.type))" }
            .joined(separator: ", ")
    }

    /// Select suffix based on the event type for the string representation
    private static func eventTypeSuffix(_ type: String) -> String {
        switch type {
        case "penalty":
            return " (P)"
        case "own_goal":
            return " (OG)"
        default:
            return ""
        }
    }


    // --- Match summary overlay ---

    var scoreboardHeight: CGFloat {
        return summaryHeight - highlightsHeight
    }
}
