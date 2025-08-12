//
//  MapView.swift
//  ChillNYC
//
//  Created by Chill NYC Team on 8/6/25.
//

import SwiftUI
import MapKit
import CoreLocation

struct MapView: View {
    @EnvironmentObject var locationService: LocationService
    @State private var region = MKCoordinateRegion(
        center: CLLocationCoordinate2D(latitude: 40.7589, longitude: -73.9851), // Times Square
        span: MKCoordinateSpan(latitudeDelta: 0.01, longitudeDelta: 0.01)
    )
    @State private var selectedAttraction: Attraction?
    @State private var showingAttractionDetail = false
    
    var body: some View {
        NavigationView {
            ZStack {
                // Map View
                Map(coordinateRegion: $region, 
                    interactionModes: .all,
                    showsUserLocation: true,
                    userTrackingMode: .constant(.none),
                    annotationItems: locationService.nearbyAttractions) { attraction in
                    MapAnnotation(coordinate: attraction.coordinate) {
                        AttractionAnnotationView(attraction: attraction) {
                            selectedAttraction = attraction
                            showingAttractionDetail = true
                        }
                    }
                }
                .ignoresSafeArea()
                .onAppear {
                    updateRegionToUserLocation()
                }
                .onChange(of: locationService.currentLocation) { _, newLocation in
                    if let location = newLocation {
                        updateRegion(to: location)
                    }
                }
                
                // Floating UI Elements
                VStack {
                    // Top Controls
                    HStack {
                        Spacer()
                        
                        // User Location Button
                        Button(action: centerOnUserLocation) {
                            Image(systemName: "location.fill")
                                .font(.title2)
                                .foregroundColor(.chillPrimary)
                                .frame(width: 44, height: 44)
                                .background(Color.chillBackground)
                                .clipShape(Circle())
                                .shadow(color: .black.opacity(0.1), radius: 4, x: 0, y: 2)
                        }
                        .padding(.trailing, ChillSpacing.md)
                    }
                    .padding(.top, ChillSpacing.md)
                    
                    Spacer()
                    
                    // Bottom Info Panel
                    if !locationService.nearbyAttractions.isEmpty {
                        AttractionCarouselView(attractions: locationService.nearbyAttractions) { attraction in
                            selectedAttraction = attraction
                            showingAttractionDetail = true
                        }
                        .padding(.bottom, ChillSpacing.md)
                    }
                }
            }
            .navigationTitle("Explore NYC")
            .navigationBarTitleDisplayMode(.inline)
            .sheet(item: $selectedAttraction) { attraction in
                AttractionDetailView(attraction: attraction)
            }
            .onReceive(NotificationCenter.default.publisher(for: .attractionDiscovered)) { notification in
                if let attraction = notification.object as? Attraction {
                    handleAttractionDiscovery(attraction)
                }
            }
        }
    }
    
    // MARK: - Private Methods
    
    private func updateRegionToUserLocation() {
        if let location = locationService.currentLocation {
            updateRegion(to: location)
        }
    }
    
    private func updateRegion(to location: CLLocation) {
        withAnimation(.easeInOut(duration: 1.0)) {
            region = MKCoordinateRegion(
                center: location.coordinate,
                span: MKCoordinateSpan(latitudeDelta: 0.01, longitudeDelta: 0.01)
            )
        }
    }
    
    private func centerOnUserLocation() {
        guard let location = locationService.currentLocation else { return }
        
        // Haptic feedback
        let impactFeedback = UIImpactFeedbackGenerator(style: .light)
        impactFeedback.impactOccurred()
        
        updateRegion(to: location)
    }
    
    private func handleAttractionDiscovery(_ attraction: Attraction) {
        // Animate to discovered attraction
        withAnimation(.spring()) {
            region = MKCoordinateRegion(
                center: attraction.coordinate,
                span: MKCoordinateSpan(latitudeDelta: 0.005, longitudeDelta: 0.005)
            )
        }
        
        // Show discovery notification
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
            selectedAttraction = attraction
            showingAttractionDetail = true
        }
    }
}

// MARK: - Attraction Annotation View
struct AttractionAnnotationView: View {
    let attraction: Attraction
    let onTap: () -> Void
    @State private var isAnimating = false
    
    var body: some View {
        Button(action: onTap) {
            ZStack {
                // Background circle
                Circle()
                    .fill(Color.chillPrimary)
                    .frame(width: 44, height: 44)
                    .scaleEffect(isAnimating ? 1.2 : 1.0)
                    .opacity(isAnimating ? 0.3 : 0.8)
                
                // Icon
                Image(systemName: attraction.category.iconName)
                    .font(.title2)
                    .foregroundColor(.white)
                    .scaleEffect(isAnimating ? 1.1 : 1.0)
            }
        }
        .onAppear {
            startPulseAnimation()
        }
        .chillAccessibility(
            label: "\(attraction.name), \(attraction.category.displayName)",
            hint: "Double tap to view details"
        )
    }
    
    private func startPulseAnimation() {
        withAnimation(.easeInOut(duration: 2.0).repeatForever(autoreverses: true)) {
            isAnimating = true
        }
    }
}

// MARK: - Attraction Carousel View
struct AttractionCarouselView: View {
    let attractions: [Attraction]
    let onAttractionTap: (Attraction) -> Void
    
    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: ChillSpacing.md) {
                ForEach(attractions.prefix(10)) { attraction in
                    AttractionCardView(attraction: attraction) {
                        onAttractionTap(attraction)
                    }
                }
            }
            .padding(.horizontal, ChillSpacing.md)
        }
        .frame(height: 120)
    }
}

// MARK: - Attraction Card View
struct AttractionCardView: View {
    let attraction: Attraction
    let onTap: () -> Void
    
    var body: some View {
        Button(action: onTap) {
            HStack(spacing: ChillSpacing.sm) {
                // Category Icon
                Image(systemName: attraction.category.iconName)
                    .font(.title2)
                    .foregroundColor(.chillPrimary)
                    .frame(width: 32, height: 32)
                
                VStack(alignment: .leading, spacing: 4) {
                    Text(attraction.name)
                        .font(.chillCallout)
                        .fontWeight(.medium)
                        .foregroundColor(.chillTextPrimary)
                        .lineLimit(1)
                    
                    Text(attraction.formattedDistance(userLocation: locationService.currentLocation))
                        .font(.chillCaption)
                        .foregroundColor(.chillTextSecondary)
                    
                    Text(attraction.priceRange.displayName)
                        .font(.chillCaption2)
                        .foregroundColor(.chillOrange)
                }
                
                Spacer()
            }
            .padding(ChillSpacing.sm)
            .frame(width: 200, height: 80)
            .background(Color.chillBackground)
            .cornerRadius(ChillRadius.md)
            .shadow(color: .black.opacity(0.1), radius: 4, x: 0, y: 2)
        }
        .buttonStyle(PlainButtonStyle())
    }
}

#Preview {
    MapView()
        .environmentObject(LocationService())
}
