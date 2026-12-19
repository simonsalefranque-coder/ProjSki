//
//  TypeTarif.swift
//  ProjSki
//
//  Created by Simon on 19/12/2026.
//

import Foundation

// Public concerné par un tarif (liste fixe : les noms sont identiques dans toutes les stations)
enum TypeTarif: String, CaseIterable, Identifiable {
    case adulte = "Adulte"
    case etudiant = "Étudiant"
    case enfant = "Enfant"

    var id: String {
        return rawValue
    }
}

// Durée d'un forfait
enum DureeForfait: String, CaseIterable, Identifiable {
    case demiJournee = "Demi-journée"
    case journee = "Journée"
    case weekEnd = "Week-end"
    case semaine = "Semaine"

    var id: String {
        return rawValue
    }

    // Si la station n'a pas ce forfait, on l'estime à partir du forfait journée :
    // demi-journée -> 1 journée, week-end -> 2 journées, semaine -> 6 journées
    var nbJourneesEquivalentes: Double {
        switch self {
        case .demiJournee: return 1
        case .journee: return 1
        case .weekEnd: return 2
        case .semaine: return 6
        }
    }
}
