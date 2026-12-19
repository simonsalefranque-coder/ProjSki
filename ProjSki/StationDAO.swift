//
//  StationDAO.swift
//  ProjSki
//
//  Created by Simon on 18/12/2026.
//

import Foundation
import CoreData
import CoreLocation

class StationDAO {
    var leContexte: NSManagedObjectContext

    public init() {
        self.leContexte = GestionCoreData.persistentContainer.viewContext
    }

    // Récupère toutes les stations de l'entité Station (triées par nom) et les renvoie sous forme d'objets de la classe métier Station
    public func chargerStations() -> [Station] {
        var lesStations: [Station] = []
        let maRequete: NSFetchRequest<StationMO> = StationMO.fetchRequest()
        maRequete.sortDescriptors = [NSSortDescriptor(key: "nom", ascending: true)]
        do {
            let toutesLesStationsMO = try leContexte.fetch(maRequete)
            for uneStationMO in toutesLesStationsMO {
                let coordonnee = CLLocationCoordinate2D(latitude: uneStationMO.latitude, longitude: uneStationMO.longitude)
                // Conversion des tarifs liés (relation To Many sesTarifs) en objets métier Tarif
                var lesTarifs: [Tarif] = []
                if let lesTarifsMO = uneStationMO.sesTarifs as? Set<TarifMO> {
                    for unTarifMO in lesTarifsMO {
                        // Conversion des chaînes stockées en enum (valeurs par défaut si inconnues)
                        let leType = TypeTarif(rawValue: unTarifMO.type ?? "") ?? .adulte
                        let laDuree = DureeForfait(rawValue: unTarifMO.duree ?? "") ?? .journee
                        lesTarifs.append(Tarif(type: leType, duree: laDuree, prix: unTarifMO.prix))
                    }
                }
                lesTarifs.sort { $0.getPrix() < $1.getPrix() }
                let objStation = Station(nom: uneStationMO.nom ?? "",
                                         coordonnee: coordonnee,
                                         altitude: Int(uneStationMO.altitude),
                                         kmPistes: uneStationMO.kmPistes,
                                         tarifs: lesTarifs)
                lesStations.append(objStation)
            }
        } catch let error as NSError {
            print("Impossible de charger les stations \(error)")
        }
        return lesStations
    }

    // Ajoute dans l'entité Station les données de la station passée en paramètre
    public func ajouterStation(uneStation: Station) {
        let objStationMO = StationMO(context: leContexte)
        objStationMO.nom = uneStation.getNom()
        objStationMO.latitude = uneStation.getCoordonnee().latitude
        objStationMO.longitude = uneStation.getCoordonnee().longitude
        objStationMO.altitude = Int32(uneStation.getAltitude())
        objStationMO.kmPistes = uneStation.getKmPistes()
        do {
            try leContexte.save()
        } catch let error as NSError {
            print("Impossible de sauver le contexte \(error)")
        }
    }
}
