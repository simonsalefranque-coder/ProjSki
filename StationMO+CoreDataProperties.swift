//
//  StationMO+CoreDataProperties.swift
//  ProjSki
//
//  Created by etudiant on 16/12/2026.
//
//

public import Foundation
public import CoreData


public typealias StationMOCoreDataPropertiesSet = NSSet

extension StationMO {

    @nonobjc public class func fetchRequest() -> NSFetchRequest<StationMO> {
        return NSFetchRequest<StationMO>(entityName: "Station")
    }

    @NSManaged nonisolated public var altitude: Int32
    @NSManaged nonisolated public var kmPistes: Double
    @NSManaged nonisolated public var latitude: Double
    @NSManaged nonisolated public var longitude: Double
    @NSManaged nonisolated public var nom: String?
    @NSManaged nonisolated public var sesTarifs: NSSet?
    @NSManaged nonisolated public var sesSorties: NSSet?

}

// MARK: Generated accessors for sesTarifs
extension StationMO {

    @objc(addSesTarifsObject:)
    @NSManaged nonisolated public func addToSesTarifs(_ value: TarifMO)

    @objc(removeSesTarifsObject:)
    @NSManaged nonisolated public func removeFromSesTarifs(_ value: TarifMO)

    @objc(addSesTarifs:)
    @NSManaged nonisolated public func addToSesTarifs(_ values: NSSet)

    @objc(removeSesTarifs:)
    @NSManaged nonisolated public func removeFromSesTarifs(_ values: NSSet)

}

// MARK: Generated accessors for sesSorties
extension StationMO {

    @objc(addSesSortiesObject:)
    @NSManaged nonisolated public func addToSesSorties(_ value: SortieMO)

    @objc(removeSesSortiesObject:)
    @NSManaged nonisolated public func removeFromSesSorties(_ value: SortieMO)

    @objc(addSesSorties:)
    @NSManaged nonisolated public func addToSesSorties(_ values: NSSet)

    @objc(removeSesSorties:)
    @NSManaged nonisolated public func removeFromSesSorties(_ values: NSSet)

}

extension StationMO : Identifiable {

}
