import CoreData
import Foundation

@objc(DeskStoredSource)
final class DeskStoredSource: NSManagedObject {
    @NSManaged var id: UUID?
    @NSManaged var kind: String?
    @NSManaged var title: String?
    @NSManaged var capturedAt: Date?
    @NSManaged var syncScope: String?
}

@objc(DeskStoredEvidenceLink)
final class DeskStoredEvidenceLink: NSManagedObject {
    @NSManaged var id: UUID?
    @NSManaged var sourceID: UUID?
    @NSManaged var commitmentID: UUID?
    @NSManaged var excerpt: String?
}

@objc(DeskStoredCommitment)
final class DeskStoredCommitment: NSManagedObject {
    @NSManaged var id: UUID?
    @NSManaged var title: String?
    @NSManaged var status: String?
    @NSManaged var origin: String?
    @NSManaged var detail: String?
    @NSManaged var nextAction: String?
    @NSManaged var dueDate: Date?
    @NSManaged var createdAt: Date?
    @NSManaged var updatedAt: Date?
    @NSManaged var revision: Int64
}

@objc(DeskStoredLocalOnlyRecord)
final class DeskStoredLocalOnlyRecord: NSManagedObject {
    @NSManaged var id: UUID?
    @NSManaged var payload: String?
    @NSManaged var createdAt: Date?
}

enum DeskManagedObjectModel {
    static let cloudConfiguration = "DeskCloud"
    static let localConfiguration = "DeskLocal"

    static let sourceEntityName = "Source"
    static let evidenceLinkEntityName = "EvidenceLink"
    static let commitmentEntityName = "Commitment"
    static let localOnlyEntityName = "LocalOnlyRecord"

    static func make() -> NSManagedObjectModel {
        let source = entity(
            name: sourceEntityName,
            managedObjectClass: DeskStoredSource.self,
            attributes: [
                attribute("id", type: .UUIDAttributeType),
                attribute("kind", type: .stringAttributeType),
                attribute("title", type: .stringAttributeType),
                attribute("capturedAt", type: .dateAttributeType),
                attribute("syncScope", type: .stringAttributeType, defaultValue: "privateICloud")
            ]
        )

        let evidenceLink = entity(
            name: evidenceLinkEntityName,
            managedObjectClass: DeskStoredEvidenceLink.self,
            attributes: [
                attribute("id", type: .UUIDAttributeType),
                attribute("sourceID", type: .UUIDAttributeType),
                attribute("commitmentID", type: .UUIDAttributeType),
                attribute("excerpt", type: .stringAttributeType)
            ]
        )

        let commitment = entity(
            name: commitmentEntityName,
            managedObjectClass: DeskStoredCommitment.self,
            attributes: [
                attribute("id", type: .UUIDAttributeType),
                attribute("title", type: .stringAttributeType),
                attribute("status", type: .stringAttributeType),
                attribute("origin", type: .stringAttributeType),
                attribute("detail", type: .stringAttributeType),
                attribute("nextAction", type: .stringAttributeType),
                attribute("dueDate", type: .dateAttributeType),
                attribute("createdAt", type: .dateAttributeType),
                attribute("updatedAt", type: .dateAttributeType),
                attribute("revision", type: .integer64AttributeType, defaultValue: 0)
            ]
        )

        let localOnlyRecord = entity(
            name: localOnlyEntityName,
            managedObjectClass: DeskStoredLocalOnlyRecord.self,
            attributes: [
                attribute("id", type: .UUIDAttributeType),
                attribute("payload", type: .stringAttributeType),
                attribute("createdAt", type: .dateAttributeType)
            ]
        )

        let model = NSManagedObjectModel()
        model.entities = [source, evidenceLink, commitment, localOnlyRecord]
        model.setEntities(
            [source, evidenceLink, commitment],
            forConfigurationName: cloudConfiguration
        )
        model.setEntities(
            [localOnlyRecord],
            forConfigurationName: localConfiguration
        )
        return model
    }

    private static func entity(
        name: String,
        managedObjectClass: NSManagedObject.Type,
        attributes: [NSAttributeDescription]
    ) -> NSEntityDescription {
        let entity = NSEntityDescription()
        entity.name = name
        entity.managedObjectClassName = NSStringFromClass(managedObjectClass)
        entity.properties = attributes
        return entity
    }

    /// CloudKit-compatible attributes are optional or carry a default. Domain
    /// validation remains stricter than the storage representation.
    private static func attribute(
        _ name: String,
        type: NSAttributeType,
        defaultValue: Any? = nil
    ) -> NSAttributeDescription {
        let attribute = NSAttributeDescription()
        attribute.name = name
        attribute.attributeType = type
        attribute.isOptional = defaultValue == nil
        attribute.defaultValue = defaultValue
        return attribute
    }
}
