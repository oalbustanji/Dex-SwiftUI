//
//  ContentView.swift
//  Dex
//
//  Created by Omar Bustanji on 30/12/2025.
//

import SwiftUI
import CoreData

struct ContentView: View {
    @Environment(\.managedObjectContext) private var viewContext
    
    @FetchRequest(
        sortDescriptors: [NSSortDescriptor(keyPath: \Pokemon.id, ascending: true)],
        animation: .default)
    private var pokedex: FetchedResults<Pokemon>

    @State private var searchText = ""
    @State private var filterByFavorite = false
    
    private var dynamicPredicate: NSPredicate {
        var predicate: [NSPredicate] = []
        
        if !searchText.isEmpty {
            predicate.append(NSPredicate(format: "name contains[c] %@", searchText))
        }
        if filterByFavorite {
            predicate.append(NSPredicate(format: "favorite == %d", true))
        }
        return NSCompoundPredicate(andPredicateWithSubpredicates: predicate)
        
    }
    private var fetcher = FetchService()
    var body: some View {
        NavigationStack {
            List {
                ForEach(pokedex) { pokemon in
                    NavigationLink (value: pokemon){
                        if pokemon.sprite == nil{
                            AsyncImage(url: pokemon.spriteURL) { image in
                                image
                                    .resizable()
                                    .scaledToFit()
                            }placeholder: {
                                ProgressView()
                            }
                            .frame(width: 100, height: 100)
                        }else{
                            pokemon.spriteImage
                                .resizable()
                                .scaledToFit()
                                .frame(width: 100, height: 100)
                        }
                        VStack {
                            HStack{
                                Text(pokemon.name!.capitalized)
                                    .fontWeight(.bold)
                                if pokemon.favorite {
                                    Image(systemName: "star.fill")
                                        .foregroundStyle(.yellow)
                                }
                            }
                            HStack {
                                ForEach(pokemon.types!, id: \.self) { type in
                                    Text(type.capitalized)
                                        .foregroundStyle(.black)
                                        .font(.subheadline)
                                        .fontWeight(.semibold)
                                        .padding(.horizontal, 12)
                                        .padding(.vertical, 6)
                                        .background( Color(type.capitalized))
                                        .clipShape(.capsule)
                                }
                            }
                        }
                    }
                    .swipeActions (edge: .leading){
                        Button(pokemon.favorite ? "Remove from Favorites" : "Add to Favorites" , systemImage: "star") {
                            pokemon.favorite.toggle()
                            do {
                                try viewContext.save()
                            } catch {
                                print(error)
                            }
                            
                        }
                        .tint(pokemon.favorite ? .gray : .yellow)
                    }
                }
                
            }
            .navigationDestination(for: Pokemon.self, destination: { pokemon in
                PokemonDetail().environmentObject(pokemon)
            })
            .navigationTitle("Pokedex")
            .searchable(text: $searchText, prompt: "Find a Pokemon")
            .autocorrectionDisabled()
            .onChange(of: searchText) { newValue, oldValue in
                pokedex.nsPredicate = dynamicPredicate
            }
            .onChange(of: filterByFavorite, { oldValue, newValue in
                pokedex.nsPredicate = dynamicPredicate
            })
            .toolbar {
               
                ToolbarItem {
                    Button {
                        filterByFavorite.toggle()
                    } label: {
                        Label("", systemImage: filterByFavorite ? "star.fill" : "star")
                    }
                    .tint(.yellow)
                }
                
                
            }
        }
        .task {
            getPokemon()
        }
    }
    func getPokemon()  {
        Task {
            
            for id in 1..<152 {
                do {
                    
                    let fetchedPokemon =  try await fetcher.fetchPokemon(id)
                    let newPokemon = Pokemon(context: viewContext)
                    newPokemon.id = fetchedPokemon.id
                    newPokemon.name = fetchedPokemon.name
                    newPokemon.attack = fetchedPokemon.attack
                    newPokemon.defense = fetchedPokemon.defense
                    newPokemon.hp = fetchedPokemon.hp
                    newPokemon.specialAttack = fetchedPokemon.specialAttack
                    newPokemon.specialDefense = fetchedPokemon.specialDefense
                    newPokemon.speed = fetchedPokemon.speed
                    newPokemon.shinyURL = fetchedPokemon.shinyURL
                    newPokemon.spriteURL = fetchedPokemon.spriteURL
                    newPokemon.types = fetchedPokemon.types
                    try viewContext.save()
                } catch {
                    print("Failed to fetch or save Pokemon: \(error)")
                }
            }
            storeSprites()
        }
    }
    func storeSprites() {
        Task {
            do {
                for pokemon in pokedex {
                    pokemon.sprite = try await URLSession.shared.data(from: pokemon.spriteURL!).0
                    pokemon.shiny = try await URLSession.shared.data(from: pokemon.shinyURL!).0
                    print ("sprite stored: \(pokemon.id) - \(pokemon.name ?? "no name")")
                    try viewContext.save()
                }
            }catch {
                
            }
        }
    }
}



#Preview {
    ContentView().environment(\.managedObjectContext, PersistenceController.preview.container.viewContext)
}

