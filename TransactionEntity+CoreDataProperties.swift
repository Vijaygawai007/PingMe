//
//  TransactionEntity+CoreDataProperties.swift
//  PingMe
//
//  Created by Vijay on 31/12/26.
//
//

public import Foundation
public import CoreData


public typealias TransactionEntityCoreDataPropertiesSet = NSSet

extension TransactionEntity {

    @nonobjc public class func fetchRequest() -> NSFetchRequest<TransactionEntity> {
        return NSFetchRequest<TransactionEntity>(entityName: "TransactionEntity")
    }

    @NSManaged public var id: UUID?
    @NSManaged public var title: String?
    @NSManaged public var date: String?
    @NSManaged public var amount: Double
    @NSManaged public var isIncome: Bool
    @NSManaged public var icon: String?
    @NSManaged public var billText: String?
    @NSManaged public var createdAt: Date?

}

extension TransactionEntity : Identifiable {

}
