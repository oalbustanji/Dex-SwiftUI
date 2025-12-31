//
//  DexWidget.swift
//  DexWidget
//
//  Created by Omar Bustanji on 31/12/2025.
//

import WidgetKit
import SwiftUI
import SwiftData

struct Provider: TimelineProvider {
    var sharedModelContainer: ModelContainer = {
        
        let schema = Schema([
            Pokemon.self
        ])
        
        let config = ModelConfiguration(
            schema: schema,
            isStoredInMemoryOnly: false
        )
        do {
            return try ModelContainer(
                for: schema,
                configurations: [config]
            )
        } catch {
            fatalError("Failed to create ModelContainer: \(error)")
        }
    }()
    func placeholder(in context: Context) -> SimpleEntry {
        SimpleEntry.placeHolder
    }

    func getSnapshot(in context: Context, completion: @escaping (SimpleEntry) -> ()) {
        _ = SimpleEntry.placeHolder
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<Entry>) -> ()) {
        Task { @MainActor in
            var entries: [SimpleEntry] = []
            
            // Generate a timeline consisting of five entries an hour apart, starting from the current date.
            let currentDate = Date()
            if let results = try? sharedModelContainer.mainContext.fetch(FetchDescriptor <Pokemon>()) {
                
                for hourOffset in 0 ..< 5 {
                    let entryDate = Calendar.current.date(byAdding: .second, value: hourOffset, to: currentDate)!
                    let entryPokemon = results.randomElement()!
                    let entry = SimpleEntry(date: entryDate, name: entryPokemon.name, types: entryPokemon.types, sprite: entryPokemon.spriteImage)
                    entries.append(entry)
                }
                
                let timeline = Timeline(entries: entries, policy: .atEnd)
                completion(timeline)
            }else{
                let timeline = Timeline(entries: [SimpleEntry.placeHolder, SimpleEntry.placeHolder2], policy: .atEnd)
                completion(timeline)
            }
        }
    }
 }

struct SimpleEntry: TimelineEntry {
    let date: Date
    let name: String
    let types: [String]
    let sprite: Image
     
    static var placeHolder: SimpleEntry {
        SimpleEntry(date: .now, name: "bulbasaur", types: ["grass","poison"], sprite: Image(.bulbasaur))
    }
    static var placeHolder2: SimpleEntry {
        SimpleEntry(date: .now, name: "mew", types: ["psychic"], sprite: Image(.mew))
    }
}

struct DexWidgetEntryView : View {
    var entry: Provider.Entry
    @Environment(\.widgetFamily) var widgetSize
    
    var pokemonImage: some View {
        entry.sprite.interpolation(.none)
            .resizable()
            .scaledToFit()
            .shadow(color: .black, radius: 6 )
    }
    var typesView: some View {
        ForEach(entry.types, id: \.self) { type in
            Text(type.capitalized)
                .font(.subheadline)
                .fontWeight(.semibold)
                .foregroundStyle(.black)
                .padding(.horizontal, 12)
                .padding(.vertical, 4)
                .background(Color(type.capitalized))
                .clipShape(Capsule())
                .shadow(radius: 3)
                
        }
    }
    var body: some View {
        switch widgetSize {
        case .systemMedium:
            pokemonImage
        case .systemLarge:
            pokemonImage
        default:
            pokemonImage
        }
        
            
            
        
    }
}

struct DexWidget: Widget {
    let kind: String = "DexWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: Provider()) { entry in
            if #available(iOS 17.0, *) {
                DexWidgetEntryView(entry: entry)
                    .containerBackground(Color(entry.types[0].capitalized), for: .widget)
            } else {
                DexWidgetEntryView(entry: entry)
                    .padding()
                    .background()
            }
        }
        .configurationDisplayName("My Widget")
        .description("This is an example widget.")
    }
}

#Preview(as: .systemSmall) {
    DexWidget()
} timeline: {
    SimpleEntry.placeHolder
    SimpleEntry.placeHolder2
}
#Preview(as: .systemMedium) {
    DexWidget()
} timeline: {
    SimpleEntry.placeHolder
    SimpleEntry.placeHolder2
}
#Preview(as: .systemLarge) {
    DexWidget()
} timeline: {
    SimpleEntry.placeHolder
    SimpleEntry.placeHolder2
}
