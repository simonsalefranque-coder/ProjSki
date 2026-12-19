//
//  VehiculesView.swift
//  ProjSki
//
//  Created by Simon on 19/12/2026.
//

import SwiftUI

struct VehiculesView: View {
    var leVueModele: StationViewModele

    @State private var nom: String = ""
    @State private var consommation: String = ""
    @State private var prixCarburant: String = ""
    @State private var message: String = ""

    var body: some View {
        NavigationStack {
            List {
                Section("Mes voitures") {
                    if leVueModele.donneVehicules().isEmpty {
                        Text("Aucune voiture")
                    }
                    ForEach(leVueModele.donneVehicules()) { objVehicule in
                        VStack(alignment: .leading) {
                            Text(objVehicule.getNom())
                                .font(.headline)
                            Text(String(format: "%.1f L/100 km · carburant %.2f €/L",
                                        objVehicule.getConsommation(), objVehicule.getPrixCarburant()))
                                .font(.caption)
                        }
                    }
                }

                Section("Ajouter une voiture") {
                    TextField("Nom (ex : Clio)", text: $nom)
                    TextField("Consommation (L/100 km)", text: $consommation)
                        .keyboardType(.decimalPad)
                    TextField("Prix du carburant (€/L)", text: $prixCarburant)
                        .keyboardType(.decimalPad)
                    Button("Ajouter") {
                        // On accepte la virgule comme séparateur décimal
                        if !nom.isEmpty,
                           let laConso = Double(consommation.replacingOccurrences(of: ",", with: ".")),
                           let lePrix = Double(prixCarburant.replacingOccurrences(of: ",", with: ".")) {
                            leVueModele.ajouterVehicule(unVehicule: Vehicule(nom: nom, consommation: laConso,
                                                                             prixCarburant: lePrix))
                            message = "Voiture \(nom) ajoutée"
                            nom = ""
                            consommation = ""
                            prixCarburant = ""
                        } else {
                            message = "Remplir tous les champs avec des nombres valides"
                        }
                    }
                    if !message.isEmpty {
                        Text(message)
                            .font(.caption)
                    }
                }
            }
            .navigationTitle("Voitures")
        }
    }
}

#Preview {
    VehiculesView(leVueModele: StationViewModele())
}
