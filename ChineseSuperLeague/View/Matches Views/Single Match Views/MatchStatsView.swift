//
//  MatchStatsView.swift
//  ChineseSuperLeague
//
//  Created by Sam Miao on 29.08.26.
//

import SwiftUI

struct MatchStatsView: View {
    @ObservedObject var vm: MatchViewModel

    var body: some View {
        VStack {
            ForEach(vm.stats.sorted { $0.key < $1.key }, id: \.key) { stat in
                Text("\(stat.key): \(stat.value.home)-\(stat.value.away)")
            }
        }
        .task {
            await vm.syncStats()
            vm.loadStats()
        }
    }
}
