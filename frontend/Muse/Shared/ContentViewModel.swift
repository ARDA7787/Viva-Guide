import Foundation
import CoreLocation
import Combine

class ContentViewModel: ObservableObject {
    @Published var sites: [Site] = []
    @Published var userLocation: CLLocation?
    @Published var authorizationStatus: CLAuthorizationStatus

    private let locationManager = LocationManager()
    private var cancellables = Set<AnyCancellable>()

    init() {
        self.authorizationStatus = locationManager.authorizationStatus
        
        locationManager.$location
            .receive(on: RunLoop.main)
            .sink { [weak self] location in
                guard let self = self, let location = location else { return }
                self.userLocation = location
                self.fetchSites(for: location)
            }
            .store(in: &cancellables)
        
        locationManager.$authorizationStatus
            .receive(on: RunLoop.main)
            .sink { [weak self] status in
                self?.authorizationStatus = status
            }
            .store(in: &cancellables)
    }

    func requestLocationPermission() {
        locationManager.requestLocationPermission()
    }

    private func fetchSites(for location: CLLocation) {
        APIService.shared.fetchSites(
            latitude: location.coordinate.latitude,
            longitude: location.coordinate.longitude,
            radius: 10.0 // 10km radius
        ) { [weak self] result in
            DispatchQueue.main.async {
                switch result {
                case .success(let sites):
                    self?.sites = sites
                case .failure(let error):
                    print("Error fetching sites: \(error.localizedDescription)")
                }
            }
        }
    }
} 