//
//  TarifMO+CoreDataProperties.swift
//  ProjSki
//
//  Created by etudiant on 16/12/2026.
//
//

public import Foundation
public import CoreData


public typealias TarifMOCoreDataPropertiesSet = NSSet

extension TarifMO {

    @nonobjc public class func fetchRequest() -> NSFetchRequest<TarifMO> {
        return NSFetchRequest<TarifMO>(entityName: "Tarif")
    }

    @NSManaged nonisolated public var duree: String?
    @NSManaged nonisolated public var prix: Double
    @NSManaged nonisolated public var type: String?
    @NSManaged nonisolated public var saStation: StationMO?

}

extension TarifMO : Identifiable {

}
