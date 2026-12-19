//
//  Sortie.swift
//  ProjSki
//
//  Created by Simon on 19/12/2026.
//

import Foundation

// Conditions de neige possibles (liste fixe)
enum ConditionNeige: String, CaseIterable, Identifiable {
    case poudreuse = "Poudreuse"
    case damee = "Damée"
    case printemps = "Neige de printemps"
    case soupe = "Soupe"
    case glacee = "Glacée"

    var id: String {
        return rawValue
    }
}

class Sortie {
    private var date: Date
    private var nomStation: String          // relation saStation
    private var nomVehicule: String?        // relation sonVehicule (optionnelle)
    private var note: Int                   // de 0 à 10
    private var conditionNeige: ConditionNeige
    private var prixForfait: Double
    private var prixTrajet: Double
    private var depenseSurPlace: Double
    private var commentaire: String

    init(date: Date, nomStation: String, nomVehicule: String?, note: Int, conditionNeige: ConditionNeige,
         prixForfait: Double, prixTrajet: Double, depenseSurPlace: Double, commentaire: String) {
        self.date = date
        self.nomStation = nomStation
        self.nomVehicule = nomVehicule
        self.note = note
        self.conditionNeige = conditionNeige
        self.prixForfait = prixForfait
        self.prixTrajet = prixTrajet
        self.depenseSurPlace = depenseSurPlace
        self.commentaire = commentaire
    }

    public func getDate() -> Date {
        return date
    }
    public func getNomStation() -> String {
        return nomStation
    }
    public func getNomVehicule() -> String? {
        return nomVehicule
    }
    public func getNote() -> Int {
        return note
    }
    public func getConditionNeige() -> ConditionNeige {
        return conditionNeige
    }
    public func getPrixForfait() -> Double {
        return prixForfait
    }
    public func getPrixTrajet() -> Double {
        return prixTrajet
    }
    public func getDepenseSurPlace() -> Double {
        return depenseSurPlace
    }
    public func getCommentaire() -> String {
        return commentaire
    }

    // Propriété calculée : on ne stocke pas une donnée qu'on peut calculer
    public var prixTotal: Double {
        return prixForfait + prixTrajet + depenseSurPlace
    }
}

extension Sortie: Identifiable {
    var id: String {
        return nomStation + "-" + String(date.timeIntervalSince1970)
    }
}
