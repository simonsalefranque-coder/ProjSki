//
//  SortieMO+CoreDataProperties.swift
//  ProjSki
//
//  Created by etudiant on 16/12/2026.
//
//

public import Foundation
public import CoreData


public typealias SortieMOCoreDataPropertiesSet = NSSet

extension SortieMO {

    @nonobjc public class func fetchRequest() -> NSFetchRequest<SortieMO> {
        return NSFetchRequest<SortieMO>(entityName: "Sortie")
    }

    @NSManaged nonisolated public var commentaire: String?
    @NSManaged nonisolated public var conditionNeige: String?
    @NSManaged nonisolated public var date: Date?
    @NSManaged nonisolated public var depenseSurPlace: Double
    @NSManaged nonisolated public var note: Int16
    @NSManaged nonisolated public var prixForfait: Double
    @NSManaged nonisolated public var prixTrajet: Double
    @NSManaged nonisolated public var saStation: StationMO?
    @NSManaged nonisolated public var sonVehicule: VehiculeMO?

}

extension SortieMO : Identifiable {

}
