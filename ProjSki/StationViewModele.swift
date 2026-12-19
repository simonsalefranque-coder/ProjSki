//
//  StationViewModele.swift
//  ProjSki
//
//  Created by Simon on 18/12/2026.
//

import Foundation
import CoreLocation

@Observable // rend observables par SwiftUI les changements du VueModele
class StationViewModele: NSObject, CLLocationManagerDelegate {
    private var toutesLesStations: [Station] = []
    private var locationManager: CLLocationManager?
    private var localisationUtilisateur: CLLocation?
    private var leDAO: StationDAO = StationDAO()
    private var leTarifDAO: TarifDAO = TarifDAO()

    override public init() {
        super.init()
        // Chargement des stations depuis Core Data
        toutesLesStations = leDAO.chargerStations()

        // Au premier lancement la base est vide : on ajoute quelques stations de test
        if toutesLesStations.isEmpty {
            ajouterStationsDeTest()
        }

        // Géolocalisation
        locationManager = CLLocationManager()
        locationManager?.delegate = self
        gestionDeLaGeolocalisation()
        if let location = locationManager?.location {
            localisationUtilisateur = location
        } else {
            // Position par défaut (Pau) si la position n'est pas encore connue
            localisationUtilisateur = CLLocation(latitude: 43.2951, longitude: -0.3708)
        }
    }

    public func donneTous() -> [Station] {
        return toutesLesStations
    }

    public func ajouter(uneStation: Station) {
        leDAO.ajouterStation(uneStation: uneStation)
        toutesLesStations.append(uneStation)
    }

    // Ajoute un tarif à une station puis recharge les stations depuis Core Data
    public func ajouterTarif(unTarif: Tarif, aLaStation objStation: Station) {
        leTarifDAO.ajouterTarif(unTarif: unTarif, nomStation: objStation.getNom())
        toutesLesStations = leDAO.chargerStations()
    }

    // Renvoie les tarifs à jour d'une station
    public func donneTarifs(_ objStation: Station) -> [Tarif] {
        if let laStation = toutesLesStations.first(where: { $0.getNom() == objStation.getNom() }) {
            return laStation.getTarifs()
        }
        return []
    }

    // Distance à vol d'oiseau entre l'utilisateur et la station, en km
    public func donneDistance(_ objStation: Station) -> Double {
        let localisationStation = CLLocation(latitude: objStation.getCoordonnee().latitude,
                                             longitude: objStation.getCoordonnee().longitude)
        let distanceEnMetre = localisationStation.distance(from: localisationUtilisateur!)
        return distanceEnMetre / 1000
    }

    private func ajouterStationsDeTest() {
        ajouter(uneStation: Station(nom: "Gourette",
                                    coordonnee: CLLocationCoordinate2D(latitude: 42.9590, longitude: -0.3330),
                                    altitude: 1400, kmPistes: 42))
        ajouter(uneStation: Station(nom: "Artouste",
                                    coordonnee: CLLocationCoordinate2D(latitude: 42.8790, longitude: -0.4030),
                                    altitude: 1250, kmPistes: 25))
        ajouter(uneStation: Station(nom: "La Pierre Saint-Martin",
                                    coordonnee: CLLocationCoordinate2D(latitude: 42.9780, longitude: -0.7450),
                                    altitude: 1650, kmPistes: 27))

        // Tarifs de test (prix approximatifs, à vérifier)
        leTarifDAO.ajouterTarif(unTarif: Tarif(type: "Journée adulte", prix: 42), nomStation: "Gourette")
        leTarifDAO.ajouterTarif(unTarif: Tarif(type: "Journée étudiant", prix: 36), nomStation: "Gourette")
        leTarifDAO.ajouterTarif(unTarif: Tarif(type: "Journée adulte", prix: 33), nomStation: "Artouste")
        leTarifDAO.ajouterTarif(unTarif: Tarif(type: "Journée étudiant", prix: 28), nomStation: "Artouste")
        leTarifDAO.ajouterTarif(unTarif: Tarif(type: "Journée adulte", prix: 38), nomStation: "La Pierre Saint-Martin")
        leTarifDAO.ajouterTarif(unTarif: Tarif(type: "Journée étudiant", prix: 32), nomStation: "La Pierre Saint-Martin")
        toutesLesStations = leDAO.chargerStations()
    }

    public func gestionDeLaGeolocalisation() {
        locationManager?.requestWhenInUseAuthorization()
        locationManager?.startUpdatingLocation()
    }

    // Appelée automatiquement lorsqu'une nouvelle position est disponible
    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        if let dernierePosition = locations.last {
            localisationUtilisateur = dernierePosition
        }
    }

    // Appelée si l'autorisation change
    func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
        switch manager.authorizationStatus {
        case .authorizedWhenInUse, .authorizedAlways:
            manager.startUpdatingLocation()
        case .denied, .restricted:
            print("Localisation interdite")
        case .notDetermined:
            print("Autorisation non encore demandée")
        @unknown default:
            break
        }
    }
}
