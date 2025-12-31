//
//  FetchService.swift
//  Dex
//
//  Created by Omar Bustanji on 31/12/2025.
//
import Foundation

struct FetchService {
    enum FetchError: Error {
        case badResponse
    }
    private let baseURL = URL(string: "https://pokeapi.co/api/v2/pokemon")!
    
    func fetchPokemon (_ id: Int) async throws -> FetchedPokemon {
        let url = baseURL.appendingPathComponent("\(id)")
        let (data, response) = try await URLSession.shared.data(from: url)
        
        guard let response = response as? HTTPURLResponse, response.statusCode == 200 else {
            throw FetchError.badResponse
        }
        let decoder = JSONDecoder()
        decoder.keyDecodingStrategy = .convertFromSnakeCase
        let pokemon = try decoder .decode(FetchedPokemon.self, from: data)
        print ("omar: \(pokemon)")
        return pokemon
    }
}

