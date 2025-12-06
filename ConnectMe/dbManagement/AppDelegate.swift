//
//  AppDelegate.swift
//  ConnectMe
//
//  Created by Sarubala on 01/02/24.
//

import UIKit
import CoreData

@main
class AppDelegate: UIResponder, UIApplicationDelegate {

    func application(_ application: UIApplication, didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
        // Override point for customization after application launch.
        return true
    }

    // MARK: UISceneSession Lifecycle

    func application(_ application: UIApplication, configurationForConnecting connectingSceneSession: UISceneSession, options: UIScene.ConnectionOptions) -> UISceneConfiguration {
        // Called when a new scene session is being created.
        // Use this method to select a configuration to create the new scene with.
        return UISceneConfiguration(name: "Default Configuration", sessionRole: connectingSceneSession.role)
    }

    func application(_ application: UIApplication, didDiscardSceneSessions sceneSessions: Set<UISceneSession>) {
        // Called when the user discards a scene session.
        // If any sessions were discarded while the application was not running, this will be called shortly after application:didFinishLaunchingWithOptions.
        // Use this method to release any resources that were specific to the discarded scenes, as they will not return.
    }

    // MARK: - Core Data stack

    lazy var persistentContainer: NSPersistentContainer = {
        let container = NSPersistentContainer(name: "ContactsDataModel")
        container.loadPersistentStores(completionHandler: { (storeDescription, error) in
            if let error = error as NSError? {
                fatalError("Unresolved error \(error), \(error.userInfo)")
            }
        })
        return container
    }()

    // MARK: - Core Data Saving support

    func saveData () {
        let context = persistentContainer.viewContext
        if context.hasChanges {
            do {
                try context.save()
            } catch {
                let nserror = error as NSError
                fatalError("Unresolved error \(nserror), \(nserror.userInfo)")
            }
        }
    }
    
    func deleteEntity(_ object: NSManagedObject) {
        object.managedObjectContext?.delete(object)
    }
    
    func fetchContacts() -> [Contacts]{
        let request = NSFetchRequest<Contacts>(entityName: "Contacts")
        do{
            return try persistentContainer.viewContext.fetch(request)
        }
        catch let error{
            print("error while fetching\(error)")
        }
        return []
    }
    
    func fetchContactById(id:UUID)->Contacts?{
        let request = NSFetchRequest<Contacts>(entityName: "Contacts")
        request.predicate = NSPredicate(
            format: "id == %@",
            argumentArray: [id]
        )
        var object:[Contacts] = []
        do{
            object = try persistentContainer.viewContext.fetch(request)
        }
        catch let error{
            print("error fetching with id \(error)")
        }
        return object.first
    }
    
    func fetchContactByMobile(mobileNumber: String)->Contacts?{
        let request = NSFetchRequest<Contacts>(entityName: "Contacts")
        request.predicate = NSPredicate(
            format: "mobileNumber == %@",
            argumentArray: [mobileNumber]
        )
        var object:[Contacts]=[]
        do{
            object = try persistentContainer.viewContext.fetch(request)
        }
        catch let error{
            print("error fetching with mobilenumber \(error)")
        }
        return object.first
    }
    

}

