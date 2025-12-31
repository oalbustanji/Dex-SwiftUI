//
//  Persistence.swift
//  Dex
//
//  Created by Omar Bustanji on 30/12/2025.
//

import CoreData

struct PersistenceController {
    static let shared = PersistenceController()
    
    static var previewPokemon: Pokemon{
        let context = PersistenceController.preview.container.viewContext
        let fetchRequest: NSFetchRequest<Pokemon> = Pokemon.fetchRequest()
        fetchRequest.fetchLimit = 1
        let result: [Pokemon] = try! context.fetch(fetchRequest)
        return result.first!
    }

    @MainActor
    static let preview: PersistenceController = {
        let result = PersistenceController(inMemory: true)
        let viewContext = result.container.viewContext
        let newPokemon = Pokemon(context: viewContext)
        newPokemon.id = 2 
        newPokemon.name = "ivysaur"
        newPokemon.attack = 30
        newPokemon.defense = 30
        newPokemon.hp = 60
        newPokemon.specialAttack = 30
        newPokemon.specialDefense = 30
        newPokemon.speed = 30
        newPokemon.shinyURL = URL(string: "https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/shiny/2.png")
        newPokemon.spriteURL = URL(string: "https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/2.png")
        newPokemon.types = ["grass", "poison"]
        do {
            try viewContext.save()
        } catch {
            let nsError = error as NSError
            fatalError("Unresolved error \(nsError), \(nsError.userInfo)")
        }
        return result
    }()

    let container: NSPersistentContainer

    init(inMemory: Bool = false) {
        container = NSPersistentContainer(name: "Dex")
        if inMemory {
            container.persistentStoreDescriptions.first!.url = URL(fileURLWithPath: "/dev/null")
        }else {
            container.persistentStoreDescriptions.first!.url = FileManager.default.containerURL(forSecurityApplicationGroupIdentifier: "group.com.omar.DexGroup")!.appending(path: "Dex.sqlite")
        }
        container.loadPersistentStores(completionHandler: { (storeDescription, error) in
            if let error = error as NSError? {
                print(error)
            }
        })
        // this line keep the already exist entity on the data base when add more objects
        container.viewContext.mergePolicy = NSMergePolicy.mergeByPropertyStoreTrump
        
        container.viewContext.automaticallyMergesChangesFromParent = true
    }
}
