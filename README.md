# Chill NYC - AI-Powered NYC Travel Companion

Chill NYC is a SwiftUI iOS app with a reusable Python (Flask) backend. It provides location-based discovery of NYC attractions and a clean architecture ready to extend.

## Structure
- ios/ChillNYC: SwiftUI app (MVVM + Services)
- backend: Flask API with SQLAlchemy, migrations, and seed data
- docs: Architecture, API, and installation guides

## Run Backend
```bash
python -m venv venv
source venv/bin/activate
pip install -r backend/requirements.txt
python backend/seed.py
gunicorn backend.app:app
```

## Build iOS App
```bash
open ios/ChillNYC/ChillNYC.xcodeproj
```

Set BACKEND_BASE_URL in ios/ChillNYC/ChillNYC/Info.plist if you change the backend URL.

## Features
- Interactive Map (MapKit) with nearby attractions
- Flask API: /api/sites, /api/sites/<id>, /api/recognize, /health
- Apple Sign-in + CloudKit scaffolding
- AI recommendation engine scaffold (OpenAI client)

See docs/ for more details.
### Three Main Tabs
1. **Map**: Live map with nearby attractions, photo carousels, and audio narration
2. **Discover**: Segmented control with Popular, Trending, and "For You" sections
3. **Search**: Text search with autosuggest and camera lens feature

### Design Philosophy
- **Bold yet Comfortable**: Soothing color palette based on color psychology
- **Accessibility First**: WCAG AA compliance, Dynamic Type, VoiceOver support
- **Native iOS**: Apple Human Interface Guidelines compliance

## 🏗️ Architecture

### Tech Stack
- **iOS**: SwiftUI 5.0, iOS 18+ minimum
- **Architecture**: MVVM + Combine
- **Authentication**: Apple Sign-in
- **Backend**: CloudKit (primary) / Firebase (alternative)
- **AI**: OpenAI GPT API with modular design for future fine-tuning
- **Maps**: Apple MapKit
- **Computer Vision**: Apple Vision framework
- **Dependencies**: Swift Package Manager only

### Key Services
- `AuthenticationService`: Apple Sign-in and user management
- `LocationService`: Core Location with battery optimization
- `OpenAIRecommendationEngine`: Modular AI recommendation system
- `AttractionService`: POI data management
- `CloudKitService`: Secure data persistence

## 🚀 Getting Started

### Prerequisites
- Xcode 16.0 or later
- iOS 18.0+ deployment target
- Apple Developer Account (for Apple Sign-in)
- API keys for third-party services

### Installation

1. **Clone the repository**
   ```bash
   git clone https://github.com/your-org/chill-nyc.git
   cd chill-nyc
   ```

2. **Open the iOS project**
   ```bash
   cd ios/ChillNYC
   open ChillNYC.xcodeproj
   ```

3. **Configure environment variables**
   Create a `.env` file in the project root:
   ```bash
   OPENAI_API_KEY=your_openai_api_key_here
   FOURSQUARE_API_KEY=your_foursquare_api_key_here
   UNSPLASH_ACCESS_KEY=your_unsplash_access_key_here
   ```

4. **Set up Apple Sign-in**
   - Enable Apple Sign-in capability in Xcode
   - Configure your App ID in Apple Developer Console
   - Add your team ID to the project settings

5. **Configure CloudKit**
   - Enable CloudKit capability in Xcode
   - Set up CloudKit container: `iCloud.com.chillnyc.app`
   - Configure CloudKit schema (see CloudKit Setup section)

6. **Install dependencies**
   Dependencies are managed via Swift Package Manager and will be resolved automatically when you build the project.

### Required API Keys

