//
//  MatchSummaryView.swift
//  ChineseSuperLeague
//
//  Created by Sam Miao on 16.08.26.
//

import SwiftUI

private let yPadding: CGFloat = 32
private let logoSize: CGFloat = 64
private let boxSize: CGFloat = logoSize - 4
private let boxRatio: CGFloat = 7/8
private let boxCornerRadius: CGFloat = 2


struct TeamLabel: View {
    let name: String
    let logo: UIImage?
    let useDarkText: Bool

    var body: some View {
        let fontSize: CGFloat = 18

        VStack(spacing: 12) {
            if let logo {
                Image(uiImage: logo)
                    .resizable()
                    .interpolation(.high)
                    .frame(width: logoSize, height: logoSize)
            }

            Text(name)
                .frame(width: 144)
                .foregroundColor(useDarkText ? .black : .white)
                .opacity(useDarkText ? 0.8 : 1)
                .font(.ntfGrandFont(fontSize, weight: .medium))
                .textCase(.uppercase)
                .tracking(fontSize * 0.01)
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
                LinearGradient(colors: [.light0, .light1], startPoint: .topLeading, endPoint: .bottomTrailing)
            }
    }
}


struct MatchSummaryView: View {
    @ObservedObject var vm: MatchViewModel

    var body: some View {
        let lumaThreshold = 0.8

        VStack(spacing: yPadding) {
            ZStack(alignment: .top) {
                // Home team
                TeamLabel(
                    name: vm.home?.nameFull ?? vm.match.homeTeamName,
                    logo: MemoryCache.getMiniTeamLogo(id: vm.match.homeTeamId),
                    useDarkText: useDarkColor(background: vm.home?.color, threshold: lumaThreshold)
                )
                .frame(maxWidth: .infinity, alignment: .leading)

                // Away team
                TeamLabel(
                    name: vm.away?.nameFull ?? vm.match.awayTeamName,
                    logo: MemoryCache.getMiniTeamLogo(id: vm.match.awayTeamId),
                    useDarkText: useDarkColor(background: vm.away?.color, threshold: lumaThreshold)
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
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, yPadding)
        .background {
            HStack(spacing: 0) {
                applyTeamColor(vm.home?.color, fallback: .dark4)
                applyTeamColor(vm.away?.color, fallback: .dark4)
            }
        }
    }
}
