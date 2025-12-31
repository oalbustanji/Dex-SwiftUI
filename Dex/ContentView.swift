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
                        AsyncImage(url: pokemon.sprite) { image in
                            image
                                .resizable()
                                .scaledToFit()
                        }placeholder: {
                            ProgressView()
                        }
                        .frame(width: 100, height: 100)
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
                }
                
            }
            .navigationDestination(for: Pokemon.self, destination: { pokemon in
                Text(pokemon.name ?? "no name")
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
                    Button ("Add Item", systemImage: "plus"){
                        getPokemon()
                    }
                }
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
                    newPokemon.shiny = fetchedPokemon.shiny
                    newPokemon.sprite = fetchedPokemon.sprite
                    newPokemon.types = fetchedPokemon.types
                    if newPokemon.id % 2 == 0 {
                        newPokemon.favorite = true
                    }
                    try viewContext.save()
                } catch {
                    print("Failed to fetch or save Pokemon: \(error)")
                }
            }
                
                
                
          
        }
    }
}



#Preview {
    ContentView().environment(\.managedObjectContext, PersistenceController.preview.container.viewContext)
}

