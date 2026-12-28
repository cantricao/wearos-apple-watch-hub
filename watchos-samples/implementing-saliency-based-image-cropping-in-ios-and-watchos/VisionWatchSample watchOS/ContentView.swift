/*
See the LICENSE.txt file for this sample's licensing information.

Abstract:
The watchOS root view showing a navigable list of animal names.
*/

import SwiftUI

/// The root view of the watchOS app. Displays the animal catalog as a compact list of names.
struct ContentView: View {
    var body: some View {
        NavigationStack {
            List(Animal.catalog) { animal in
                NavigationLink(destination: AnimalDetailView(animal: animal)) {
                    Text(animal.commonName)
                        .font(.headline)
                }
            }
            .navigationTitle("Nature Guide")
        }
    }
}
