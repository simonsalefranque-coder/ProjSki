//
//  ContentView.swift
//  ProjSki
//
//  Created by Simon on 01/12/2026.
//

import SwiftUI

struct ContentView: View {
    // Un seul ViewModele partagé par toutes les vues
    @State private var vueModele = StationViewModele()

    var body: some View {
        TabView {
            ListeStationsView(objVueModele: vueModele)
                .tabItem {
                    Label("Stations", systemImage: "list.bullet")
                }
            ComparateurView(leVueModele: vueModele)
                .tabItem {
                    Label("Comparateur", systemImage: "eurosign.circle")
                }
            SortiesView(leVueModele: vueModele)
                .tabItem {
                    Label("Sorties", systemImage: "figure.skiing.downhill")
                }
            VehiculesView(leVueModele: vueModele)
                .tabItem {
                    Label("Voitures", systemImage: "car.fill")
                }
            MaCarteView(leVueModele: vueModele)
                .tabItem {
                    Label("Carte", systemImage: "map")
                }
        }
    }
}

#Preview {
    ContentView()
}
