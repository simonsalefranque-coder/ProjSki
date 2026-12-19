//
//  MaCarteView.swift
//  ProjSki
//
//  Created by Simon on 19/12/2026.
//

import SwiftUI
import MapKit

struct MaCarteView: View {
    var leVueModele: StationViewModele

    // La station classée première dans le comparateur s'affiche en vert
    private var nomMeilleureStation: String? {
        return leVueModele.donneClassement().first?.getNom()
    }

    var body: some View {
        Map {
            // Position de l'utilisateur
            UserAnnotation()
            // Un marqueur par station
            ForEach(leVueModele.donneTous()) { objStation in
                Marker(objStation.getNom(),
                       systemImage: "mountain.2.fill",
                       coordinate: objStation.getCoordonnee())
                .tint(objStation.getNom() == nomMeilleureStation ? .green : .blue)
            }
        }
        .mapControls {
            MapUserLocationButton()
            MapCompass()
        }
    }
}

#Preview {
    MaCarteView(leVueModele: StationViewModele())
}
