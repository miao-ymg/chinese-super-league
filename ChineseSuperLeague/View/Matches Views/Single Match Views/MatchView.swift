//
//  MatchView.swift
//  ChineseSuperLeague
//
//  Created by Sam Miao on 15.08.26.
//

import SwiftUI

private let xPadding: CGFloat = 20
private let chevronSize: CGFloat = 16
private let liveCircleSize: CGFloat = 8


struct MatchToolbar: View {
    @Environment(\.dismiss) private var dismiss
    @ObservedObject var vm: MatchViewModel

    var body: some View {
        let status = MatchStatus(vm.match.status)

        HStack {
            // Custom navigation bar back button
            Button {
                dismiss()
            } label: {
                Image(systemName: "chevron.left")
                    .frame(width: chevronSize)
                    .font(.ntfGrandFont(chevronSize, weight: .semibold))
            }

            Spacer()

            // Match status or match date
            HStack(spacing: 8) {
                Circle()
                    .fill(status.isInPlay ? Color.liveMatch : Color.clear)
                    .frame(width: liveCircleSize, height: liveCircleSize)

                let primaryToolbarText = Text(vm.primaryToolbarText)
                    .foregroundColor(status.isDisrupted ? Color.warning : Color.white)
                    .fontWeight(.semibold)
                Text("\(primaryToolbarText)\(vm.secondaryToolbarText)")

                Color.clear
                    .frame(width: liveCircleSize)
            }

            Spacer()

            Color.clear
                .frame(width: chevronSize)
        }
        .frame(height: chevronSize)
        .padding(.horizontal, xPadding)
        .padding(.vertical, 16)
    }
}


struct MatchView: View {
    @StateObject private var vm: MatchViewModel

    private let tabs = ["Events", "Lineups", "Stats & Info"]
    @State private var activeTab: String = "Events"
    @State private var overscroll: CGFloat = 0

    init(match: Match, home: Team?, away: Team?) {
        _vm = StateObject(wrappedValue: MatchViewModel(match: match, home: home, away: away))
    }

    var body: some View {
        VStack(spacing: 0) {
            // 1) Match toolbar
            MatchToolbar(vm: vm)

            GeometryReader { geo in
                ZStack(alignment: .top) {
                    // 2) Match summary
                    MatchSummaryView(vm: vm)

                    ScrollView(showsIndicators: false) {
                        LazyVStack(spacing: 0, pinnedViews: [.sectionHeaders]) { // Pin tab bar to the top
                            Color.clear // Placeholder as tall as highlights section
                                .frame(height: vm.highlightsHeight)

                            Section {
                                // 4) Active tab content
                                Group {
                                    switch tabs.firstIndex(of: activeTab) {
                                    case 0:     Text("Events")
                                    case 1:     Text("Lineups")
                                    case 2:     MatchStatsView(vm: vm)
                                    default:    Color.clear
                                    }
                                }
                                .frame(
                                    maxWidth: .infinity,
                                    minHeight: geo.size.height - vm.scoreboardHeight - 56, // Approx visible tab content height
                                    alignment: .top
                                )
                                .background(.dark1)
                            } header: {
                                // 3) Tab bar
                                TabBarView(activeTab: $activeTab, tabs: tabs)
                                    .offset(y: overscroll)
                            }
                        }
                    }
                    .padding(.top, vm.scoreboardHeight) // Ensure visibility of scoreboard
                    .onScrollGeometryChange(for: CGFloat.self) { // Pin tab bar to the bottom
                        min(0, $0.contentOffset.y)
                    } action: {
                        overscroll = $1
                    }
                }
                .background(.dark1)
            }
        }
        .background(.dark2)
        .navigationBarBackButtonHidden(true)
        .task {
            await vm.syncDetails()
            vm.loadEvents()
        }
    }
}
