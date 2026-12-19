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

    var body: some View {
        Map {
            // Position de l'utilisateur
            UserAnnotation()
            // Un marqueur par station
            ForEach(leVueModele.donneTous()) { objStation in
                Marker(objStation.getNom(),
                       systemImage: "mountain.2.fill",
                       coordinate: objStation.getCoordonnee())
                .tint(.blue)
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
