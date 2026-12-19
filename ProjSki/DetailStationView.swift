//
//  DetailStationView.swift
//  ProjSki
//
//  Created by Simon on 19/12/2026.
//

import SwiftUI

struct DetailStationView: View {
    var leVueModele: StationViewModele
    var objStation: Station

    @State private var type: String = ""
    @State private var prix: String = ""
    @State private var message: String = ""

    var body: some View {
        List {
            Section("Informations") {
                Text("Altitude : \(objStation.getAltitude()) m")
                Text("Pistes : \(Int(objStation.getKmPistes())) km")
                Text("Distance : " + String(format: "%.1f", leVueModele.donneDistance(objStation)) + " km")
            }

            Section("Tarifs") {
                if leVueModele.donneTarifs(objStation).isEmpty {
                    Text("Aucun tarif")
                }
                ForEach(leVueModele.donneTarifs(objStation)) { objTarif in
                    HStack {
                        Text(objTarif.getType())
                        Spacer()
                        Text(String(format: "%.2f €", objTarif.getPrix()))
                    }
                }
            }

            Section("Ajouter un tarif") {
                TextField("Type (ex : Journée adulte)", text: $type)
                TextField("Prix", text: $prix)
                    .keyboardType(.decimalPad)
                Button("Ajouter") {
                    // On accepte la virgule comme séparateur décimal
                    if let lePrix = Double(prix.replacingOccurrences(of: ",", with: ".")), !type.isEmpty {
                        leVueModele.ajouterTarif(unTarif: Tarif(type: type, prix: lePrix), aLaStation: objStation)
                        message = "Tarif \(type) ajouté"
                        type = ""
                        prix = ""
                    } else {
                        message = "Saisir un type et un prix valide"
                    }
                }
                if !message.isEmpty {
                    Text(message)
                        .font(.caption)
                }
            }
        }
        .navigationTitle(objStation.getNom())
    }
}
