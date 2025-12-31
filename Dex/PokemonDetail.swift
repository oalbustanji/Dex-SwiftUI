//
//  PokemonDetail.swift
//  Dex
//
//  Created by Omar Bustanji on 31/12/2025.
//

import SwiftUI
import CoreData

struct PokemonDetail: View {
    @Environment(\.managedObjectContext) private var viewContext
    @EnvironmentObject private var pokemon: Pokemon
    @State var showShiny = false
    var body: some View {
        ScrollView {
            ZStack {
                Image(pokemon.background)
                    .resizable()
                    .scaledToFit()
                    .shadow(color: .black, radius:6)
                if pokemon.shiny == nil || pokemon.sprite == nil {
                    AsyncImage(url: showShiny ? pokemon.shinyURL : pokemon.spriteURL ) { image in
                        image
                            .interpolation(.none)
                            .resizable()
                            .scaledToFit()
                            .padding(.top, 50)
                            .shadow(color: .black, radius: 6)
                        
                    } placeholder: {
                        ProgressView()
                    }
                }else{
                    (showShiny ? pokemon.shinyImage : pokemon.spriteImage)
                        .interpolation( .none)
                        .resizable()
                        .scaledToFit()
                        .padding(.top, 50)
                        .shadow(color: .black,radius: 6)
                }
            }
            HStack {
                ForEach(pokemon.types!, id: \.self) { type in
                    Text(type.capitalized)
                        .font(.title2)
                        .fontWeight(.semibold)
                        .foregroundStyle(.black)
                        .shadow(color: .white, radius: 1)
                        .padding(.horizontal)
                        .padding(.vertical, 7 )
                        .background(Color(type.capitalized))
                        .clipShape(.capsule)
                }
                Spacer()
                Button {
                    pokemon.favorite.toggle()
                    do {
                        try viewContext.save()
                    } catch {
                        print(error)
                    }
                } label: {
                    Image(systemName: pokemon.favorite ? "star.fill" : "star")
                        .tint(.yellow)
                        .font(.largeTitle)
                }
            }
            .padding()
            Text("Stats")
                .font(.title)
                .padding(.bottom, -16)
            Stats(pokemon: pokemon)
        }
        .navigationTitle(pokemon.name!)
        .toolbar {
            ToolbarItem (placement: .topBarTrailing) {
                Button {
                    showShiny.toggle()
                }label: {
                    Image(systemName: showShiny ? "wand.and.stars" : "wand.and.stars.inverse")
                        .tint(showShiny ? .yellow : .primary)
                }
            }
        }
    }
}

#Preview {
    NavigationStack{
        PokemonDetail()
            .environmentObject(PersistenceController.previewPokemon)
    }
}
