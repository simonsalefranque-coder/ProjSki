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

    // Sorties
    private var lesSorties: [Sortie] = []
    private var leSortieDAO: SortieDAO = SortieDAO()

    // Comparateur
    private var lesVehicules: [Vehicule] = []
    private var leVehiculeDAO: VehiculeDAO = VehiculeDAO()
    var nomVehiculeChoisi: String = ""
    var dureeChoisie: DureeForfait = .journee
    var nbAdultes: Int = 1
    var nbEtudiants: Int = 0
    var nbEnfants: Int = 0
    var critere: Critere = .coutTotal
    private let coefficientRoute: Double = 1.3   // la route est ~30 % plus longue que la ligne droite

    override public init() {
        super.init()
        // Chargement des stations depuis Core Data
        toutesLesStations = leDAO.chargerStations()

        // Au premier lancement la base est vide : on ajoute quelques stations de test
        if toutesLesStations.isEmpty {
            ajouterStationsDeTest()
        }

        // Chargement des véhicules (un véhicule de test si la base est vide)
        lesVehicules = leVehiculeDAO.chargerVehicules()
        if lesVehicules.isEmpty {
            ajouterVehicule(unVehicule: Vehicule(nom: "Ma voiture", consommation: 6.0, prixCarburant: 1.80))
        }
        nomVehiculeChoisi = lesVehicules.first?.getNom() ?? ""

        // Chargement des sorties
        lesSorties = leSortieDAO.chargerSorties()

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

    // MARK: - Sorties

    public func donneSorties() -> [Sortie] {
        return lesSorties
    }

    // Sorties faites dans une station donnée
    public func donneSorties(_ objStation: Station) -> [Sortie] {
        return lesSorties.filter { $0.getNomStation() == objStation.getNom() }
    }

    public func ajouterSortie(uneSortie: Sortie) {
        leSortieDAO.ajouterSortie(uneSortie: uneSortie)
        lesSorties = leSortieDAO.chargerSorties()   // rechargement pour garder le tri par date
    }

    public func supprimerSortie(uneSortie: Sortie) {
        leSortieDAO.supprimerSortie(uneSortie: uneSortie)
        lesSorties = leSortieDAO.chargerSorties()
    }

    public func donneTotalDepense() -> Double {
        return lesSorties.reduce(0) { $0 + $1.prixTotal }
    }

    public func donneNoteMoyenne() -> Double? {
        if lesSorties.isEmpty { return nil }
        return Double(lesSorties.reduce(0) { $0 + $1.getNote() }) / Double(lesSorties.count)
    }

    // Valeurs proposées par défaut dans le formulaire d'une nouvelle sortie
    public func proposePrixForfait(_ objStation: Station) -> Double {
        return objStation.getPrix(duree: .journee, type: .adulte) ?? 0
    }
    public func proposePrixTrajet(_ objStation: Station, nomVehicule: String?) -> Double {
        guard let nom = nomVehicule,
              let leVehicule = lesVehicules.first(where: { $0.getNom() == nom }) else { return 0 }
        let kmAllerRetour = donneDistance(objStation) * 2 * coefficientRoute
        return kmAllerRetour * leVehicule.getConsommation() / 100 * leVehicule.getPrixCarburant()
    }

    // MARK: - Véhicules

    public func donneVehicules() -> [Vehicule] {
        return lesVehicules
    }

    public func ajouterVehicule(unVehicule: Vehicule) {
        leVehiculeDAO.ajouterVehicule(unVehicule: unVehicule)
        lesVehicules.append(unVehicule)
        if nomVehiculeChoisi.isEmpty {
            nomVehiculeChoisi = unVehicule.getNom()
        }
    }

    public func donneVehiculeChoisi() -> Vehicule? {
        return lesVehicules.first(where: { $0.getNom() == nomVehiculeChoisi })
    }

    // MARK: - Comparateur

    public func donneNbPersonnes() -> Int {
        return nbAdultes + nbEtudiants + nbEnfants
    }

    // Prix d'un forfait pour un public, pour la durée choisie, avec les règles de repli :
    // 1) le tarif exact (durée + public)
    // 2) sinon le tarif adulte de la même durée
    // 3) sinon estimation depuis le forfait journée (demi-journée = 1 journée, week-end = 2, semaine = 6)
    // Renvoie nil si la station n'a même pas de forfait journée.
    // estime = true si le prix vient d'une estimation depuis la journée
    public func donnePrixUnitaire(_ objStation: Station, type: TypeTarif) -> (prix: Double, estime: Bool)? {
        if let prix = objStation.getPrix(duree: dureeChoisie, type: type) {
            return (prix, false)
        }
        if let prix = objStation.getPrix(duree: dureeChoisie, type: .adulte) {
            return (prix, false)
        }
        if dureeChoisie != .journee {
            let facteur = dureeChoisie.nbJourneesEquivalentes
            if let prixJournee = objStation.getPrix(duree: .journee, type: type) {
                return (prixJournee * facteur, true)
            }
            if let prixJournee = objStation.getPrix(duree: .journee, type: .adulte) {
                return (prixJournee * facteur, true)
            }
        }
        return nil
    }

    // Prix du forfait adulte pour la durée choisie (sert au prix par km)
    public func donnePrixForfait(_ objStation: Station) -> Double? {
        return donnePrixUnitaire(objStation, type: .adulte)?.prix
    }

    // Total des forfaits du groupe : adultes + étudiants + enfants
    public func donneCoutForfaits(_ objStation: Station) -> Double? {
        if donneNbPersonnes() == 0 { return nil }
        var total: Double = 0
        let groupe: [(TypeTarif, Int)] = [(.adulte, nbAdultes), (.etudiant, nbEtudiants), (.enfant, nbEnfants)]
        for (leType, nombre) in groupe where nombre > 0 {
            guard let prixUnitaire = donnePrixUnitaire(objStation, type: leType) else { return nil }
            total += Double(nombre) * prixUnitaire.prix
        }
        return total
    }

    // Vrai si au moins un des forfaits du groupe a été estimé à partir du forfait journée
    public func forfaitsEstimes(_ objStation: Station) -> Bool {
        let groupe: [(TypeTarif, Int)] = [(.adulte, nbAdultes), (.etudiant, nbEtudiants), (.enfant, nbEnfants)]
        for (leType, nombre) in groupe where nombre > 0 {
            if donnePrixUnitaire(objStation, type: leType)?.estime == true {
                return true
            }
        }
        return false
    }

    // Coût de l'aller-retour en voiture (pour toute la voiture)
    public func donneCoutTrajet(_ objStation: Station) -> Double {
        guard let leVehicule = donneVehiculeChoisi() else { return 0 }
        let kmAllerRetour = donneDistance(objStation) * 2 * coefficientRoute
        let litres = kmAllerRetour * leVehicule.getConsommation() / 100
        return litres * leVehicule.getPrixCarburant()
    }

    // Coût total du groupe : forfaits + trajet
    public func donneCoutTotal(_ objStation: Station) -> Double? {
        guard let forfaits = donneCoutForfaits(objStation) else { return nil }
        return forfaits + donneCoutTrajet(objStation)
    }

    // Coût total divisé par le nombre de personnes
    public func donneCoutParPersonne(_ objStation: Station) -> Double? {
        guard let total = donneCoutTotal(objStation) else { return nil }
        return total / Double(max(donneNbPersonnes(), 1))
    }

    // Prix du forfait divisé par le nombre de km de pistes
    public func donnePrixParKm(_ objStation: Station) -> Double? {
        guard let forfait = donnePrixForfait(objStation), objStation.getKmPistes() > 0 else { return nil }
        return forfait / objStation.getKmPistes()
    }

    // Stations classées de la plus intéressante à la moins intéressante selon le critère choisi
    public func donneClassement() -> [Station] {
        switch critere {
        case .distance:
            return toutesLesStations.sorted { donneDistance($0) < donneDistance($1) }
        case .coutTotal:
            return toutesLesStations
                .filter { donneCoutTotal($0) != nil }
                .sorted { donneCoutTotal($0)! < donneCoutTotal($1)! }
        case .prixParKm:
            return toutesLesStations
                .filter { donnePrixParKm($0) != nil }
                .sorted { donnePrixParKm($0)! < donnePrixParKm($1)! }
        }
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
        // Volontairement incomplets pour tester les règles de repli :
        // Artouste n'a pas de forfait week-end, La Pierre Saint-Martin pas de demi-journée
        let tarifsDeTest: [(String, DureeForfait, TypeTarif, Double)] = [
            ("Gourette", .journee, .adulte, 42), ("Gourette", .journee, .etudiant, 36), ("Gourette", .journee, .enfant, 30),
            ("Gourette", .demiJournee, .adulte, 33), ("Gourette", .weekEnd, .adulte, 78),
            ("Artouste", .journee, .adulte, 33), ("Artouste", .journee, .etudiant, 28), ("Artouste", .journee, .enfant, 25),
            ("Artouste", .demiJournee, .adulte, 26),
            ("La Pierre Saint-Martin", .journee, .adulte, 38), ("La Pierre Saint-Martin", .journee, .etudiant, 32),
            ("La Pierre Saint-Martin", .journee, .enfant, 28), ("La Pierre Saint-Martin", .weekEnd, .adulte, 70)
        ]
        for (nomStation, laDuree, leType, lePrix) in tarifsDeTest {
            leTarifDAO.ajouterTarif(unTarif: Tarif(type: leType, duree: laDuree, prix: lePrix), nomStation: nomStation)
        }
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
