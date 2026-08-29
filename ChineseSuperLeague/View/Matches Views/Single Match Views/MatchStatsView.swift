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
            Text("Stats & Info")
        }
        .task {
            await vm.syncStats()
        }
    }
}
