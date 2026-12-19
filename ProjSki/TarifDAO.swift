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

    // Ajoute un tarif à la station dont le nom est passé en paramètre
    public func ajouterTarif(unTarif: Tarif, nomStation: String) {
        let maRequete: NSFetchRequest<StationMO> = StationMO.fetchRequest()
        maRequete.predicate = NSPredicate(format: "nom == %@", nomStation)
        do {
            if let laStationMO = try leContexte.fetch(maRequete).first {
                let objTarifMO = TarifMO(context: leContexte)
                objTarifMO.type = unTarif.getType()
                objTarifMO.prix = unTarif.getPrix()
                objTarifMO.saStation = laStationMO   // la relation inverse sesTarifs est mise à jour automatiquement
                try leContexte.save()
            } else {
                print("Station \(nomStation) introuvable")
            }
        } catch let error as NSError {
            print("Impossible d'ajouter le tarif \(error)")
        }
    }
}
