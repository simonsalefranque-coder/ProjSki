//
//  AjoutSortieView.swift
//  ProjSki
//
//  Created by Simon on 19/12/2026.
//

import SwiftUI

struct AjoutSortieView: View {
    var leVueModele: StationViewModele
    @Environment(\.dismiss) private var fermer

    @State private var nomStation: String = ""
    @State private var nomVehicule: String = ""     // "" = pas de véhicule
    @State private var date: Date = Date()
    @State private var note: Int = 5
    @State private var conditionNeige: ConditionNeige = .damee
    @State private var prixForfait: String = ""
    @State private var prixTrajet: String = ""
    @State private var depenseSurPlace: String = ""
    @State private var commentaire: String = ""
    @State private var message: String = ""

    var body: some View {
        Form {
            Section("Sortie") {
                Picker("Station", selection: $nomStation) {
                    ForEach(leVueModele.donneTous()) { objStation in
                        Text(objStation.getNom()).tag(objStation.getNom())
                    }
                }
                DatePicker("Date", selection: $date, displayedComponents: .date)
                Picker("Neige", selection: $conditionNeige) {
                    ForEach(ConditionNeige.allCases) { laCondition in
                        Text(laCondition.rawValue).tag(laCondition)
                    }
                }
                Stepper("Note : \(note)/10", value: $note, in: 0...10)
            }

            Section("Dépenses (€)") {
                Picker("Véhicule", selection: $nomVehicule) {
                    Text("Aucun").tag("")
                    ForEach(leVueModele.donneVehicules()) { objVehicule in
                        Text(objVehicule.getNom()).tag(objVehicule.getNom())
                    }
                }
                LabeledContent("Forfait") {
                    TextField("0", text: $prixForfait)
                        .keyboardType(.decimalPad)
                        .multilineTextAlignment(.trailing)
                }
                LabeledContent("Trajet") {
                    TextField("0", text: $prixTrajet)
                        .keyboardType(.decimalPad)
                        .multilineTextAlignment(.trailing)
                }
                LabeledContent("Sur place") {
                    TextField("0", text: $depenseSurPlace)
                        .keyboardType(.decimalPad)
                        .multilineTextAlignment(.trailing)
                }
            }

            Section("Commentaire") {
                TextField("Ex : super journée, poudreuse le matin", text: $commentaire, axis: .vertical)
            }

            Button("Enregistrer la sortie") {
                enregistrer()
            }
            if !message.isEmpty {
                Text(message)
                    .font(.caption)
            }
        }
        .navigationTitle("Nouvelle sortie")
        .onAppear {
            // Valeurs par défaut : première station et véhicule choisi dans le comparateur
            if nomStation.isEmpty {
                nomStation = leVueModele.donneTous().first?.getNom() ?? ""
                nomVehicule = leVueModele.nomVehiculeChoisi
                proposerPrix()
            }
        }
        // Quand on change de station ou de véhicule, on repropose les prix
        .onChange(of: nomStation) { proposerPrix() }
        .onChange(of: nomVehicule) { proposerPrix() }
    }

    // Pré-remplit le forfait (journée adulte) et le trajet (calculé avec le véhicule)
    private func proposerPrix() {
        guard let laStation = leVueModele.donneTous().first(where: { $0.getNom() == nomStation }) else { return }
        prixForfait = String(format: "%.2f", leVueModele.proposePrixForfait(laStation))
        prixTrajet = String(format: "%.2f", leVueModele.proposePrixTrajet(laStation, nomVehicule: nomVehicule.isEmpty ? nil : nomVehicule))
    }

    // Convertit un texte en nombre (virgule acceptée, vide = 0)
    private func nombre(_ texte: String) -> Double? {
        if texte.isEmpty { return 0 }
        return Double(texte.replacingOccurrences(of: ",", with: "."))
    }

    private func enregistrer() {
        guard !nomStation.isEmpty else {
            message = "Choisir une station"
            return
        }
        guard let forfait = nombre(prixForfait), let trajet = nombre(prixTrajet), let surPlace = nombre(depenseSurPlace) else {
            message = "Les montants doivent être des nombres"
            return
        }
        let laSortie = Sortie(date: date, nomStation: nomStation,
                              nomVehicule: nomVehicule.isEmpty ? nil : nomVehicule,
                              note: note, conditionNeige: conditionNeige,
                              prixForfait: forfait, prixTrajet: trajet, depenseSurPlace: surPlace,
                              commentaire: commentaire)
        leVueModele.ajouterSortie(uneSortie: laSortie)
        fermer()   // retour à la liste des sorties
    }
}

#Preview {
    NavigationStack {
        AjoutSortieView(leVueModele: StationViewModele())
    }
}
