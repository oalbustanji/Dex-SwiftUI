//
//  Pokemon.swift
//  Dex
//
//  Created by Omar Bustanji on 01/01/2026.
//
//

import Foundation
import SwiftData
import SwiftUI

@Model public class Pokemon: Decodable, Identifiable {
    #Unique<Pokemon>([\.id])
    @Attribute(.unique) public var id: Int
    var name: String
    var types: [String]
    var hp: Int
    var attack: Int
    var defense: Int
    var specialAttack: Int
    var specialDefense: Int
    var speed: Int
    var spriteURL: URL
    var shinyURL: URL
    var sprite: Data?
    var shiny: Data?
    var favorite: Bool = false
    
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

    public required init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        name = try container.decode(String.self, forKey: .name)
        id = try container.decode(Int.self, forKey: .id)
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
        
        var decodedStats :  [Int] = []
        var statsContaier = try container.nestedUnkeyedContainer(forKey: .stats)
        while !statsContaier.isAtEnd {
            let statDictionaryContainer = try statsContaier.nestedContainer(keyedBy: CodingKeys.StatDicitonaryKeys.self)
            let baseStat = try statDictionaryContainer.decode(Int.self, forKey: .baseStat)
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
    var spriteImage: Image {
        if let data = sprite, let uiImage = UIImage(data: data) {
            return Image(uiImage: uiImage)
        }
        return Image(.bulbasaur)
    }
    var shinyImage: Image {
        if let data = shiny, let uiImage = UIImage(data: data) {
            return Image(uiImage: uiImage)
        }
        return Image(.shinybulbasaur)
    }
    var background: ImageResource {
        switch types[0] {
        case "rock", "ground", "steel", "fighting", "ghost", "dark", "psychic":
                .rockgroundsteelfightingghostdarkpsychic
        case "fire", "dragon":
                .firedragon
        
        case "flying","bug":
                .flyingbug
        case "ice" :
                .ice
        case "water":
                .water
        default:
                .normalgrasselectricpoisonfairy
        }
    }
    var typeColor: Color {
        Color(types[0].capitalized)
    }
    var stats: [Stat] {
        [
            Stat(id: 1, name: "HP", value: hp),
            Stat(id: 2, name: "Attack", value: attack ),
            Stat(id: 3, name: "Defense", value: defense),
            Stat(id: 4, name: "Special Attack", value: specialAttack),
            Stat(id: 5, name: "Special Defense", value: specialDefense),
            Stat(id: 6, name: "Speed", value: speed)
           
        ]
        
    }
    var highestStat: Stat {
        stats.max(by: { $0.value < $1.value })!
    }
    struct Stat: Identifiable {
        let id: Int
        let name: String
        let value: Int
    }
}
