import Foundation
import CoreData

/// Database service protocol
@MainActor
protocol DatabaseServiceProtocol {
    func save(entity: NSManagedObject) throws
    func delete(entity: NSManagedObject) throws
    func fetch<T: NSManagedObject>(_ type: T.Type, predicate: NSPredicate?) throws -> [T]
    func count<T: NSManagedObject>(_ type: T.Type, predicate: NSPredicate?) throws -> Int
    func update(entity: NSManagedObject) throws
}

/// Core Data stack manager
@MainActor
final class DatabaseService: DatabaseServiceProtocol {
    static let shared = DatabaseService()
    
    private let container: NSPersistentContainer
    private var context: NSManagedObjectContext {
        container.viewContext
    }
    
    init(modelName: String = "MyApp") {
        self.container = NSPersistentContainer(name: modelName)
        
        // Configure container
        container.loadPersistentStores { _, error in
            if let error = error as NSError? {
                fatalError("Core Data store load error: \(error), \(error.userInfo)")
            }
        }
        
        context.automaticallyMergesChangesFromParent = true
    }
    
    func save(entity: NSManagedObject) throws {
        context.insert(entity)
        try save()
    }
    
    func delete(entity: NSManagedObject) throws {
        context.delete(entity)
        try save()
    }
    
    func fetch<T: NSManagedObject>(_ type: T.Type, predicate: NSPredicate? = nil) throws -> [T] {
        let request = NSFetchRequest<T>(entityName: String(describing: type))
        request.predicate = predicate
        return try context.fetch(request)
    }
    
    func count<T: NSManagedObject>(_ type: T.Type, predicate: NSPredicate? = nil) throws -> Int {
        let request = NSFetchRequest<T>(entityName: String(describing: type))
        request.predicate = predicate
        return try context.count(for: request)
    }
    
    func update(entity: NSManagedObject) throws {
        try save()
    }
    
    private func save() throws {
        if context.hasChanges {
            try context.save()
        }
    }
}

/// Lightweight SQLite wrapper for high-performance queries
final class PersistenceService: Sendable {
    static let shared = PersistenceService()
    
    private let fileURL: URL
    
    init(filename: String = "app.db") {
        let paths = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)
        self.fileURL = paths[0].appendingPathComponent(filename)
    }
    
    func saveData(_ data: Data, key: String) throws {
        let filePath = fileURL.appendingPathComponent(key)
        try data.write(to: filePath)
    }
    
    func loadData(key: String) throws -> Data {
        let filePath = fileURL.appendingPathComponent(key)
        return try Data(contentsOf: filePath)
    }
    
    func deleteData(key: String) throws {
        let filePath = fileURL.appendingPathComponent(key)
        try FileManager.default.removeItem(at: filePath)
    }
    
    func clearAll() throws {
        try FileManager.default.removeItem(at: fileURL)
    }
}
