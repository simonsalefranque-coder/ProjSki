//
//  Tarif.swift
//  ProjSki
//
//  Created by Simon on 19/12/2026.
//

import Foundation

class Tarif {
    private var type: TypeTarif      // Adulte, Étudiant, Enfant
    private var duree: DureeForfait  // Demi-journée, Journée, Week-end, Semaine
    private var prix: Double         // en euros

    init(type: TypeTarif, duree: DureeForfait, prix: Double) {
        self.type = type
        self.duree = duree
        self.prix = prix
    }

    public func getType() -> TypeTarif {
        return type
    }
    public func getDuree() -> DureeForfait {
        return duree
    }
    public func getPrix() -> Double {
        return prix
    }
}

extension Tarif: Identifiable {
    var id: String {
        return duree.rawValue + "-" + type.rawValue
    }
}
