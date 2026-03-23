# GET ON DIAL - Multi-Service Business Platform

A public-facing multi-service business showcase built with **Flutter Web** (responsive for desktop & mobile) and designed to integrate with a **Laravel API** backend.

## 🎯 Overview

GET ON DIAL is a technology-driven platform that connects people to everything they need — from daily essentials to healthcare and career opportunities. This is the frontend showcase application that highlights our brand and service ecosystem.

## 🚀 Features

### Service Modules
- 🍔 **Food Delivery** - Order from local restaurants
- 🩺 **Doctor Booking** - Find and book trusted healthcare providers
- 💼 **Job Finder** - Search local jobs and opportunities
- 📦 **Parcel Delivery** - Safe and reliable delivery services
- 🏪 **Store Listings** - Discover verified stores nearby

### Pages
1. **Home** - Hero section, service grid, and partner showcase
2. **About** - Company mission, values, and statistics
3. **Services** - Detailed service descriptions with imagery
4. **Vendors/Partners** - Grid of verified business partners
5. **Contact** - Form with validation and submission handling

### Responsive Design
- **Mobile (≤600px)**: Bottom navigation + single-column layouts
- **Tablet (601-1024px)**: Drawer navigation + 2-column grids
- **Desktop (≥1024px)**: Navigation rail + 3-4 column layouts

## 🎨 Design System

### Color Palette
- 🔴 **Primary Red**: `#DC2626` - Energy, trust, attention
- ⚫ **Black**: `#0B0B0B` - Bold typography & contrast
- ⚪ **White**: `#FFFFFF` - Clarity & space
- 🔘 **Grey**: `#6B7280` - Secondary text

### Typography
- Font: Roboto (system friendly)
- Base font size: 16px
- Responsive sizing for mobile/tablet/desktop

## 🛠️ Tech Stack

### Frontend
- **Flutter Web** - Cross-platform framework
- **Riverpod** - State management
- **go_router** - Declarative routing
- **Dio** - HTTP client for API calls
- **flutter_svg** - SVG support

### Backend (Integration Ready)
- **Laravel API** - Endpoints ready for integration
- Base URL: `https://api.demo.com/api/v1` (currently using dummy data)

## 📁 Project Structure

```
lib/
├── core/
│   ├── models/          # Data models
│   ├── providers/       # Riverpod providers
│   ├── services/        # API service layer
│   ├── theme/          # App theme configuration
│   ├── responsive/     # Responsive utilities
│   ├── navigation/     # Adaptive navigation widgets
│   └── router/         # GoRouter configuration
├── features/
│   ├── home/           # Home page
│   ├── about/          # About page
│   ├── vendors/        # Vendors page
│   └── contact/        # Contact page
├── shared/
│   └── widgets/        # Reusable widgets
└── main.dart           # App entry point
```

## 🚀 Getting Started

### Prerequisites
- Flutter SDK (3.8.0 or higher)
- Dart SDK
- Web browser (Chrome recommended for development)

### Installation

1. Clone the repository:
```bash
git clone <repository-url>
cd god_bps
```

2. Install dependencies:
```bash
flutter pub get
```

3. Run the app (Web):
```bash
flutter run -d chrome
```

4. Build for production:
```bash
flutter build web
```

The build output will be in `build/web/` ready for deployment.

## 🌐 API Integration

Currently, the app uses dummy data for prototype demonstration. To integrate with live Laravel API:

1. Update the base URL in `lib/core/services/api_service.dart`:
```dart
static const String baseUrl = 'https://your-api-domain.com/api/v1';
```

2. Replace dummy data methods with actual API calls using Dio:
```dart
final response = await _dio.get('/vendors');
return (response.data as List)
    .map((json) => VendorModel.fromJson(json))
    .toList();
```

### API Endpoints (Expected)
- `GET /vendors` - Fetch all vendors/partners
- `GET /categories` - Fetch service categories
- `POST /contact` - Submit contact form

## 🎯 Dummy Data

The prototype includes placeholder content:
- **Images**: Unsplash URLs for hero sections and service cards
- **Partner Logos**: dummyimage.com placeholders
- **Vendors**: 9 sample vendor entries

## 📱 Responsive Behavior

### Breakpoints
- Mobile: `< 600px`
- Tablet: `600px - 1024px`
- Desktop: `≥ 1024px`

### Navigation
- **Mobile**: Bottom navigation bar (Home, Partners, About, Contact)
- **Tablet**: Side rail navigation with branded column
- **Desktop**: Premium top navigation bar with CTA and quick actions

### Grid Layouts
- **Mobile**: 1 column
- **Tablet**: 2 columns
- **Desktop**: 3 columns

## 🎨 Customization

### Theme Colors
Edit `lib/core/theme/app_theme.dart` to customize colors:
```dart
static const Color brandRed = Color(0xFFDC2626);
static const Color brandBlack = Color(0xFF0B0B0B);
```

## 🚀 Deployment

### GoDaddy Hosting (Static)
1. Build the web app:
```bash
flutter build web --release
```

2. Upload contents of `build/web/` to your hosting directory via FTP/cPanel

3. Configure `.htaccess` for proper routing (if needed)

### Other Hosting Options
- **Firebase Hosting**: `firebase deploy`
- **Netlify**: Drag & drop `build/web/` folder
- **Vercel**: Connect Git repository
- **AWS S3 + CloudFront**: Upload build folder

## 🔧 Development

### Run in Debug Mode
```bash
flutter run -d chrome
```

### Hot Reload
Press `r` in terminal or use IDE hot reload

### Analyze Code
```bash
flutter analyze
```

### Format Code
```bash
flutter format lib/
```

## 📊 Next Steps

After client review:

1. ✅ Connect actual Laravel API endpoints
2. ✅ Replace dummy assets with real brand logos
3. ✅ Add vendor authentication/portal
4. ✅ Implement user authentication
5. ✅ Add analytics (Google Analytics, Firebase)
6. ✅ SEO optimization with meta tags
7. ✅ Progressive Web App (PWA) features
8. ✅ Deploy to production domain

## 📝 Notes

- All images are network-loaded placeholders - replace with CDN URLs in production
- Form submissions currently simulate API calls with 500-800ms delay
- Contact form generates dummy ticket IDs - integrate with real backend
- Partner logos use placeholder service - replace with actual logos

## 🤝 Contributing

1. Create a feature branch
2. Make your changes
3. Test thoroughly on mobile/tablet/desktop
4. Submit a pull request

## 📄 License

Proprietary - All rights reserved

## 📞 Support

For questions or support, contact: contact@godbps.com

---

Built with ❤️ using Flutter
