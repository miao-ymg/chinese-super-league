//
//  MatchSummaryView.swift
//  ChineseSuperLeague
//
//  Created by Sam Miao on 16.08.26.
//

import SwiftUI

private let xPadding: CGFloat = 20
private let yPadding: CGFloat = 32
private let logoSize: CGFloat = 64
private let boxSize: CGFloat = logoSize - 4
private let boxRatio: CGFloat = 7/8
private let boxCornerRadius: CGFloat = 2
private let letterSpacing: CGFloat = 0.01
private let lumaThreshold = 0.8
private let opacityDarkText = 0.8


struct TeamLabel: View {
    let teamId: Int
    let name: String
    let useDarkText: Bool

    var body: some View {
        let fontSize: CGFloat = 18

        VStack(spacing: 10) {
            TeamLogoView(teamId: teamId, logoSize: logoSize)

            Text(name)
                .frame(width: 144)
                .foregroundColor(useDarkText ? .black : .white)
                .opacity(useDarkText ? opacityDarkText : 1)
                .font(.ntfGrandFont(fontSize, weight: .medium))
                .textCase(.uppercase)
                .tracking(fontSize * letterSpacing)
                .multilineTextAlignment(.center)
                .lineHeight(.exact(points: fontSize + 6))
        }
    }
}

/// Goal box used in the single match view
private struct GoalBox: View {
    var goals: Int

    var body: some View {
        Text("\(goals)")
            .frame(width: boxSize * boxRatio, height: boxSize)
            .font(.montserratFont(28, weight: .semibold))
            .foregroundColor(.dark2)
            .background {
                LinearGradient(colors: [.light1, .light2], startPoint: .topLeading, endPoint: .bottomTrailing)
            }
    }
}


struct HighlightsRow: View {
    let playerEvents: PlayerEvents
    let alignment: Alignment

    var body: some View {
        let player = playerEvents.player
        let playerText = compactPlayerName(player.firstName, player.lastName)
        let eventsText = MatchViewModel.eventsToString(playerEvents.events)

        ViewThatFits(in: .horizontal) {
            HStack(spacing: 12) {
                Text(playerText).fixedSize()
                Text(eventsText).fixedSize()
            }
            .frame(maxWidth: .infinity, alignment: alignment)

            VStack(spacing: -6) {
                Text(playerText)
                    .frame(maxWidth: .infinity, alignment: alignment)
                Text(eventsText)
                    .frame(maxWidth: .infinity, alignment: alignment)
            }
        }
    }
}

struct HighlightsColumn: View {
    let events: [PlayerEvents]
    let useDarkText: Bool
    let alignment: Alignment

    var body: some View {
        VStack(spacing: 2) {
            ForEach(events) { playerEvents in
                HighlightsRow(playerEvents: playerEvents, alignment: alignment)
            }
        }
        .frame(maxWidth: .infinity) // (Prevent empty column from shifting other columns)
        .foregroundColor(useDarkText ? .black : .white)
        .opacity(useDarkText ? opacityDarkText : 1)
    }
}

struct HighlightsGroup: View {
    let type: String
    let events: (home: [PlayerEvents], away: [PlayerEvents])
    let useDarkText: (home: Bool, away: Bool)

    var body: some View {
        let fontSize: CGFloat = 16
        let iconSize: CGFloat = 20

        HStack(alignment: .top, spacing: 2 * yPadding + iconSize) {
            // Home team events
            HighlightsColumn(
                events: events.home,
                useDarkText: useDarkText.home,
                alignment: .trailing
            )

            // Away team events
            HighlightsColumn(
                events: events.away,
                useDarkText: useDarkText.away,
                alignment: .leading
            )
        }
        .padding(.horizontal, xPadding)
        .font(.ntfGrandFont(fontSize, weight: .regular))
        .textCase(.uppercase)
        .tracking(letterSpacing * fontSize)
        .baselineOffset(0.1 * fontSize)
        .overlay {
            // Event-type-specific icon
            Image("icon-\(type)-outlined")
                .resizable()
                .frame(width: iconSize, height: iconSize)
        }
    }
}


struct MatchSummaryView: View {
    @ObservedObject var vm: MatchViewModel

    var body: some View {
        let goals = vm.getGoals()
        let redCards = vm.getRedCards()
        let useDarkText = (
            home: useDarkColor(background: vm.home?.color, threshold: lumaThreshold),
            away: useDarkColor(background: vm.away?.color, threshold: lumaThreshold)
        )

        VStack(spacing: yPadding) {
            ZStack(alignment: .top) {
                // Home team
                TeamLabel(
                    teamId: vm.match.homeTeamId,
                    name: vm.home?.nameFull ?? vm.match.homeTeamName,
                    useDarkText: useDarkText.home
                )
                .frame(maxWidth: .infinity, alignment: .leading)

                // Away team
                TeamLabel(
                    teamId: vm.match.awayTeamId,
                    name: vm.away?.nameFull ?? vm.match.awayTeamName,
                    useDarkText: useDarkText.away
                )
                .frame(maxWidth: .infinity, alignment: .trailing)

                // Scoreboard or Kick-off time
                Group {
                    if vm.status.isPreMatch {
                        Text(vm.status == .postponed ? "TBD" : vm.match.date.time)
                            .frame(width: 2 * boxSize * boxRatio, height: boxSize)
                            .foregroundColor(.white)
                            .background(.dark1)
                            .font(.montserratFont(22, weight: .semibold))
                    } else {
                        HStack(spacing: 0) {
                            GoalBox(goals: vm.match.scoreHome!)
                            GoalBox(goals: vm.match.scoreAway!)
                        }
                    }
                }
                .clipShape(RoundedRectangle(cornerRadius: boxCornerRadius))
                .padding(.top, (logoSize - boxSize) / 2)
            }
            .padding(.horizontal, 16)

            // Match highlights
            if vm.hasHighlights(goals, redCards) {
                VStack(spacing: 24) {
                    // Goals overview
                    if !goals.isEmpty {
                        HighlightsGroup(
                            type: "goal",
                            events: vm.splitByTeam(events: goals),
                            useDarkText: useDarkText
                        )
                    }
                    // Red cards overview
                    if !redCards.isEmpty {
                        HighlightsGroup(
                            type: "red-card",
                            events: vm.splitByTeam(events: redCards),
                            useDarkText: useDarkText
                        )
                    }
                }
                .onGeometryChange(for: CGFloat.self) { $0.size.height + yPadding } action: { vm.highlightsHeight = $0 }
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, yPadding)
        .background {
            HStack(spacing: 0) {
                applyTeamColor(vm.home?.color, fallback: .dark6)
                applyTeamColor(vm.away?.color, fallback: .dark6)
            }
        }
        .onGeometryChange(for: CGFloat.self) { $0.size.height } action: { vm.summaryHeight = $0 }
    }
}
