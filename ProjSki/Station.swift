//
//  Station.swift
//  ProjSki
//
//  Created by Simon on 16/12/2026.
//

import Foundation
import CoreLocation
import MapKit

class Station: NSObject {
    private var nom: String
    private var coordonnee: CLLocationCoordinate2D
    private var altitude: Int
    private var kmPistes: Double
    private var tarifs: [Tarif]

    init(nom: String, coordonnee: CLLocationCoordinate2D, altitude: Int, kmPistes: Double, tarifs: [Tarif] = []) {
        self.nom = nom
        self.coordonnee = coordonnee
        self.altitude = altitude
        self.kmPistes = kmPistes
        self.tarifs = tarifs
    }

    public func getNom() -> String {
        return nom
    }
    public func getCoordonnee() -> CLLocationCoordinate2D {
        return coordonnee
    }
    public func getAltitude() -> Int {
        return altitude
    }
    public func getKmPistes() -> Double {
        return kmPistes
    }
    public func getTarifs() -> [Tarif] {
        return tarifs
    }
    // Prix du tarif pour une durée et un public donnés (nil si la station ne l'a pas)
    public func getPrix(duree: DureeForfait, type: TypeTarif) -> Double? {
        return tarifs.first(where: { $0.getDuree() == duree && $0.getType() == type })?.getPrix()
    }
}

extension Station: Identifiable {
    var id: String {
        return nom
    }
}

extension Station: MKAnnotation {
    var coordinate: CLLocationCoordinate2D {
        return coordonnee
    }
    var title: String? {
        return nom
    }
}
