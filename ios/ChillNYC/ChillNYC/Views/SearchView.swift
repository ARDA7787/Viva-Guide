//
//  SearchView.swift
//  ChillNYC
//
//  Created by Chill NYC Team on 8/6/25.
//

import SwiftUI
import AVFoundation
import Vision

struct SearchView: View {
    // MARK: - State Properties
    @State private var searchText = ""
    @State private var searchResults: [Attraction] = []
    @State private var isSearching = false
    @State private var showingCamera = false
    @State private var showingImagePicker = false
    @State private var selectedImage: UIImage?
    @State private var visionResults: [VisionResult] = []
    @State private var errorMessage: String?
    
    // MARK: - Environment Objects
    @EnvironmentObject var locationService: LocationService
    
    // MARK: - Services
    private let attractionService = AttractionService()
    private let visionService = VisionService()
    
    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                // MARK: - Search Header
                searchHeader
                
                // MARK: - Content
                if isSearching {
                    loadingView
                } else if !searchResults.isEmpty {
                    searchResultsList
                } else if !visionResults.isEmpty {
                    visionResultsList
                } else if searchText.isEmpty {
                    emptySearchView
                } else {
                    noResultsView
                }
                
                Spacer()
            }
            .navigationTitle("Search")
            .navigationBarTitleDisplayMode(.large)
            .sheet(isPresented: $showingCamera) {
                CameraView { image in
                    selectedImage = image
                    processImageWithVision(image)
                }
            }
            .sheet(isPresented: $showingImagePicker) {
                ImagePicker { image in
                    selectedImage = image
                    processImageWithVision(image)
                }
            }
        }
    }
    
    // MARK: - UI Components
    
    private var searchHeader: some View {
        VStack(spacing: ChillSpacing.md) {
            // Text Search Bar
            HStack {
                Image(systemName: "magnifyingglass")
                    .foregroundColor(.chillTextSecondary)
                
                TextField("Search attractions, neighborhoods...", text: $searchText)
                    .textFieldStyle(PlainTextFieldStyle())
                    .onSubmit {
                        performTextSearch()
                    }
                
                if !searchText.isEmpty {
                    Button(action: {
                        searchText = ""
                        searchResults = []
                    }) {
                        Image(systemName: "xmark.circle.fill")
                            .foregroundColor(.chillTextSecondary)
                    }
                }
            }
            .padding(ChillSpacing.md)
            .background(Color.chillSecondaryBackground)
            .cornerRadius(ChillRadius.md)
            
            // Camera Search Button
            Button(action: {
                showCameraOptions()
            }) {
                HStack {
                    Image(systemName: "camera.viewfinder")
                        .font(.title2)
                    
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Lens Search")
                            .font(.chillCallout)
                            .fontWeight(.medium)
                        
                        Text("Point your camera at landmarks")
                            .font(.chillCaption)
                            .foregroundColor(.chillTextSecondary)
                    }
                    
                    Spacer()
                    
                    Image(systemName: "chevron.right")
                        .font(.caption)
                        .foregroundColor(.chillTextTertiary)
                }
                .padding(ChillSpacing.md)
                .background(Color.chillBackground)
                .cornerRadius(ChillRadius.md)
                .overlay(
                    RoundedRectangle(cornerRadius: ChillRadius.md)
                        .stroke(Color.chillPrimary.opacity(0.3), lineWidth: 1)
                )
            }
            .foregroundColor(.chillTextPrimary)
        }
        .padding(.horizontal, ChillSpacing.md)
        .padding(.top, ChillSpacing.sm)
    }
    
    private var loadingView: some View {
        VStack(spacing: ChillSpacing.md) {
            ProgressView()
                .scaleEffect(1.2)
                .tint(.chillPrimary)
            
            Text("Searching...")
                .font(.chillBody)
                .foregroundColor(.chillTextSecondary)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
    
    private var searchResultsList: some View {
        ScrollView {
            LazyVStack(spacing: ChillSpacing.md) {
                ForEach(searchResults) { attraction in
                    SearchResultCard(attraction: attraction)
                }
            }
            .padding(ChillSpacing.md)
        }
    }
    
    private var visionResultsList: some View {
        ScrollView {
            LazyVStack(spacing: ChillSpacing.md) {
                // Show the captured image
                if let image = selectedImage {
                    Image(uiImage: image)
                        .resizable()
                        .aspectRatio(contentMode: .fit)
                        .frame(maxHeight: 200)
                        .cornerRadius(ChillRadius.md)
                        .padding(.horizontal, ChillSpacing.md)
                }
                
                // Show vision results
                ForEach(visionResults, id: \.identifier) { result in
                    VisionResultCard(result: result)
                }
            }
            .padding(ChillSpacing.md)
        }
    }
    
    private var emptySearchView: some View {
        VStack(spacing: ChillSpacing.lg) {
            Image(systemName: "magnifyingglass.circle.fill")
                .font(.system(size: 64))
                .foregroundColor(.chillTeal)
            
            VStack(spacing: ChillSpacing.sm) {
                Text("Discover NYC")
                    .font(.chillHeadline)
                    .foregroundColor(.chillTextPrimary)
                
                Text("Search for attractions, neighborhoods, or use your camera to identify landmarks")
                    .font(.chillBody)
                    .foregroundColor(.chillTextSecondary)
                    .multilineTextAlignment(.center)
            }
            
            // Quick search suggestions
            VStack(alignment: .leading, spacing: ChillSpacing.sm) {
                Text("Popular Searches")
                    .font(.chillCallout)
                    .fontWeight(.medium)
                    .foregroundColor(.chillTextPrimary)
                
                LazyVGrid(columns: [
                    GridItem(.flexible()),
                    GridItem(.flexible())
                ], spacing: ChillSpacing.sm) {
                    ForEach(popularSearches, id: \.self) { search in
                        Button(action: {
                            searchText = search
                            performTextSearch()
                        }) {
                            Text(search)
                                .font(.chillCaption)
                                .foregroundColor(.chillPrimary)
                                .padding(.horizontal, ChillSpacing.sm)
                                .padding(.vertical, ChillSpacing.xs)
                                .background(Color.chillPrimary.opacity(0.1))
                                .cornerRadius(ChillRadius.sm)
                        }
                    }
                }
            }
        }
        .padding(ChillSpacing.xl)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
    
    private var noResultsView: some View {
        VStack(spacing: ChillSpacing.md) {
            Image(systemName: "exclamationmark.magnifyingglass")
                .font(.system(size: 48))
                .foregroundColor(.chillTextSecondary)
            
            Text("No results found")
                .font(.chillHeadline)
                .foregroundColor(.chillTextPrimary)
            
            Text("Try searching for something else or use the camera to identify landmarks")
                .font(.chillBody)
                .foregroundColor(.chillTextSecondary)
                .multilineTextAlignment(.center)
        }
        .padding(ChillSpacing.xl)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
    
    // MARK: - Data
    
    private let popularSearches = [
        "Museums", "Central Park", "Times Square", "Brooklyn Bridge",
        "Statue of Liberty", "Empire State", "9/11 Memorial", "High Line"
    ]
    
    // MARK: - Methods
    
    private func performTextSearch() {
        guard !searchText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            return
        }
        
        isSearching = true
        visionResults = []
        
        Task {
            do {
                let results = try await attractionService.searchAttractions(
                    query: searchText,
                    location: locationService.currentLocation
                )
                
                await MainActor.run {
                    self.searchResults = results
                    self.isSearching = false
                }
            } catch {
                await MainActor.run {
                    self.errorMessage = error.localizedDescription
                    self.searchResults = []
                    self.isSearching = false
                }
            }
        }
    }
    
    private func showCameraOptions() {
        let alert = UIAlertController(
            title: "Lens Search",
            message: "Choose how to identify landmarks",
            preferredStyle: .actionSheet
        )
        
        alert.addAction(UIAlertAction(title: "Take Photo", style: .default) { _ in
            showingCamera = true
        })
        
        alert.addAction(UIAlertAction(title: "Choose from Library", style: .default) { _ in
            showingImagePicker = true
        })
        
        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel))
        
        if let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
           let rootViewController = windowScene.windows.first?.rootViewController {
            rootViewController.present(alert, animated: true)
        }
    }
    
    private func processImageWithVision(_ image: UIImage) {
        searchResults = []
        
        Task {
            do {
                let results = try await visionService.identifyLandmarks(in: image)
                
                await MainActor.run {
                    self.visionResults = results
                }
            } catch {
                await MainActor.run {
                    self.errorMessage = error.localizedDescription
                }
            }
        }
    }
}

