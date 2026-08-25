//
//  Helpers.swift
//  ChineseSuperLeague
//
//  Created by Sam Miao on 15.08.26.
//

import SwiftUI


/// Return a team color or a fallback color
func applyTeamColor(_ teamColor: String?, fallback: Color) -> Color {
    return teamColor.map { Color(hex: $0) } ?? fallback
}

/// Based on background luminance, decide whether a dark foreground is neccesary
func useDarkColor(background: String?, threshold: Double) -> Bool {
    guard let background else { return false }

    let bgLuma = Color(hex: background).luminance
    return bgLuma > threshold
}

/// Return a minute of play as a String
func minuteOfPlay(regular: Int, added: Int?) -> String {
    let added = added.map { "+\($0)" } ?? ""
    return "\(regular)\(added)'"
}

/// Compact representation of a player name
func compactPlayerName(_ first: String, _ last: String?) -> String {
    // TODO: Crude heuristic to guess player origin, subject to change
    if let last, last.count < 6 {
        return "\(last) \(first)"
    } else {
        return last ?? first
    }
}
