//
//  FetchedPokemon.swift
//  Dex
//
//  Created by Omar Bustanji on 30/12/2025.
//

import Foundation

struct FetchedPokemon: Decodable {
    let name: String
    let id: Int16
    let types: [String]
    let hp: Int16
    let attack: Int16
    let defense: Int16
    let specialAttack: Int16
    let specialDefense: Int16
    let speed: Int16
    let spriteURL: URL
    let shinyURL: URL
    
    enum CodingKeys: CodingKey {
        case name
        case id
        case types
        case stats
        case sprites
        
        enum TypeDictionaryKeys: CodingKey  {
            case  type
            
            enum TypeKeys: CodingKey {
                case name
            }
        }
        enum StatDicitonaryKeys: CodingKey {
            case baseStat
        }
        enum SpriteKeys: String, CodingKey{
            case spriteURL = "frontDefault"
            case shinyURL = "frontShiny"
        }
    }
    init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        name = try container.decode(String.self, forKey: .name)
        id = try container.decode(Int16.self, forKey: .id)
        var decodedTypes: [String] = []
        var typesContainer = try container.nestedUnkeyedContainer(forKey: .types )
        while !typesContainer.isAtEnd {
            let typesDictionaryContainer = try typesContainer.nestedContainer(keyedBy: CodingKeys.TypeDictionaryKeys.self)
            let typentainer = try typesDictionaryContainer.nestedContainer(keyedBy: CodingKeys.TypeDictionaryKeys.TypeKeys.self, forKey: .type)
            let type = try typentainer.decode(String.self, forKey: .name)
            decodedTypes.append(type)
        }
        if decodedTypes.count == 2 && decodedTypes[0] == "normal"{
            decodedTypes.swapAt(0, 1)
        }
        types = decodedTypes
        
        var decodedStats :  [Int16] = []
        var statsContaier = try container.nestedUnkeyedContainer(forKey: .stats)
        while !statsContaier.isAtEnd {
            let statDictionaryContainer = try statsContaier.nestedContainer(keyedBy: CodingKeys.StatDicitonaryKeys.self)
            let baseStat = try statDictionaryContainer.decode(Int16.self, forKey: .baseStat)
            decodedStats.append(baseStat)
        }
        hp = decodedStats[0]
        attack = decodedStats[1]
        defense = decodedStats[2]
        specialAttack = decodedStats[3]
        specialDefense = decodedStats[4]
        speed = decodedStats[5]
        let spriteContainer = try container.nestedContainer(keyedBy: CodingKeys.SpriteKeys.self, forKey: .sprites)
        shinyURL = try spriteContainer.decode(URL.self, forKey: .shinyURL)
        spriteURL = try spriteContainer.decode(URL.self, forKey: .spriteURL)
    }
}
