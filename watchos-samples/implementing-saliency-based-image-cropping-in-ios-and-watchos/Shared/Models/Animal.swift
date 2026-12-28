/*
See the LICENSE.txt file for this sample's licensing information.

Abstract:
The model type for an animal entry and the static catalog of all featured animals.
*/

import Foundation

/// A single animal entry in the nature guide catalog.
struct Animal: Identifiable {
    /// A stable unique identifier for use in SwiftUI lists. Backed by `imageName`,
    /// which is unique per animal and stable across process launches.
    var id: String { imageName }
    /// The animal's common English name (e.g., "Bobcat").
    let commonName: LocalizedStringResource
    /// The animal's binomial scientific name (e.g., "Lynx rufus").
    let scientificName: String
    /// A brief description of the habitats where this animal is typically found.
    let habitat: LocalizedStringResource
    /// A multi-sentence natural-history description of the animal.
    let description: LocalizedStringResource
    /// The asset catalog key for the animal's photo.
    let imageName: String
    /// A localized accessibility label for the animal's photo.
    let photoAccessibilityLabel: LocalizedStringResource

    init(
        commonName: LocalizedStringResource,
        scientificName: String,
        habitat: LocalizedStringResource,
        description: LocalizedStringResource,
        imageName: String
    ) {
        self.commonName = commonName
        self.scientificName = scientificName
        self.habitat = habitat
        self.description = description
        self.imageName = imageName
        self.photoAccessibilityLabel = "Photo of \(commonName)"
    }
}

extension Animal {
    /// The complete catalog of animals featured in the app.
    static let catalog: [Animal] = [
        Animal(
            commonName: "Bobcat",
            scientificName: "Lynx rufus",
            habitat: "Forests, deserts, suburban edges",
            description: "The bobcat is a stealthy predator found from southern Canada to Mexico. Its tufted ears and short bobbed tail make it easy to recognize, and this adaptable cat thrives in a variety of habitats from dense forests to arid deserts. It's mostly nocturnal and hunts rabbits, rodents, and birds with remarkable patience, often stalking prey for long periods before pouncing. Despite their secretive nature, bobcat populations are stable even as urban areas expand into their territory.",
            imageName: "animals-bobcat-golden-hour"
        ),
        Animal(
            commonName: "Brown Bear",
            scientificName: "Ursus arctos",
            habitat: "Forests, tundra, mountain meadows",
            description: "One of the most iconic and powerful land mammals in the Northern Hemisphere, the brown bear commands large territories from North America to Europe and Asia. These omnivores are known for their remarkable fishing skills, particularly during salmon runs when bears congregate at rivers to catch jumping fish. Despite their imposing size, with males sometimes weighing over 600 pounds, brown bears are quite agile and excellent swimmers. They spend the summer and fall building fat reserves for winter hibernation, consuming up to 20,000 calories daily.",
            imageName: "animals-brown-bear-with-fish"
        ),
        Animal(
            commonName: "Brown Horse",
            scientificName: "Equus ferus caballus",
            habitat: "Grasslands, beaches, open plains",
            description: "The domesticated horse has been a human companion for over 5,000 years. It's been shaped by selective breeding into hundreds of  breeds suited for work, sport, and companionship. Horses are highly social animals and form strong bonds with their herd and human caretakers. Their expressive eyes and body language communicate a rich inner world. When they have the freedom to roam open spaces, horses often show exuberant play such as galloping and tossing their manes.",
            imageName: "animals-brown-horse-on-beach"
        ),
        Animal(
            commonName: "Eastern Bluebird",
            scientificName: "Sialia sialis",
            habitat: "Open woodlands, meadows, farmland edges",
            description: "The Eastern bluebird with its vivid cerulean plumage and russet breast enchants observers in the spring across eastern North America. These cavity-nesting thrushes declined sharply through the 20th century because of habitat loss and competition from introduced European starlings, but widespread nest-box programs helped them recovered dramatically. Bluebirds are cooperative breeders; older siblings frequently help their parents raise subsequent clutches. They hunt insects by hovering and dropping to the ground, in a hunting style called drop-hunting, which is unique among thrushes.",
            imageName: "animals-eastern-bluebird"
        ),
        Animal(
            commonName: "Hawaiian Rooster",
            scientificName: "Gallus gallus domesticus",
            habitat: "Tropical forests, roadsides, urban areas",
            description: "The feral chickens of Kauai and other Hawaiian islands are cultural icons; they descended from birds brought by Polynesian settlers and released when Hurricane Iniki destroyed many coops in 1992. Free from predators on the islands, these roosters roam with confidence through beaches, parking lots, and jungle trails. Their rich plumage of greens, golds, and crimsons rivals any tropical bird. Their  crowing from dawn until dusk is both beloved and notorious among locals and visitors; they create a uniquely Hawaiian soundtrack.",
            imageName: "animals-hawaiian-rooster"
        ),
        Animal(
            commonName: "Ruby-throated Hummingbird",
            scientificName: "Archilochus colubris",
            habitat: "Gardens, forest edges, meadows with flowers",
            description: "The ruby-throated hummingbird is the sole hummingbird species nesting east of the Mississippi. These tiny birds weigh less than a nickel, but they migrate on a 500-mile nonstop flight across the Gulf of Mexico. Their wings beat 53 times per second, producing the characteristic hum, and their hearts race at 1,200 beats per minute during flight. Hummingbirds have excellent color vision and long-term memory; they return to the same feeders and flowers year after year. The iridescent red throat of the male appears black at certain angles when it flashes in direct sunlight.",
            imageName: "animals-hummingbird-and-flowers"
        ),
        Animal(
            commonName: "Monarch Butterfly",
            scientificName: "Danaus plexippus",
            habitat: "Meadows, prairies, milkweed patches",
            description: "An extraordinary navigator, the monarch butterfly undertakes an annual migration of up to 3,000 miles between its summer breeding areas in North America and its winter home in the Oyamel fir forests of central Mexico. Surprisingly, no individual butterfly makes the round trip; it takes three or four generations to complete the cycle. But, each fall's generation finds the same mountain forest that their great-grandparents left. Monarchs are chemically defended by toxins gathered from milkweed plants; their bold orange and black warning coloration advertises that they are unpalatable.",
            imageName: "animals-monarch-butterfly"
        ),
        Animal(
            commonName: "Red-eyed Tree Frog",
            scientificName: "Agalychnis callidryas",
            habitat: "Tropical rainforests, humid lowlands",
            description: "The red-eyed tree frog is one of the most iconic symbols of tropical biodiversity. Its brilliant coloration is a good example of evolutionary adaptation. By day, these arboreal amphibians sleep on leaf undersides, blending into the foliage. When disturbed, they flash open their red eyes in a display that gives them time to escape a predator. Their sticky toe pads allow them to cling to nearly any surface. Found in the rainforests of Central America, they breed in temporary pools, laying eggs on leaves that hang over water so hatching tadpoles drop directly into the pond below.",
            imageName: "animals-red-eyed-tree-frog"
        )
    ]
}
