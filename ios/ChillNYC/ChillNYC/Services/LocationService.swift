//
//  LocationService.swift
//  ChillNYC
//
//  Created by Chill NYC Team on 8/6/25.
//

import Foundation
import CoreLocation
import Combine
import MapKit

@MainActor
class LocationService: NSObject, ObservableObject {
    @Published var currentLocation: CLLocation?
    @Published var authorizationStatus: CLAuthorizationStatus = .notDetermined
    @Published var isLocationEnabled = false
    @Published var nearbyAttractions: [Attraction] = []
    @Published var locationError: LocationError?
    
    private let locationManager = CLLocationManager()
    private var cancellables = Set<AnyCancellable>()
    private let attractionService = AttractionService()
    private var geofenceRegions: Set<CLCircularRegion> = []
    
    // Battery optimization settings
    private let significantLocationChangeThreshold: CLLocationDistance = 100 // meters
    private var lastSignificantLocation: CLLocation?
    
    enum LocationError: LocalizedError {
        case denied
        case restricted
        case unavailable
        case timeout
        
        var errorDescription: String? {
            switch self {
            case .denied:
                return "Location access denied. Please enable location services in Settings."
            case .restricted:
                return "Location services are restricted on this device."
            case .unavailable:
                return "Location services are currently unavailable."
            case .timeout:
                return "Location request timed out. Please try again."
            }
        }
    }
    
    override init() {
        super.init()
        setupLocationManager()
    }
    
    // MARK: - Public Methods
    
    func requestLocationPermission() {
        switch authorizationStatus {
        case .notDetermined:
            locationManager.requestWhenInUseAuthorization()
        case .denied, .restricted:
            locationError = authorizationStatus == .denied ? .denied : .restricted
        case .authorizedWhenInUse, .authorizedAlways:
            startLocationUpdates()
        @unknown default:
            break
        }
    }
    
    func startLocationUpdates() {
        guard authorizationStatus == .authorizedWhenInUse || authorizationStatus == .authorizedAlways else {
            return
        }
        
        locationManager.startUpdatingLocation()
        locationManager.startMonitoringSignificantLocationChanges()
        isLocationEnabled = true
    }
    
    func stopLocationUpdates() {
        locationManager.stopUpdatingLocation()
        locationManager.stopMonitoringSignificantLocationChanges()
        isLocationEnabled = false
    }
    
    func searchNearbyAttractions(radius: CLLocationDistance = 1000) {
        guard let location = currentLocation else { return }
        
        Task {
            do {
                let attractions = try await attractionService.fetchNearbyAttractions(
                    location: location,
                    radius: radius
                )
                
                await MainActor.run {
                    self.nearbyAttractions = attractions
                    self.setupGeofencesForAttractions(attractions)
                }
            } catch {
                print("Failed to fetch nearby attractions: \(error)")
            }
        }
    }
    
    // MARK: - Private Methods
    
    private func setupLocationManager() {
        locationManager.delegate = self
        locationManager.desiredAccuracy = kCLLocationAccuracyBest
        locationManager.distanceFilter = 10 // Update every 10 meters
        
        // Battery optimization
        locationManager.pausesLocationUpdatesAutomatically = true
        locationManager.activityType = .fitness // Appropriate for walking tourists
        
        authorizationStatus = locationManager.authorizationStatus
    }
    
    private func setupGeofencesForAttractions(_ attractions: [Attraction]) {
        // Clear existing geofences
        for region in geofenceRegions {
            locationManager.stopMonitoring(for: region)
        }
        geofenceRegions.removeAll()
        
        // Create new geofences for nearby attractions
        for attraction in attractions.prefix(20) { // Limit to 20 geofences (iOS limit)
            let region = CLCircularRegion(
                center: attraction.coordinate,
                radius: 50, // 50 meter radius
                identifier: attraction.id.uuidString
            )
            region.notifyOnEntry = true
            region.notifyOnExit = false
            
            locationManager.startMonitoring(for: region)
            geofenceRegions.insert(region)
        }
    }
    
    private func isSignificantLocationChange(_ newLocation: CLLocation) -> Bool {
        guard let lastLocation = lastSignificantLocation else {
            lastSignificantLocation = newLocation
            return true
        }
        
        let distance = newLocation.distance(from: lastLocation)
        if distance >= significantLocationChangeThreshold {
            lastSignificantLocation = newLocation
            return true
        }
        
        return false
    }
    
    private func handleLocationUpdate(_ location: CLLocation) {
        currentLocation = location
        locationError = nil
        
        // Only search for new attractions on significant location changes
        if isSignificantLocationChange(location) {
            searchNearbyAttractions()
        }
    }
}

// MARK: - CLLocationManagerDelegate
extension LocationService: CLLocationManagerDelegate {
    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        guard let location = locations.last else { return }
        
        // Filter out old or inaccurate locations
        let age = abs(location.timestamp.timeIntervalSinceNow)
        if age > 5.0 || location.horizontalAccuracy > 100 {
            return
        }
        
        handleLocationUpdate(location)
    }
    
    func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) {
        if let clError = error as? CLError {
            switch clError.code {
            case .denied:
                locationError = .denied
            case .locationUnknown:
                locationError = .unavailable
            case .network:
                locationError = .timeout
            default:
                locationError = .unavailable
            }
        }
    }
    
    func locationManager(_ manager: CLLocationManager, didChangeAuthorization status: CLAuthorizationStatus) {
        authorizationStatus = status
        
        switch status {
        case .authorizedWhenInUse, .authorizedAlways:
            startLocationUpdates()
        case .denied, .restricted:
            stopLocationUpdates()
            locationError = status == .denied ? .denied : .restricted
        case .notDetermined:
            break
        @unknown default:
            break
        }
    }
    
    func locationManager(_ manager: CLLocationManager, didEnterRegion region: CLRegion) {
        // Handle geofence entry - trigger attraction discovery
        if let circularRegion = region as? CLCircularRegion {
            // Find the attraction that corresponds to this geofence
            if let attraction = nearbyAttractions.first(where: { $0.id.uuidString == region.identifier }) {
                // Trigger haptic feedback and notification
                triggerAttractionDiscovery(attraction)
            }
        }
    }
    
    private func triggerAttractionDiscovery(_ attraction: Attraction) {
        // Trigger haptic feedback
        let impactFeedback = UIImpactFeedbackGenerator(style: .medium)
        impactFeedback.impactOccurred()
        
        // Post notification for UI to handle
        NotificationCenter.default.post(
            name: .attractionDiscovered,
            object: attraction
        )
    }
}

// MARK: - Notification Names
extension Notification.Name {
    static let attractionDiscovered = Notification.Name("attractionDiscovered")
}
