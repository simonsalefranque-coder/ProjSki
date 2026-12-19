//
//  Critere.swift
//  ProjSki
//
//  Created by Simon on 19/12/2026.
//

import Foundation

// Critères possibles pour classer les stations dans le comparateur
enum Critere: String, CaseIterable, Identifiable {
    case coutTotal = "Coût total"
    case prixParKm = "Prix / km de piste"
    case distance = "Distance"

    var id: String {
        return rawValue
    }
}
