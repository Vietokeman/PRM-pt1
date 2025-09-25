# PT Promax - Flutter E-commerce Application

PT Promax is a comprehensive Flutter e-commerce application that demonstrates modern mobile app development practices with a clean, aesthetic UI following Material Design principles.

## Features

✅ **Authentication System**

- Login/Logout functionality with persistent sessions
- Demo credentials for testing
- Secure state management

✅ **Product Management**

- Display products using ListView/GridView widgets
- Fetch data directly from FakeStore API (https://fakestoreapi.com/)
- Real-time API integration for all CRUD operations
- Full CRUD operations (Create, Read, Update, Delete) via API endpoints
- Real-time search and filtering

✅ **User Interface**

- Clean, responsive, and visually appealing design
- Material Design principles
- Category-based filtering
- Favorites functionality
- Smooth navigation between screens

✅ **State Management**

- Provider pattern for state management
- Efficient data handling and UI updates

## Screenshots Placeholders

### Login Screen

![Login Screen](assets/images/login_screen.png)
_Clean login interface with demo credentials_

### Product List

![Product List](assets/images/product_list.png)
_Grid view of products with search and category filters_

### Product Details

![Product Detail](assets/images/product_detail.png)
_Detailed product view with edit/delete options_

### Add/Edit Product

![Add Product](assets/images/add_product.png)
_Form to add or edit product information_

### Search Results

![Search Results](assets/images/search_results.png)
_Filtered product results based on search query_

## Technical Stack

- **Framework**: Flutter 3.0+
- **Language**: Dart
- **State Management**: Provider
- **API Integration**: FakeStore API (https://fakestoreapi.com/)
- **HTTP Client**: http package
- **Image Handling**: image_picker, cached_network_image
- **Local Storage**: shared_preferences

## Project Structure

```
lib/
├── main.dart                    # App entry point and configuration
├── models/
│   ├── product_model.dart       # Product data model
│   └── user_model.dart          # User data model
├── providers/
│   ├── auth_provider.dart       # Authentication state management
│   └── product_provider.dart    # Product state management
├── services/
│   ├── api_service.dart         # FakeStore API integration
│   └── database_service.dart    # SQLite database operations
├── pages/
│   ├── login_page.dart          # Login/Authentication screen
│   ├── product_list_page.dart   # Main product listing screen
│   ├── product_detail_page.dart # Product detail view
│   └── add_edit_product_page.dart # Add/Edit product form
└── utils/
    └── theme.dart               # App theme and styling constants
```

## Dependencies

```yaml
dependencies:
  flutter: sdk: flutter
  provider: ^6.1.1                 # State management
  http: ^1.1.0                     # HTTP requests for API integration
  image_picker: ^1.0.4             # Image selection
  cached_network_image: ^3.3.0     # Network image caching
  shared_preferences: ^2.2.2       # Local storage for user sessions
  intl: ^0.18.1                    # Internationalization
  cupertino_icons: ^1.0.2          # iOS style icons
```

## How to Run the Application

### Prerequisites

- Flutter SDK (3.0+)
- Dart SDK
- Android Studio / VS Code
- Android Emulator or iOS Simulator

### Setup Instructions

1. **Clone the repository**

   ```bash
   git clone <repository-url>
   cd PT_promax
   ```

2. **Install dependencies**

   ```bash
   flutter pub get
   ```

3. **Run the application**
   ```bash
   flutter run
   ```

### Demo Credentials

For testing the application, use these demo credentials:

- **Admin Account**:

  - Email: `admin@example.com`
  - Password: `admin123`

- **User Account**:
  - Email: `user@example.com`
  - Password: `user123`

## Running in Android Studio

1. Open Android Studio
2. Click "Open an Existing Project"
3. Navigate to the PT_promax folder and select it
4. Wait for the project to sync
5. Start an Android Emulator or connect a physical device
6. Click the "Run" button (green triangle) or press Shift+F10

## API Integration

The app integrates directly with the FakeStore API for all product operations:

- **Base URL**: https://fakestoreapi.com
- **Endpoints Used**:
  - `GET /products` - Fetch all products
  - `GET /products/{id}` - Fetch single product by ID
  - `POST /products` - Add new product
  - `PUT /products/{id}` - Update existing product
  - `DELETE /products/{id}` - Delete product
  - `GET /products/categories` - Fetch categories
  - `GET /products/category/{category}` - Fetch products by category
  - `GET /products?limit={n}` - Fetch limited products
  - `GET /products?sort={asc|desc}` - Fetch sorted products

## Real-time API Integration

- All product operations are performed directly via API calls
- No local database - data is fetched fresh from the API
- Real-time CRUD operations with immediate API synchronization
- Internet connection required for full functionality

## Features Demonstration

### 1. Authentication Flow

- Launch app → Login screen appears
- Enter demo credentials → Access granted
- Logout → Return to login screen
- Persistent sessions maintained

### 2. Product Management

- View products in grid layout
- Search by product name/description
- Filter by categories
- Add to favorites
- Add new products with image URLs
- Edit existing product details
- Delete products with confirmation

### 3. Search and Filter

- Real-time search as you type
- Category-based filtering
- Combined search and category filters
- Clear search functionality

### 4. Responsive Design

- Adapts to different screen sizes
- Material Design components
- Consistent color scheme and typography
- Smooth animations and transitions

## Performance Optimizations

- Image caching for faster loading
- Lazy loading in product lists
- Efficient state management with Provider
- Local database for offline access
- Error handling and loading states

## Future Enhancements

- [ ] User registration functionality
- [ ] Shopping cart implementation
- [ ] Order management system
- [ ] Push notifications
- [ ] Social media integration
- [ ] Payment gateway integration
- [ ] Multi-language support
- [ ] Dark theme support

## Contributing

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Add tests if applicable
5. Submit a pull request

## License

This project is licensed under the MIT License - see the LICENSE file for details.

## Support

For support or questions, please contact the development team or create an issue in the repository.

---

**PT Promax** - Showcasing modern Flutter development with clean architecture, efficient state management, and beautiful UI design.
