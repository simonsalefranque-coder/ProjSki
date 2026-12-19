//
//  Tarif.swift
//  ProjSki
//
//  Created by Simon on 19/12/2026.
//

import Foundation

class Tarif {
    private var type: String
    private var prix: Double  

    init(type: String, prix: Double) {
        self.type = type
        self.prix = prix
    }

    public func getType() -> String {
        return type
    }
    public func getPrix() -> Double {
        return prix
    }
}

extension Tarif: Identifiable {
    var id: String {
        return type
    }
}
