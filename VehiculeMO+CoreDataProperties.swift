//
//  VehiculeMO+CoreDataProperties.swift
//  ProjSki
//
//  Created by etudiant on 16/12/2026.
//
//

public import Foundation
public import CoreData


public typealias VehiculeMOCoreDataPropertiesSet = NSSet

extension VehiculeMO {

    @nonobjc public class func fetchRequest() -> NSFetchRequest<VehiculeMO> {
        return NSFetchRequest<VehiculeMO>(entityName: "Vehicule")
    }

    @NSManaged nonisolated public var nom: String?
    @NSManaged nonisolated public var consommation: Double
    @NSManaged nonisolated public var prixCarburant: Double
    @NSManaged nonisolated public var nbPassager: Int16
    @NSManaged nonisolated public var sesSorties: NSSet?

}

// MARK: Generated accessors for sesSorties
extension VehiculeMO {

    @objc(addSesSortiesObject:)
    @NSManaged nonisolated public func addToSesSorties(_ value: SortieMO)

    @objc(removeSesSortiesObject:)
    @NSManaged nonisolated public func removeFromSesSorties(_ value: SortieMO)

    @objc(addSesSorties:)
    @NSManaged nonisolated public func addToSesSorties(_ values: NSSet)

    @objc(removeSesSorties:)
    @NSManaged nonisolated public func removeFromSesSorties(_ values: NSSet)

}

extension VehiculeMO : Identifiable {

}
