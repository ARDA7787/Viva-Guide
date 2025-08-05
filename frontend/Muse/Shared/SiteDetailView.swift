import SwiftUI
import MapKit

struct SiteDetailView: View {
    let site: Site

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                if let firstImage = site.media.first(where: { $0.type == "image" }), let url = URL(string: firstImage.url) {
                    AsyncImage(url: url) { image in
                        image.resizable()
                    } placeholder: {
                        ProgressView()
                    }
                    .aspectRatio(contentMode: .fit)
                    .frame(height: 250)
                }

                Text(site.name)
                    .font(.largeTitle)
                    .fontWeight(.bold)

                Text(site.description)
                    .font(.body)

                Divider()

                Text("History")
                    .font(.title2)
                    .fontWeight(.semibold)

                Text(site.history)
                    .font(.body)
            }
            .padding()
        }
        .navigationTitle(site.name)
        .navigationBarTitleDisplayMode(.inline)
    }
} 