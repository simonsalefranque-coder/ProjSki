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

    @State private var duree: DureeForfait = .journee
    @State private var type: TypeTarif = .adulte
    @State private var prix: String = ""
    @State private var message: String = ""

    var body: some View {
        List {
            Section("Informations") {
                Text("Altitude : \(objStation.getAltitude()) m")
                Text("Pistes : \(Int(objStation.getKmPistes())) km")
                Text("Distance : " + String(format: "%.1f", leVueModele.donneDistance(objStation)) + " km")
            }

            // Une section par durée de forfait
            ForEach(DureeForfait.allCases) { laDuree in
                let lesTarifs = leVueModele.donneTarifs(objStation).filter { $0.getDuree() == laDuree }
                if !lesTarifs.isEmpty {
                    Section("Forfait " + laDuree.rawValue.lowercased()) {
                        ForEach(lesTarifs) { objTarif in
                            HStack {
                                Text(objTarif.getType().rawValue)
                                Spacer()
                                Text(String(format: "%.2f €", objTarif.getPrix()))
                            }
                        }
                    }
                }
            }
            if leVueModele.donneTarifs(objStation).isEmpty {
                Section("Tarifs") {
                    Text("Aucun tarif")
                }
            }

            // Sorties faites dans cette station (relation sesSorties)
            if !leVueModele.donneSorties(objStation).isEmpty {
                Section("Mes sorties ici") {
                    ForEach(leVueModele.donneSorties(objStation)) { objSortie in
                        LigneSortieView(objSortie: objSortie)
                    }
                }
            }

            Section("Ajouter ou modifier un tarif") {
                Picker("Durée", selection: $duree) {
                    ForEach(DureeForfait.allCases) { laDuree in
                        Text(laDuree.rawValue).tag(laDuree)
                    }
                }
                Picker("Public", selection: $type) {
                    ForEach(TypeTarif.allCases) { leType in
                        Text(leType.rawValue).tag(leType)
                    }
                }
                TextField("Prix (€)", text: $prix)
                    .keyboardType(.decimalPad)
                Button("Enregistrer") {
                    // On accepte la virgule comme séparateur décimal
                    if let lePrix = Double(prix.replacingOccurrences(of: ",", with: ".")) {
                        leVueModele.ajouterTarif(unTarif: Tarif(type: type, duree: duree, prix: lePrix), aLaStation: objStation)
                        message = "Tarif \(duree.rawValue) / \(type.rawValue) enregistré"
                        prix = ""
                    } else {
                        message = "Saisir un prix valide"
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
