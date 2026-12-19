//
//  ListeStationsView.swift
//  ProjSki
//
//  Created by Simon on 18/12/2026.
//

import SwiftUI

struct ListeStationsView: View {
    var objVueModele: StationViewModele

    var body: some View {
        NavigationStack {
            List(objVueModele.donneTous()) { (objStation: Station) in
                NavigationLink {
                    DetailStationView(leVueModele: objVueModele, objStation: objStation)
                } label: {
                    HStack {
                        VStack(alignment: .leading) {
                            Text(objStation.getNom())
                                .font(.headline)
                            Text("\(objStation.getAltitude()) m - \(Int(objStation.getKmPistes())) km de pistes")
                                .font(.caption)
                        }
                        Spacer()
                        Text(String(format: "%.1f", objVueModele.donneDistance(objStation)) + " km")
                    }
                }
            }
            .navigationTitle(Text("Stations"))
        }
    }
}

#Preview {
    ListeStationsView(objVueModele: StationViewModele())
}