// MARK: - Supporting Views

struct SearchResultCard: View {
    let attraction: Attraction
    @EnvironmentObject var locationService: LocationService
    
    var body: some View {
        HStack(spacing: ChillSpacing.md) {
            // Category Icon
            Image(systemName: attraction.category.iconName)
                .font(.title2)
                .foregroundColor(.chillPrimary)
                .frame(width: 40, height: 40)
                .background(Color.chillPrimary.opacity(0.1))
                .cornerRadius(ChillRadius.sm)
            
            VStack(alignment: .leading, spacing: 4) {
                Text(attraction.name)
                    .font(.chillCallout)
                    .fontWeight(.medium)
                    .foregroundColor(.chillTextPrimary)
                
                Text(attraction.category.displayName)
                    .font(.chillCaption)
                    .foregroundColor(.chillTextSecondary)
                
                HStack {
                    Text(attraction.priceRange.displayName)
                        .font(.chillCaption2)
                        .foregroundColor(.chillOrange)
                    
                    Spacer()
                    
                    Text(attraction.formattedDistance(userLocation: locationService.currentLocation))
                        .font(.chillCaption2)
                        .foregroundColor(.chillTextTertiary)
                }
            }
            
            Spacer()
            
            Image(systemName: "chevron.right")
                .font(.caption)
                .foregroundColor(.chillTextTertiary)
        }
        .padding(ChillSpacing.md)
        .background(Color.chillBackground)
        .cornerRadius(ChillRadius.md)
        .shadow(color: .black.opacity(0.05), radius: 2, x: 0, y: 1)
    }
}

