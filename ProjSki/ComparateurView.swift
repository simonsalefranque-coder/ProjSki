//
//  ComparateurView.swift
//  ProjSki
//
//  Created by Simon on 19/12/2026.
//

import SwiftUI

struct ComparateurView: View {
    @Bindable var leVueModele: StationViewModele   // @Bindable : permet de lier les Picker au VueModele

    var body: some View {
        NavigationStack {
            List {
                Section("Paramètres") {
                    Picker("Véhicule", selection: $leVueModele.nomVehiculeChoisi) {
                        ForEach(leVueModele.donneVehicules()) { objVehicule in
                            Text(objVehicule.getNom()).tag(objVehicule.getNom())
                        }
                    }
                    Picker("Durée", selection: $leVueModele.dureeChoisie) {
                        ForEach(DureeForfait.allCases) { laDuree in
                            Text(laDuree.rawValue).tag(laDuree)
                        }
                    }
                    Stepper("Adultes : \(leVueModele.nbAdultes)", value: $leVueModele.nbAdultes, in: 0...8)
                    Stepper("Étudiants : \(leVueModele.nbEtudiants)", value: $leVueModele.nbEtudiants, in: 0...8)
                    Stepper("Enfants : \(leVueModele.nbEnfants)", value: $leVueModele.nbEnfants, in: 0...8)
                    Picker("Critère", selection: $leVueModele.critere) {
                        ForEach(Critere.allCases) { leCritere in
                            Text(leCritere.rawValue).tag(leCritere)
                        }
                    }
                }

                Section {
                    if leVueModele.donneNbPersonnes() == 0 {
                        Text("Ajoute au moins une personne")
                    } else if leVueModele.donneClassement().isEmpty {
                        Text("Aucune station n'a de forfait journée")
                    }
                    ForEach(Array(leVueModele.donneClassement().enumerated()), id: \.element.id) { rang, objStation in
                        HStack {
                            Text("\(rang + 1)")
                                .font(.title2)
                                .bold()
                                .frame(width: 30)
                            VStack(alignment: .leading) {
                                Text(objStation.getNom())
                                    .font(.headline)
                                Text(detail(objStation))
                                    .font(.caption)
                            }
                            Spacer()
                            Text(valeurPrincipale(objStation))
                                .bold()
                        }
                        .listRowBackground(rang == 0 ? Color.green.opacity(0.25) : Color(.secondarySystemGroupedBackground))
                    }
                } header: {
                    Text("Classement")
                } footer: {
                    Text("≈ : forfait absent dans la station, estimé à partir du forfait journée.")
                }
            }
            .navigationTitle("Comparateur")
        }
    }

    // Valeur affichée à droite, selon le critère choisi
    private func valeurPrincipale(_ objStation: Station) -> String {
        switch leVueModele.critere {
        case .coutTotal:
            return String(format: "%.2f €", leVueModele.donneCoutTotal(objStation) ?? 0)
        case .prixParKm:
            return String(format: "%.2f €/km", leVueModele.donnePrixParKm(objStation) ?? 0)
        case .distance:
            return String(format: "%.1f km", leVueModele.donneDistance(objStation))
        }
    }

    // Détail du calcul sous le nom de la station
    private func detail(_ objStation: Station) -> String {
        let distance = String(format: "%.1f km", leVueModele.donneDistance(objStation))
        if let forfaits = leVueModele.donneCoutForfaits(objStation),
           let parPersonne = leVueModele.donneCoutParPersonne(objStation) {
            let symbole = leVueModele.forfaitsEstimes(objStation) ? "≈ " : ""
            return symbole + String(format: "Forfaits %.2f € + trajet %.2f € · %.2f €/pers. · ", forfaits,
                                    leVueModele.donneCoutTrajet(objStation), parPersonne) + distance
        }
        return "Pas de forfait journée dans cette station · " + distance
    }
}

#Preview {
    ComparateurView(leVueModele: StationViewModele())
}
