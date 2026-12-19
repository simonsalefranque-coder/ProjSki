//
//  SortieDAO.swift
//  ProjSki
//
//  Created by Simon on 19/12/2026.
//

import Foundation
import CoreData

class SortieDAO {
    var leContexte: NSManagedObjectContext

    public init() {
        self.leContexte = GestionCoreData.persistentContainer.viewContext
    }

    // Récupère toutes les sorties, de la plus récente à la plus ancienne
    public func chargerSorties() -> [Sortie] {
        var lesSorties: [Sortie] = []
        let maRequete: NSFetchRequest<SortieMO> = SortieMO.fetchRequest()
        maRequete.sortDescriptors = [NSSortDescriptor(key: "date", ascending: false)]
        do {
            let toutesLesSortiesMO = try leContexte.fetch(maRequete)
            for uneSortieMO in toutesLesSortiesMO {
                let objSortie = Sortie(date: uneSortieMO.date ?? Date(),
                                       nomStation: uneSortieMO.saStation?.nom ?? "",     // relation To One
                                       nomVehicule: uneSortieMO.sonVehicule?.nom,       // relation To One optionnelle
                                       note: Int(uneSortieMO.note),
                                       conditionNeige: ConditionNeige(rawValue: uneSortieMO.conditionNeige ?? "") ?? .damee,
                                       prixForfait: uneSortieMO.prixForfait,
                                       prixTrajet: uneSortieMO.prixTrajet,
                                       depenseSurPlace: uneSortieMO.depenseSurPlace,
                                       commentaire: uneSortieMO.commentaire ?? "")
                lesSorties.append(objSortie)
            }
        } catch let error as NSError {
            print("Impossible de charger les sorties \(error)")
        }
        return lesSorties
    }

    // Ajoute une sortie et la relie à sa station (et à son véhicule s'il y en a un)
    public func ajouterSortie(uneSortie: Sortie) {
        // Recherche de la station par son nom (obligatoire)
        let requeteStation: NSFetchRequest<StationMO> = StationMO.fetchRequest()
        requeteStation.predicate = NSPredicate(format: "nom == %@", uneSortie.getNomStation())
        do {
            guard let laStationMO = try leContexte.fetch(requeteStation).first else {
                print("Station \(uneSortie.getNomStation()) introuvable")
                return
            }
            let objSortieMO = SortieMO(context: leContexte)
            objSortieMO.date = uneSortie.getDate()
            objSortieMO.note = Int16(uneSortie.getNote())
            objSortieMO.conditionNeige = uneSortie.getConditionNeige().rawValue
            objSortieMO.prixForfait = uneSortie.getPrixForfait()
            objSortieMO.prixTrajet = uneSortie.getPrixTrajet()
            objSortieMO.depenseSurPlace = uneSortie.getDepenseSurPlace()
            objSortieMO.commentaire = uneSortie.getCommentaire()
            objSortieMO.saStation = laStationMO

            // Recherche du véhicule par son nom (facultatif)
            if let nomVehicule = uneSortie.getNomVehicule() {
                let requeteVehicule: NSFetchRequest<VehiculeMO> = VehiculeMO.fetchRequest()
                requeteVehicule.predicate = NSPredicate(format: "nom == %@", nomVehicule)
                objSortieMO.sonVehicule = try leContexte.fetch(requeteVehicule).first
            }
            try leContexte.save()
        } catch let error as NSError {
            print("Impossible d'ajouter la sortie \(error)")
        }
    }

    // Supprime la sortie (identifiée par sa date et le nom de sa station)
    public func supprimerSortie(uneSortie: Sortie) {
        let maRequete: NSFetchRequest<SortieMO> = SortieMO.fetchRequest()
        // Prédicat qui traverse la relation saStation
        maRequete.predicate = NSPredicate(format: "date == %@ AND saStation.nom == %@",
                                          uneSortie.getDate() as NSDate, uneSortie.getNomStation())
        do {
            for uneSortieMO in try leContexte.fetch(maRequete) {
                leContexte.delete(uneSortieMO)
            }
            try leContexte.save()
        } catch let error as NSError {
            print("Impossible de supprimer la sortie \(error)")
        }
    }
}