// MARK: - Placeholder Types (to be implemented)

struct VisionResult {
    let identifier: String
    let confidence: Float
    let name: String
    let description: String
}

struct VisionResultCard: View {
    let result: VisionResult
    
    var body: some View {
        VStack(alignment: .leading, spacing: ChillSpacing.sm) {
            HStack {
                Text(result.name)
                    .font(.chillCallout)
                    .fontWeight(.medium)
                
                Spacer()
                
                Text("\(Int(result.confidence * 100))% match")
                    .font(.chillCaption)
                    .foregroundColor(.chillTeal)
            }
            
            Text(result.description)
                .font(.chillBody)
                .foregroundColor(.chillTextSecondary)
        }
        .padding(ChillSpacing.md)
        .background(Color.chillSecondaryBackground)
        .cornerRadius(ChillRadius.md)
    }
}

// MARK: - Camera and Image Picker (Placeholder implementations)

struct CameraView: UIViewControllerRepresentable {
    let onImageCaptured: (UIImage) -> Void
    
    func makeUIViewController(context: Context) -> UIImagePickerController {
        let picker = UIImagePickerController()
        picker.sourceType = .camera
        picker.delegate = context.coordinator
        return picker
    }
    
    func updateUIViewController(_ uiViewController: UIImagePickerController, context: Context) {}
    
    func makeCoordinator() -> Coordinator {
        Coordinator(onImageCaptured: onImageCaptured)
    }
    
    class Coordinator: NSObject, UIImagePickerControllerDelegate, UINavigationControllerDelegate {
        let onImageCaptured: (UIImage) -> Void
        
        init(onImageCaptured: @escaping (UIImage) -> Void) {
            self.onImageCaptured = onImageCaptured
        }
        
        func imagePickerController(_ picker: UIImagePickerController, didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey : Any]) {
            if let image = info[.originalImage] as? UIImage {
                onImageCaptured(image)
            }
            picker.dismiss(animated: true)
        }
    }
}

struct ImagePicker: UIViewControllerRepresentable {
    let onImageSelected: (UIImage) -> Void
    
    func makeUIViewController(context: Context) -> UIImagePickerController {
        let picker = UIImagePickerController()
        picker.sourceType = .photoLibrary
        picker.delegate = context.coordinator
        return picker
    }
    
    func updateUIViewController(_ uiViewController: UIImagePickerController, context: Context) {}
    
    func makeCoordinator() -> Coordinator {
        Coordinator(onImageSelected: onImageSelected)
    }
    
    class Coordinator: NSObject, UIImagePickerControllerDelegate, UINavigationControllerDelegate {
        let onImageSelected: (UIImage) -> Void
        
        init(onImageSelected: @escaping (UIImage) -> Void) {
            self.onImageSelected = onImageSelected
        }
        
        func imagePickerController(_ picker: UIImagePickerController, didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey : Any]) {
            if let image = info[.originalImage] as? UIImage {
                onImageSelected(image)
            }
            picker.dismiss(animated: true)
        }
    }
}

// MARK: - Vision Service (Placeholder)
class VisionService {
    func identifyLandmarks(in image: UIImage) async throws -> [VisionResult] {
        // Placeholder implementation
        // In a real app, this would use Vision framework to identify landmarks
        return [
            VisionResult(
                identifier: "placeholder",
                confidence: 0.85,
                name: "Landmark Detected",
                description: "Vision framework integration coming soon"
            )
        ]
    }
}

#Preview {
    SearchView()
        .environmentObject(LocationService())
}
