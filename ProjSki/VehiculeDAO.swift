//
//  VehiculeDAO.swift
//  ProjSki
//
//  Created by Simon on 19/12/2026.
//

import Foundation
import CoreData

class VehiculeDAO {
    var leContexte: NSManagedObjectContext

    public init() {
        self.leContexte = GestionCoreData.persistentContainer.viewContext
    }

    // Récupère tous les véhicules (triés par nom) sous forme d'objets métier Vehicule
    public func chargerVehicules() -> [Vehicule] {
        var lesVehicules: [Vehicule] = []
        let maRequete: NSFetchRequest<VehiculeMO> = VehiculeMO.fetchRequest()
        maRequete.sortDescriptors = [NSSortDescriptor(key: "nom", ascending: true)]
        do {
            let tousLesVehiculesMO = try leContexte.fetch(maRequete)
            for unVehiculeMO in tousLesVehiculesMO {
                let objVehicule = Vehicule(nom: unVehiculeMO.nom ?? "",
                                           consommation: unVehiculeMO.consommation,
                                           prixCarburant: unVehiculeMO.prixCarburant)
                lesVehicules.append(objVehicule)
            }
        } catch let error as NSError {
            print("Impossible de charger les véhicules \(error)")
        }
        return lesVehicules
    }

    // Ajoute dans l'entité Vehicule les données du véhicule passé en paramètre
    public func ajouterVehicule(unVehicule: Vehicule) {
        let objVehiculeMO = VehiculeMO(context: leContexte)
        objVehiculeMO.nom = unVehicule.getNom()
        objVehiculeMO.consommation = unVehicule.getConsommation()
        objVehiculeMO.prixCarburant = unVehicule.getPrixCarburant()
        do {
            try leContexte.save()
        } catch let error as NSError {
            print("Impossible de sauver le contexte \(error)")
        }
    }
}
