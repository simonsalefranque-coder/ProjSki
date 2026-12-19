//
//  SortiesView.swift
//  ProjSki
//
//  Created by Simon on 19/12/2026.
//

import SwiftUI

struct SortiesView: View {
    var leVueModele: StationViewModele

    var body: some View {
        NavigationStack {
            List {
                Section("Bilan") {
                    HStack {
                        Text("Sorties")
                        Spacer()
                        Text("\(leVueModele.donneSorties().count)")
                    }
                    HStack {
                        Text("Total dépensé")
                        Spacer()
                        Text(String(format: "%.2f €", leVueModele.donneTotalDepense()))
                    }
                    if let moyenne = leVueModele.donneNoteMoyenne() {
                        HStack {
                            Text("Note moyenne")
                            Spacer()
                            Text(String(format: "%.1f / 10", moyenne))
                        }
                    }
                }

                Section("Mes sorties") {
                    if leVueModele.donneSorties().isEmpty {
                        Text("Aucune sortie : appuie sur + pour en ajouter une")
                    }
                    ForEach(leVueModele.donneSorties()) { objSortie in
                        LigneSortieView(objSortie: objSortie)
                    }
                    .onDelete { lesIndex in
                        // Suppression par glissement vers la gauche
                        let aSupprimer = lesIndex.map { leVueModele.donneSorties()[$0] }
                        for uneSortie in aSupprimer {
                            leVueModele.supprimerSortie(uneSortie: uneSortie)
                        }
                    }
                }
            }
            .navigationTitle("Sorties")
            .toolbar {
                NavigationLink {
                    AjoutSortieView(leVueModele: leVueModele)
                } label: {
                    Image(systemName: "plus")
                }
            }
        }
    }
}

// Une ligne de la liste des sorties (réutilisée dans le détail d'une station)
struct LigneSortieView: View {
    var objSortie: Sortie

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack {
                Text(objSortie.getNomStation())
                    .font(.headline)
                Spacer()
                Text("\(objSortie.getNote())/10")
                    .bold()
            }
            Text(objSortie.getDate().formatted(date: .abbreviated, time: .omitted) + " · " + objSortie.getConditionNeige().rawValue)
                .font(.caption)
            Text(String(format: "Forfait %.2f € + trajet %.2f € + sur place %.2f € = %.2f €",
                        objSortie.getPrixForfait(), objSortie.getPrixTrajet(),
                        objSortie.getDepenseSurPlace(), objSortie.prixTotal))
                .font(.caption)
            if !objSortie.getCommentaire().isEmpty {
                Text(objSortie.getCommentaire())
                    .font(.caption)
                    .italic()
            }
        }
    }
}

#Preview {
    SortiesView(leVueModele: StationViewModele())
}
