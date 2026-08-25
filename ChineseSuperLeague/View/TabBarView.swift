//
//  TabBarView.swift
//  ChineseSuperLeague
//
//  Created by Sam Miao on 25.08.26.
//

import SwiftUI

private let xPadding: CGFloat = 20


private struct TabItem: View {
    @Binding var activeTab: String
    let thisTab: String
    let namespace: Namespace.ID

    var body: some View {
        let isSelected = (thisTab == activeTab)

        Text(thisTab.capitalized)
            .foregroundColor(isSelected ? .white : .dark10)
            .fontWeight(.medium)
            .onTapGesture { activeTab = thisTab }
            // Sliding underline indicator
            .overlay(alignment: .bottom) {
                if isSelected {
                    Rectangle()
                        .frame(height: 3)
                        .foregroundColor(.accentColor)
                        .offset(y: 6)
                        .matchedGeometryEffect(id: "underline", in: namespace) // Sliding effect
                }
            }
            .animation(.default.speed(2), value: isSelected)
    }
}


struct TabBarView: View {
    @Namespace private var ns   // Shared scope to treat all tab underlines as one element

    @Binding var activeTab: String
    let tabs: [String]

    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 32) {
                ForEach(tabs, id: \.self) { tab in
                    TabItem(activeTab: $activeTab, thisTab: tab, namespace: ns)
                }
            }
            .padding(.horizontal, xPadding)
            .padding(.vertical, 16)
        }
        .background(.dark2)
    }
}
