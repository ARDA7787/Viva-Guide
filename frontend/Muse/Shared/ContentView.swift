import SwiftUI
import MapKit

struct ContentView: View {
    @StateObject private var viewModel = ContentViewModel()
    @State private var selectedSite: Site?
    @State private var showCamera = false

    var body: some View {
        NavigationView {
            Group {
                if viewModel.authorizationStatus == .authorizedWhenInUse || viewModel.authorizationStatus == .authorizedAlways {
                    ZStack {
                        MapView(
                            userLocation: viewModel.userLocation,
                            sites: viewModel.sites,
                            selectedSite: $selectedSite
                        )
                        .edgesIgnoringSafeArea(.all)
                        
                        VStack {
                            Spacer()
                            HStack {
                                Spacer()
                                Button(action: {
                                    self.showCamera = true
                                }) {
                                    Image(systemName: "camera.fill")
                                        .font(.largeTitle)
                                        .padding()
                                        .background(Color.black.opacity(0.75))
                                        .foregroundColor(.white)
                                        .clipShape(Circle())
                                }
                                .padding()
                            }
                        }

                        if let site = selectedSite {
                            NavigationLink(destination: SiteDetailView(site: site), isActive: .constant(true)) {
                                EmptyView()
                            }
                        }
                    }
                    .navigationTitle("Heritage Sites")
                    .navigationBarHidden(true)
                } else {
                    VStack {
                        Text("Welcome to Muse!")
                            .font(.largeTitle)
                        Text("Please enable location services to discover heritage sites near you.")
                            .font(.subheadline)
                            .multilineTextAlignment(.center)
                            .padding()
                        Button("Enable Location", action: viewModel.requestLocationPermission)
                            .padding()
                            .background(Color.blue)
                            .foregroundColor(.white)
                            .cornerRadius(10)
                    }
                    .navigationTitle("Welcome")
                }
            }
            .onAppear(perform: viewModel.requestLocationPermission)
            .fullScreenCover(isPresented: $showCamera) {
                CameraView(isPresented: $showCamera)
            }
        }
    }
}

struct MapView: View {
    var userLocation: CLLocation?
    var sites: [Site]
    @Binding var selectedSite: Site?

    @State private var region: MKCoordinateRegion

    init(userLocation: CLLocation?, sites: [Site], selectedSite: Binding<Site?>) {
        self.userLocation = userLocation
        self.sites = sites
        self._selectedSite = selectedSite
        
        let initialCoordinate = userLocation?.coordinate ?? CLLocationCoordinate2D(latitude: 40.7128, longitude: -74.0060) // Default to NYC
        _region = State(initialValue: MKCoordinateRegion(center: initialCoordinate, span: MKCoordinateSpan(latitudeDelta: 0.1, longitudeDelta: 0.1)))
    }

    var body: some View {
        Map(coordinateRegion: $region, showsUserLocation: true, annotationItems: sites) { site in
            MapAnnotation(coordinate: CLLocationCoordinate2D(latitude: site.latitude, longitude: site.longitude)) {
                Button(action: {
                    self.selectedSite = site
                }) {
                    VStack {
                        Image(systemName: "mappin.circle.fill")
                            .font(.title)
                            .foregroundColor(.red)
                        Text(site.name)
                            .font(.caption)
                            .fixedSize(horizontal: true, vertical: false)
                    }
                }
            }
        }
        .onChange(of: userLocation) { newLocation in
            if let newLocation = newLocation {
                region.center = newLocation.coordinate
            }
        }
    }
}

struct ContentView_Previews: PreviewProvider {
    static var previews: some View {
        ContentView()
    }
}
