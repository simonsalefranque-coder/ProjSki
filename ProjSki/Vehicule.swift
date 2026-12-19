//
//  Vehicule.swift
//  ProjSki
//
//  Created by Simon on 19/12/2026.
//

import Foundation

class Vehicule {
    private var nom: String
    private var consommation: Double   // en L/100 km
    private var prixCarburant: Double  // en €/L

    init(nom: String, consommation: Double, prixCarburant: Double) {
        self.nom = nom
        self.consommation = consommation
        self.prixCarburant = prixCarburant
    }

    public func getNom() -> String {
        return nom
    }
    public func getConsommation() -> Double {
        return consommation
    }
    public func getPrixCarburant() -> Double {
        return prixCarburant
    }
}

extension Vehicule: Identifiable {
    var id: String {
        return nom
    }
}
