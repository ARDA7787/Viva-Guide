//
//  AttractionDetailView.swift
//  ChillNYC
//
//  Created by Chill NYC Team on 8/6/25.
//

import SwiftUI
import MapKit

struct AttractionDetailView: View {
    // MARK: - Properties
    let attraction: Attraction
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject var locationService: LocationService
    
    // MARK: - State
    @State private var showingDirections = false
    @State private var isFavorited = false
    @State private var showingFullDescription = false
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    // MARK: - Header Image
                    headerImageSection
                    
                    // MARK: - Content
                    VStack(alignment: .leading, spacing: ChillSpacing.lg) {
                        // Basic Info
                        basicInfoSection
                        
                        // Description
                        descriptionSection
                        
                        // Details
                        detailsSection
                        
                        // Map
                        mapSection
                        
                        // Action Buttons
                        actionButtonsSection
                    }
                    .padding(ChillSpacing.md)
                }
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Close") {
                        dismiss()
                    }
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: {
                        isFavorited.toggle()
                        // TODO: Save to favorites
                    }) {
                        Image(systemName: isFavorited ? "heart.fill" : "heart")
                            .foregroundColor(isFavorited ? .chillError : .chillTextSecondary)
                    }
                }
            }
        }
    }
    
    // MARK: - UI Sections
    
    private var headerImageSection: some View {
        ZStack(alignment: .bottomLeading) {
            // Placeholder image
            Rectangle()
                .fill(
                    LinearGradient(
                        gradient: Gradient(colors: [
                            Color.chillPrimary.opacity(0.3),
                            Color.chillTeal.opacity(0.3)
                        ]),
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .frame(height: 250)
                .overlay(
                    Image(systemName: attraction.category.iconName)
                        .font(.system(size: 60))
                        .foregroundColor(.white.opacity(0.8))
                )
            
            // Gradient overlay
            LinearGradient(
                gradient: Gradient(colors: [
                    Color.clear,
                    Color.black.opacity(0.3)
                ]),
                startPoint: .top,
                endPoint: .bottom
            )
            .frame(height: 250)
            
            // Category badge
            HStack {
                Text(attraction.category.displayName)
                    .font(.chillCaption)
                    .fontWeight(.medium)
                    .foregroundColor(.white)
                    .padding(.horizontal, ChillSpacing.sm)
                    .padding(.vertical, ChillSpacing.xs)
                    .background(Color.black.opacity(0.6))
                    .cornerRadius(ChillRadius.sm)
                
                Spacer()
            }
            .padding(ChillSpacing.md)
        }
    }
    
    private var basicInfoSection: some View {
        VStack(alignment: .leading, spacing: ChillSpacing.sm) {
            // Title and rating
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 4) {
                    Text(attraction.name)
                        .font(.chillTitle2)
                        .fontWeight(.bold)
                        .foregroundColor(.chillTextPrimary)
                    
                    Text(attraction.address)
                        .font(.chillBody)
                        .foregroundColor(.chillTextSecondary)
                }
                
                Spacer()
                
                VStack(alignment: .trailing, spacing: 4) {
                    Text(attraction.priceRange.displayName)
                        .font(.chillCallout)
                        .fontWeight(.medium)
                        .foregroundColor(.chillOrange)
                    
                    Text(attraction.formattedDistance(userLocation: locationService.currentLocation))
                        .font(.chillCaption)
                        .foregroundColor(.chillTextTertiary)
                }
            }
            
            // Quick stats
            HStack(spacing: ChillSpacing.lg) {
                StatItem(
                    icon: "star.fill",
                    value: String(format: "%.1f", attraction.popularityScore * 5),
                    label: "Rating"
                )
                
                StatItem(
                    icon: "clock.fill",
                    value: "Open",
                    label: "Status"
                )
                
                if let phoneNumber = attraction.phoneNumber {
                    StatItem(
                        icon: "phone.fill",
                        value: "Call",
                        label: "Contact"
                    )
                }
            }
        }
    }
    
    private var descriptionSection: some View {
        VStack(alignment: .leading, spacing: ChillSpacing.sm) {
            Text("About")
                .font(.chillHeadline)
                .fontWeight(.semibold)
                .foregroundColor(.chillTextPrimary)
            
            Text(attraction.description)
                .font(.chillBody)
                .foregroundColor(.chillTextSecondary)
                .lineLimit(showingFullDescription ? nil : 3)
            
            if attraction.description.count > 150 {
                Button(action: {
                    withAnimation(.easeInOut(duration: 0.3)) {
                        showingFullDescription.toggle()
                    }
                }) {
                    Text(showingFullDescription ? "Show Less" : "Read More")
                        .font(.chillCallout)
                        .foregroundColor(.chillPrimary)
                }
            }
        }
    }
    
    private var detailsSection: some View {
        VStack(alignment: .leading, spacing: ChillSpacing.md) {
            Text("Details")
                .font(.chillHeadline)
                .fontWeight(.semibold)
                .foregroundColor(.chillTextPrimary)
            
            VStack(spacing: ChillSpacing.sm) {
                if let website = attraction.website {
                    DetailRow(
                        icon: "globe",
                        title: "Website",
                        value: website.host ?? "Visit Website",
                        action: {
                            UIApplication.shared.open(website)
                        }
                    )
                }
                
                if let phoneNumber = attraction.phoneNumber {
                    DetailRow(
                        icon: "phone",
                        title: "Phone",
                        value: phoneNumber,
                        action: {
                            if let url = URL(string: "tel:\(phoneNumber)") {
                                UIApplication.shared.open(url)
                            }
                        }
                    )
                }
                
                DetailRow(
                    icon: "tag",
                    title: "Category",
                    value: attraction.category.displayName
                )
                
                DetailRow(
                    icon: "dollarsign.circle",
                    title: "Price Range",
                    value: attraction.priceRange.description
                )
            }
        }
    }
    
    private var mapSection: some View {
        VStack(alignment: .leading, spacing: ChillSpacing.sm) {
            Text("Location")
                .font(.chillHeadline)
                .fontWeight(.semibold)
                .foregroundColor(.chillTextPrimary)
            
            Map(coordinateRegion: .constant(
                MKCoordinateRegion(
                    center: attraction.coordinate,
                    span: MKCoordinateSpan(latitudeDelta: 0.01, longitudeDelta: 0.01)
                )
            ), annotationItems: [attraction]) { attraction in
                MapPin(coordinate: attraction.coordinate, tint: .chillPrimary)
            }
            .frame(height: 200)
            .cornerRadius(ChillRadius.md)
            .disabled(true) // Make it non-interactive in detail view
        }
    }
    
    private var actionButtonsSection: some View {
        VStack(spacing: ChillSpacing.md) {
            // Primary action button
            Button(action: {
                openDirections()
            }) {
                HStack {
                    Image(systemName: "location.fill")
                    Text("Get Directions")
                        .fontWeight(.medium)
                }
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .frame(height: ChillDesignTokens.buttonHeightMedium)
                .background(Color.chillPrimary)
                .cornerRadius(ChillRadius.md)
            }
            
            // Secondary actions
            HStack(spacing: ChillSpacing.md) {
                Button(action: {
                    shareAttraction()
                }) {
                    HStack {
                        Image(systemName: "square.and.arrow.up")
                        Text("Share")
                    }
                    .foregroundColor(.chillPrimary)
                    .frame(maxWidth: .infinity)
                    .frame(height: ChillDesignTokens.buttonHeightMedium)
                    .background(Color.chillSecondaryBackground)
                    .cornerRadius(ChillRadius.md)
                }
                
                Button(action: {
                    // TODO: Add to itinerary
                }) {
                    HStack {
                        Image(systemName: "plus.circle")
                        Text("Add to Trip")
                    }
                    .foregroundColor(.chillPrimary)
                    .frame(maxWidth: .infinity)
                    .frame(height: ChillDesignTokens.buttonHeightMedium)
                    .background(Color.chillSecondaryBackground)
                    .cornerRadius(ChillRadius.md)
                }
            }
        }
        .padding(.top, ChillSpacing.md)
    }
    
    // MARK: - Actions
    
    private func openDirections() {
        let placemark = MKPlacemark(coordinate: attraction.coordinate)
        let mapItem = MKMapItem(placemark: placemark)
        mapItem.name = attraction.name
        mapItem.openInMaps(launchOptions: [
            MKLaunchOptionsDirectionsModeKey: MKLaunchOptionsDirectionsModeWalking
        ])
    }
    
    private func shareAttraction() {
        let shareText = "Check out \(attraction.name) in NYC!"
        let activityVC = UIActivityViewController(
            activityItems: [shareText],
            applicationActivities: nil
        )
        
        if let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
           let rootViewController = windowScene.windows.first?.rootViewController {
            rootViewController.present(activityVC, animated: true)
        }
    }
}

