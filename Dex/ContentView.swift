//
//  ContentView.swift
//  Dex
//
//  Created by Omar Bustanji on 30/12/2025.
//

import SwiftUI
import SwiftData

struct ContentView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \Pokemon.id, animation: .default) private var pokedex: [Pokemon]

    @State private var searchText = ""
    @State private var filterByFavorite = false
    
    private var dynamicPredicate: Predicate<Pokemon> {
        #Predicate <Pokemon> { pokemon in
            if filterByFavorite && !searchText.isEmpty {
                pokemon.favorite && pokemon.name.localizedStandardContains(searchText)
            } else if filterByFavorite{
                pokemon.favorite
            }else if !searchText.isEmpty {
                pokemon.name.localizedStandardContains(searchText)
            }else{
                true
            }
        }
    }
    private var fetcher = FetchService()
    var body: some View {
        NavigationStack {
            List {
                ForEach((try? pokedex.filter(dynamicPredicate) ) ?? pokedex) { pokemon in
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
                                Text(pokemon.name.capitalized)
                                    .fontWeight(.bold)
                                if pokemon.favorite {
                                    Image(systemName: "star.fill")
                                        .foregroundStyle(.yellow)
                                }
                            }
                            HStack {
                                ForEach(pokemon.types, id: \.self) { type in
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
                                try modelContext.save()
                            } catch {
                                print(error)
                            }
                            
                        }
                        .tint(pokemon.favorite ? .gray : .yellow)
                    }
                }
                
            }
            .navigationDestination(for: Pokemon.self, destination: { pokemon in
                PokemonDetail(pokemon: pokemon)
            })
            .navigationTitle("Pokedex")
            .searchable(text: $searchText, prompt: "Find a Pokemon")
            .autocorrectionDisabled()
            .animation(.default, value: searchText)
            .toolbar {
                ToolbarItem {
                    Button {
                        withAnimation {
                            filterByFavorite.toggle()
                        }
                        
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
                    modelContext.insert(fetchedPokemon)
                    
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
                    pokemon.sprite = try await URLSession.shared.data(from: pokemon.spriteURL).0
                    pokemon.shiny = try await URLSession.shared.data(from: pokemon.shinyURL).0
                    print ("sprite stored: \(pokemon.id) - \(pokemon.name)") 
                    try modelContext.save()
                }
            }catch {
                
            }
        }
    }
}



#Preview {
    ContentView().modelContainer(PersistenceController.preview)
}

