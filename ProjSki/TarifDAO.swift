//
//  TarifDAO.swift
//  ProjSki
//
//  Created by Simon on 19/12/2026.
//

import Foundation
import CoreData

class TarifDAO {
    var leContexte: NSManagedObjectContext

    public init() {
        self.leContexte = GestionCoreData.persistentContainer.viewContext
    }

    // Ajoute un tarif à la station dont le nom est passé en paramètre.
    // Si la station a déjà un tarif de même durée et de même public, son prix est mis à jour.
    public func ajouterTarif(unTarif: Tarif, nomStation: String) {
        // Recherche de la station grâce à un prédicat (filtre sur le nom)
        let maRequete: NSFetchRequest<StationMO> = StationMO.fetchRequest()
        maRequete.predicate = NSPredicate(format: "nom == %@", nomStation)
        do {
            guard let laStationMO = try leContexte.fetch(maRequete).first else {
                print("Station \(nomStation) introuvable")
                return
            }
            // Le tarif existe-t-il déjà ?
            let lesTarifsMO = laStationMO.sesTarifs as? Set<TarifMO> ?? []
            if let tarifExistant = lesTarifsMO.first(where: {
                $0.type == unTarif.getType().rawValue && $0.duree == unTarif.getDuree().rawValue
            }) {
                tarifExistant.prix = unTarif.getPrix()      // mise à jour
            } else {
                let objTarifMO = TarifMO(context: leContexte)   // ajout
                objTarifMO.type = unTarif.getType().rawValue
                objTarifMO.duree = unTarif.getDuree().rawValue
                objTarifMO.prix = unTarif.getPrix()
                objTarifMO.saStation = laStationMO   // la relation inverse sesTarifs est mise à jour automatiquement
            }
            try leContexte.save()
        } catch let error as NSError {
            print("Impossible d'ajouter le tarif \(error)")
        }
    }
}