// MARK: - Supporting Views

struct StatItem: View {
    let icon: String
    let value: String
    let label: String
    
    var body: some View {
        VStack(spacing: 4) {
            Image(systemName: icon)
                .font(.title3)
                .foregroundColor(.chillPrimary)
            
            Text(value)
                .font(.chillCallout)
                .fontWeight(.medium)
                .foregroundColor(.chillTextPrimary)
            
            Text(label)
                .font(.chillCaption2)
                .foregroundColor(.chillTextSecondary)
        }
    }
}

struct DetailRow: View {
    let icon: String
    let title: String
    let value: String
    let action: (() -> Void)?
    
    init(icon: String, title: String, value: String, action: (() -> Void)? = nil) {
        self.icon = icon
        self.title = title
        self.value = value
        self.action = action
    }
    
    var body: some View {
        Button(action: {
            action?()
        }) {
            HStack(spacing: ChillSpacing.md) {
                Image(systemName: icon)
                    .font(.title3)
                    .foregroundColor(.chillPrimary)
                    .frame(width: 24)
                
                VStack(alignment: .leading, spacing: 2) {
                    Text(title)
                        .font(.chillCaption)
                        .foregroundColor(.chillTextSecondary)
                    
                    Text(value)
                        .font(.chillCallout)
                        .foregroundColor(.chillTextPrimary)
                }
                
                Spacer()
                
                if action != nil {
                    Image(systemName: "chevron.right")
                        .font(.caption)
                        .foregroundColor(.chillTextTertiary)
                }
            }
            .padding(.vertical, ChillSpacing.xs)
        }
        .disabled(action == nil)
        .buttonStyle(PlainButtonStyle())
    }
}

#Preview {
    AttractionDetailView(
        attraction: Attraction(
            id: UUID(),
            name: "Central Park",
            coordinate: CLLocationCoordinate2D(latitude: 40.7829, longitude: -73.9654),
            description: "Central Park is an urban park in New York City located between the Upper West and Upper East Sides of Manhattan. It is the fifth-largest park in the city by area, covering 843 acres.",
            category: .park,
            photos: [],
            audioNarration: nil,
            popularityScore: 0.95,
            trendingScore: 0.8,
            address: "New York, NY 10024",
            website: URL(string: "https://www.centralparknyc.org"),
            phoneNumber: "+1 (212) 310-6600",
            openingHours: nil,
            priceRange: .free,
            tags: ["park", "nature", "recreation"],
            createdAt: Date(),
            updatedAt: Date()
        )
    )
    .environmentObject(LocationService())
}
