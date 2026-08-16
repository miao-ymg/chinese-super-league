//
//  ImageViews.swift
//  ChineseSuperLeague
//
//  Created by Sam Miao on 16.08.26.
//

import SwiftUI

struct TeamLogoView: View {
    let teamId: Int
    let logoSize: CGFloat

    var body: some View {
        Group {
            if let logo = MemoryCache.getMiniTeamLogo(id: teamId) {
                Image(uiImage: logo)
                    .resizable()
                    .interpolation(.high)
            } else {
                // Default team logo
                Image("logo-default")
                    .renderingMode(.template)
                    .resizable()
                    .interpolation(.high)
                    .foregroundColor(.light10)
            }
        }
        .frame(width: logoSize, height: logoSize)
    }
}