#### OpenAI API (Required)
- Sign up at [OpenAI Platform](https://platform.openai.com/)
- Create an API key
- Add to environment variables as `OPENAI_API_KEY`

#### Foursquare Places API (Recommended)
- Sign up at [Foursquare for Developers](https://developer.foursquare.com/)
- Create a new app and get API key
- Free tier: 1,000 calls/day
- Add to environment variables as `FOURSQUARE_API_KEY`

#### Unsplash API (Optional)
- Sign up at [Unsplash Developers](https://unsplash.com/developers)
- Create a new application
- Free tier: 50 requests/hour
- Add to environment variables as `UNSPLASH_ACCESS_KEY`

## 🔧 Configuration

### CloudKit Setup

1. **Create CloudKit Schema**
   ```swift
   // User Record Type
   - id: String
   - appleID: String
   - preferences: Data
   - visitHistory: Data
   - favoriteCategories: Data
   - createdAt: Date
   - lastActiveAt: Date

   // Attraction Record Type
   - name: String
   - latitude: Double
   - longitude: Double
   - description: String
   - category: String
   - popularityScore: Double
   - trendingScore: Double
   - address: String
   - priceRange: String
   - tags: List<String>
   - createdAt: Date
   - updatedAt: Date
   ```

2. **Set up Security Roles**
   - Configure read/write permissions for authenticated users
   - Set up public read access for attraction data

### Environment Configuration

Create `Config.xcconfig` files for different environments:

```bash
# Debug.xcconfig
OPENAI_API_KEY = your_debug_api_key
FOURSQUARE_API_KEY = your_debug_foursquare_key

# Release.xcconfig
OPENAI_API_KEY = your_production_api_key
FOURSQUARE_API_KEY = your_production_foursquare_key
```

## 🧪 Testing

### Unit Tests (Quick/Nimble)
```bash
# Run unit tests
cmd+U in Xcode
# or
xcodebuild test -scheme ChillNYC -destination 'platform=iOS Simulator,name=iPhone 15 Pro'
```

### UI Tests
```bash
# Run UI tests
xcodebuild test -scheme ChillNYCUITests -destination 'platform=iOS Simulator,name=iPhone 15 Pro'
```

### Test Coverage
- Target: 80%+ code coverage
- Focus areas: Services, ViewModels, Data Models
- UI tests for critical user flows

## 🎨 Design System

### Color Palette (WCAG AA Compliant)
- **Primary Blue**: #4A90E2 (Trust, reliability)
- **Soft Teal**: #7ED3C1 (Calm, refreshing)
- **Warm Gray**: #8E8E93 (Neutral, sophisticated)
- **Accent Orange**: #FF9F43 (Energy, warmth - used sparingly)

### Typography
- **Display**: SF Pro Display (Bold, Semibold)
- **Text**: SF Pro Text (Regular, Medium)
- **Dynamic Type**: Full support for accessibility sizes

### Accessibility Features
- Dynamic Type scaling (up to AX5)
- VoiceOver labels and hints
- High contrast mode support
- Minimum 44pt touch targets
- Color-independent information design

## 🤖 AI & Machine Learning

### Current Implementation
- **OpenAI GPT-4**: Personalized recommendation generation
- **Modular Design**: Easy model swapping architecture
- **Context-Aware**: Location, time, weather, user history

### Future Fine-Tuning Roadmap

1. **Data Collection Phase** (Weeks 1-4)
   - User interaction tracking
   - Preference signal collection
   - A/B testing framework

2. **Model Training Phase** (Weeks 5-8)
   - Custom model training on NYC-specific data
   - Recommendation accuracy optimization
   - Performance benchmarking

3. **Deployment Phase** (Weeks 9-12)
   - Gradual rollout with A/B testing
   - Performance monitoring
   - Continuous improvement

### Training Data Collection
```swift
// Interaction types tracked for training
- View duration
- Favorite/unfavorite actions
- Visit confirmations
- Rating submissions
- Search queries
- Location patterns
- Time-of-day preferences
```

## 📱 Deployment

### App Store Preparation

1. **App Store Connect Setup**
   - Configure app metadata
   - Upload screenshots and app preview
   - Set up App Store privacy labels

2. **Privacy Labels Configuration**
   ```
   Data Collected:
   - Location (for app functionality, personalization)
   - User ID (for app functionality)

   Data Not Collected:
   - Contact info, browsing history, usage data for tracking
   ```

3. **TestFlight Beta Testing**
   ```bash
   # Archive and upload to TestFlight
   xcodebuild archive -scheme ChillNYC -archivePath ChillNYC.xcarchive
   xcodebuild -exportArchive -archivePath ChillNYC.xcarchive -exportPath . -exportOptionsPlist ExportOptions.plist
   ```

### CI/CD with Xcode Cloud

```yaml
# .xcode-cloud.yml
version: 1
workflows:
  build-and-test:
    name: Build and Test
    trigger:
      - push
    steps:
      - name: Build
        action: build
        scheme: ChillNYC
      - name: Test
        action: test
        scheme: ChillNYC
        destination: platform=iOS Simulator,name=iPhone 15 Pro
```

## 🔒 Security & Privacy

### Data Protection
- **Apple Sign-in**: Privacy-focused authentication
- **CloudKit**: End-to-end encryption
- **Local Storage**: Keychain for sensitive data
- **API Keys**: Environment variables, never in code

### Privacy Compliance
- **GDPR/CCPA Ready**: User data export/deletion
- **Minimal Data Collection**: Only necessary for functionality
- **Transparent Usage**: Clear explanations for all permissions

## 📊 Analytics & Monitoring

### Firebase Analytics Integration
```swift
// Key metrics tracked
- User engagement
- Feature usage
- Recommendation accuracy
- App performance
- Crash reporting
```

### Performance Monitoring
- **Launch time**: < 2 seconds target
- **Memory usage**: Optimized for older devices
- **Battery impact**: Location service optimization
- **Network efficiency**: Batch API calls, image compression

## 🛠️ Development Workflow

### Git Workflow
```bash
# Feature development
git checkout -b feature/new-feature
git commit -m "feat: add new feature"
git push origin feature/new-feature
# Create pull request

# Release preparation
git checkout -b release/1.0.0
git commit -m "chore: bump version to 1.0.0"
git tag v1.0.0
```

### Code Style
- **SwiftLint**: Enforced code style
- **Documentation**: Comprehensive inline documentation
- **Architecture**: Consistent MVVM + Combine patterns

## 📚 API Documentation

### Postman Collection
Import the provided Postman collection for testing third-party APIs:
```bash
# Located at: docs/ChillNYC_API_Collection.postman_collection.json
```

### cURL Examples
```bash
# Foursquare Places API
curl -X GET "https://api.foursquare.com/v3/places/search?near=New York,NY&categories=10000" \
  -H "Authorization: YOUR_API_KEY"

# OpenAI Completions API
curl -X POST "https://api.openai.com/v1/chat/completions" \
  -H "Authorization: Bearer YOUR_API_KEY" \
  -H "Content-Type: application/json" \
  -d '{"model": "gpt-4", "messages": [{"role": "user", "content": "Recommend NYC attractions"}]}'
```

## 🤝 Contributing

### Development Setup
1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Add tests for new functionality
5. Ensure all tests pass
6. Submit a pull request

### Code Review Process
- All changes require peer review
- Automated testing must pass
- Design review for UI changes
- Performance impact assessment

## 📄 License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## 🆘 Support

### Documentation
- [Technical Design Document](docs/CHILL_NYC_TECHNICAL_DESIGN.md)
- [API Documentation](docs/API.md)
- [Architecture Overview](docs/ARCHITECTURE.md)

### Getting Help
- Create an issue for bugs or feature requests
- Check existing documentation
- Review code comments and inline documentation

### Team Contact
- **iOS Lead**: [Your Name] - your.email@company.com
- **AI/ML Lead**: [Name] - ai.lead@company.com
- **Design Lead**: [Name] - design.lead@company.com

---

**Built with ❤️ for NYC tourists by the Chill NYC team**
