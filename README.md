# Arrow – Kitchen Basket & Utility

![Flutter](https://img.shields.io/badge/Flutter-02569B?style=for-the-badge&logo=flutter&logoColor=white)
![Dart](https://img.shields.io/badge/Dart-0175C2?style=for-the-badge&logo=dart&logoColor=white)
![Firebase](https://img.shields.io/badge/Firebase-FFCA28?style=for-the-badge&logo=firebase&logoColor=black)
![Android](https://img.shields.io/badge/Android-3DDC84?style=for-the-badge&logo=android&logoColor=white)
![Python](https://img.shields.io/badge/Python-3776AB?style=for-the-badge&logo=python&logoColor=white)

A Flutter and Firebase application for browsing kitchen storage
products, managing customer enquiries, preparing quotations and
tracking orders.

---

## 1. Project Information

| Detail | Description |
|---|---|
| Project Name | Arrow – Kitchen Basket & Utility |
| Project Type | Mobile and Web Application |
| Developer | Isha Dave |
| University | Marwadi University |
| Semester | 5 |
| Programming Language | Dart |
| Framework | Flutter |
| Database | Cloud Firestore |
| Authentication | Firebase Authentication |
| REST API | Cloud Firestore REST API |
| API Testing | Postman |
| Notification Service | Firebase Cloud Messaging |
| Android Application ID | com.omegasteels.app |
| Supported Platforms | Android and Web |
| Application Version | 0.1.0+1 |

---

## 2. Project Overview

Arrow – Kitchen Basket & Utility is a business application
developed for managing kitchen baskets, drawers, accessories
and storage solutions.

The application provides a digital product catalogue and enables
customers to browse products, select product codes, request
quotations and track their orders.

Business owners can manage products, customers, retailers,
enquiries, quotations and orders through a dedicated dashboard.

Retailers can access assigned enquiries and respond to customers.

The application uses Firebase Authentication and Cloud
Firestore to support user authentication and real-time data
management.

---

## 3. Problem Statement

Traditional product catalogues and manual enquiry management
can create difficulties in maintaining updated product
information and tracking customer requests.

Customers may need to contact the business repeatedly to obtain
product specifications, pricing and order updates.

The Arrow application addresses these difficulties by providing
a centralized platform for product discovery, communication,
quotation management and order tracking.

---

## 4. Project Objectives

- Digitize the existing Arrow product catalogue.
- Provide an accessible product browsing experience.
- Implement role-based user access.
- Allow customers to submit and track enquiries.
- Enable owners to manage product information.
- Support retailer assignment and enquiry management.
- Provide a shopping cart with quotation-based ordering.
- Allow customers to accept or decline quotations.
- Provide real-time order status updates.
- Collect customer feedback and ratings.
- Demonstrate Flutter, Dart, Firebase and REST API integration.

---

## 5. User Roles

The application supports three authenticated user roles and
a guest browsing mode.

| Role | Responsibilities |
|---|---|
| Owner | Product, customer, retailer, enquiry, quotation and order management |
| Retailer | Assigned enquiry management and customer replies |
| Customer | Product browsing, favourites, cart, quotations, orders and feedback |
| Guest | Product browsing without registration |

---

## 6. Application Features

### 6.1 Authentication Module

- User registration
- Email and password authentication
- Login and logout
- Password recovery
- Input validation
- Role-based navigation
- Firebase Authentication integration

### 6.2 Customer Dashboard

- Product catalogue
- Product search
- Category filtering
- Product details
- Product availability
- Product code selection
- Quantity selection
- Product specification viewing
- Image zoom functionality
- Favourite products
- Shopping cart
- Customer enquiries
- Quotation acceptance
- Order tracking
- Profile editing
- Customer feedback and ratings

### 6.3 Owner Dashboard

- Product management
- Add new products
- Update existing products
- Delete products
- Manage product availability
- View registered customers
- Manage retailers
- Assign customer enquiries to retailers
- Respond to enquiries
- Prepare price quotations
- Manage customer orders
- Update order status
- View customer feedback
- Generate catalogue reports using REST API data

### 6.4 Retailer Dashboard

- View assigned enquiries
- View relevant customer information
- Respond to customers
- Update enquiry status
- Track completed enquiries

### 6.5 Guest Dashboard

- Browse available products
- Search kitchen products
- Filter products by category
- View product information
- Access login and registration

---

## 7. Product Categories

The application contains an initial catalogue of 36 products
based on the Arrow electronic brochure.

Product categories include:

- Glass
- Flat Line
- Steel baskets
- Accessories
- Slim drawers
- Slides

Product records contain information such as product names,
categories, descriptions, product codes, images, specifications
and availability.

---

## 8. Shopping Cart and Order Management

The application follows a quotation-based ordering process.

Product prices are provided by the business owner after
receiving a customer enquiry.

### Order Workflow

```mermaid
flowchart TD
    A[Customer Login] --> B[Browse Products]
    B --> C[Select Product and Quantity]
    C --> D[Add to Cart]
    D --> E[Request Quotation]
    E --> F[Owner Sends Quotation]
    F --> G{Customer Decision}
    G -->|Accept| H[Order Placed]
    G -->|Decline| I[Quotation Declined]
    H --> J[Processing]
    J --> K[Dispatched]
    K --> L[Delivered]
```

### Order Status

| Status | Description |
|---|---|
| Quoted | Owner has provided a quotation |
| Ordered | Customer has accepted the quotation |
| Processing | Order preparation has started |
| Dispatched | Order has been dispatched |
| Delivered | Order has been delivered |
| Declined | Customer has declined the quotation |
| Withdrawn | Owner has withdrawn the quotation |
| Cancelled | Owner has cancelled the order |

Each cart item can receive an individual quotation.

Quotation amounts are stored in paise to avoid floating-point
rounding errors.

Online payment processing is outside the current project scope.

---

## 9. Technologies Used

| Technology | Purpose |
|---|---|
| Flutter | Cross-platform application development |
| Dart | Application programming |
| Firebase Authentication | User authentication |
| Cloud Firestore | Real-time database |
| Firebase Cloud Messaging | Enquiry notification functionality |
| FlutterFire CLI | Firebase configuration |
| HTTP | REST API communication |
| JSON | Data encoding and decoding |
| SharedPreferences | Local persistence of favourites |
| URL Launcher | Email communication |
| Internationalization package | Date and time formatting |
| Python | Notification backend |
| Postman | REST API testing |
| Git | Version control |
| GitHub | Source code repository |
| VS Code | Development environment |

---

## 10. Flutter Dependencies

The following packages are used in the application.

```yaml
dependencies:
  cloud_firestore: ^7.3.0
  firebase_auth: ^7.2.0
  firebase_core: ^5.3.0
  firebase_messaging: ^17.2.0
  flutter:
    sdk: flutter
  flutter_web_plugins:
    sdk: flutter
  http: ^1.7.0
  intl: ^0.20.3
  shared_preferences: ^2.5.6
  url_launcher: ^6.3.3

dev_dependencies:
  flutter_test:
    sdk: flutter
  flutter_lints: ^6.0.0
```

The project requires Dart SDK 3.12.2 or a compatible version
within the configured SDK constraint.

---

## 11. Project Structure

```text
arrow_app/
│
├── android/
│
├── assets/
│   ├── icons/
│   ├── images/
│   └── products/
│       └── products.json
│
├── backend/
│   ├── notification_server.py
│   └── requirements.txt
│
├── lib/
│   ├── models/
│   │   ├── product_model.dart
│   │   └── user_model.dart
│   │
│   ├── screens/
│   │   ├── auth/
│   │   │   ├── login_screen.dart
│   │   │   └── registration_screen.dart
│   │   │
│   │   ├── common/
│   │   │   ├── enquiries_screen.dart
│   │   │   ├── feedback_screen.dart
│   │   │   ├── guest_dashboard.dart
│   │   │   ├── role_router.dart
│   │   │   ├── shopping.dart
│   │   │   ├── splash_screen.dart
│   │   │   └── welcome_screen.dart
│   │   │
│   │   ├── customer/
│   │   │   ├── customer_dashboard.dart
│   │   │   └── edit_profile_screen.dart
│   │   │
│   │   ├── owner/
│   │   │   ├── add_product_screen.dart
│   │   │   ├── catalogue_report_screen.dart
│   │   │   ├── manage_products_screen.dart
│   │   │   ├── owner_dashboard.dart
│   │   │   ├── owner_navigation.dart
│   │   │   └── people_screen.dart
│   │   │
│   │   └── retailer/
│   │       └── retailer_dashboard.dart
│   │
│   ├── services/
│   │   ├── auth_service.dart
│   │   ├── enquiry_push.dart
│   │   ├── enquiry_service.dart
│   │   ├── firestore_service.dart
│   │   ├── product_api_service.dart
│   │   ├── product_service.dart
│   │   └── role_service.dart
│   │
│   ├── utils/
│   │   └── app_theme.dart
│   │
│   ├── firebase_options.dart
│   └── main.dart
│
├── test/
│   ├── arrow_unit_test.dart
│   └── arrow_widget_test.dart
│
├── web/
│   ├── firebase-messaging-sw.js
│   └── index.html
│
├── .gitignore
├── firebase.json
├── pubspec.yaml
├── pubspec.lock
└── README.md
```

---

## 12. Application Architecture

The project follows a modular structure that separates user
interfaces, data models and Firebase services.

```mermaid
flowchart TD
    A[Flutter User Interface] --> B[Authentication Service]
    A --> C[Product Service]
    A --> D[Enquiry and Order Logic]
    A --> E[REST API Service]
    A --> F[Local Storage]

    B --> G[Firebase Authentication]
    C --> H[Cloud Firestore]
    D --> H
    E --> I[Firestore REST API]
    F --> J[SharedPreferences]

    H --> K[Python Notification Backend]
    K --> L[Firebase Cloud Messaging]
```

### Models

Models represent the application data and convert database
records into Dart objects.

### Screens

Screens contain the application interface, navigation,
forms and user interactions.

### Services

Services manage authentication, database communication,
product retrieval, enquiry operations and REST API requests.

### Utilities

Utilities provide reusable application configuration and
theme settings.

---

## 13. Firebase Database Structure

The application uses Cloud Firestore as its primary database.

```text
Cloud Firestore
│
├── users
│   └── userId
│       ├── name
│       ├── email
│       ├── phone
│       ├── createdAt
│       │
│       ├── cart
│       │   └── cartItemId
│       │       ├── productId
│       │       ├── product
│       │       ├── code
│       │       └── quantity
│       │
│       └── devices
│           └── deviceToken
│               └── updatedAt
│
├── staff
│   └── userId
│       ├── role
│       └── name
│
├── products
│   └── productId
│       ├── name
│       ├── category
│       ├── description
│       ├── codes
│       ├── image
│       ├── specification
│       └── available
│
├── enquiries
│   └── enquiryId
│       ├── customerId
│       ├── email
│       ├── productId
│       ├── product
│       ├── code
│       ├── quantity
│       ├── message
│       ├── retailerId
│       ├── status
│       ├── reply
│       ├── createdAt
│       ├── updatedAt
│       └── version
│
├── orders
│   └── enquiryId
│       ├── totalPaise
│       ├── status
│       └── updatedAt
│
└── feedback
    └── userId
        ├── topic
        ├── rating
        ├── comment
        └── updatedAt
```

The order document uses the corresponding enquiry ID to
maintain the relationship between quotations and enquiries.

---

## 14. Authentication and Access Control

Firebase Authentication handles email and password
authentication.

The application uses the authenticated user's UID to
determine access permissions.

| Role | Access |
|---|---|
| Owner | Administrative and business management functions |
| Retailer | Assigned enquiries and permitted updates |
| Customer | Personal profile, cart, enquiries, orders and feedback |
| Guest | Public product catalogue |

Firestore Security Rules enforce database access restrictions.

The owner role must be provisioned through a trusted
administrative process.

Customers cannot assign themselves administrative roles or
modify quoted prices.

---

## 15. REST API Integration

The application integrates the Cloud Firestore REST API using
the Dart HTTP package.

### API 1 – Retrieve All Products

**Method:** GET

```text
https://firestore.googleapis.com/v1/projects/{PROJECT_ID}/databases/(default)/documents/products?pageSize=100
```

Purpose:

- Retrieve product documents.
- Decode the JSON response.
- Convert documents into product models.
- Handle pagination.

### API 2 – Filter Products by Category

**Method:** POST

```text
https://firestore.googleapis.com/v1/projects/{PROJECT_ID}/databases/(default)/documents:runQuery
```

Sample request body:

```json
{
  "structuredQuery": {
    "from": [
      {
        "collectionId": "products"
      }
    ],
    "where": {
      "fieldFilter": {
        "field": {
          "fieldPath": "category"
        },
        "op": "EQUAL",
        "value": {
          "stringValue": "Flat Line"
        }
      }
    }
  }
}
```

### Postman Testing

| Request | HTTP Method | Observed Result |
|---|---|---|
| Get All Products | GET | 200 OK |
| Filter Products by Category | POST | 200 OK |

Both requests were tested using Postman.

The application uses the REST API service for catalogue
reporting functionality.

---

## 16. Flutter and Dart Concepts Implemented

### Dart Programming

- Variables and data types
- Classes and objects
- Constructors
- Factory constructors
- Conditional statements
- Loops
- Functions
- Collections
- Exception handling
- Asynchronous programming
- Future and Stream
- Null safety

### Flutter Widgets

- StatelessWidget
- StatefulWidget
- Scaffold
- AppBar
- SafeArea
- Container
- Text
- Row
- Column
- Card
- ListTile
- Stack
- Icon
- Image
- TextField
- TextFormField
- Form
- Radio
- Checkbox
- Slider
- ChoiceChip
- AlertDialog
- SnackBar
- CircularProgressIndicator
- LinearProgressIndicator

### Navigation

- Navigator
- Named routes
- MaterialPageRoute
- BottomNavigationBar
- BottomAppBar
- Drawer
- TabBar
- TabBarView
- Hero animation

### State Management

- setState
- StreamBuilder
- FutureBuilder
- TextEditingController
- StatefulBuilder

### Layouts

- ListView
- GridView
- CustomScrollView
- SliverGrid
- SliverToBoxAdapter
- LayoutBuilder
- MediaQuery
- Responsive layouts

### Data Management

- SharedPreferences
- Firebase Authentication
- Cloud Firestore
- HTTP GET and POST requests
- JSON encoding and decoding
- Firestore transactions

---

## 17. Installation and Setup

### Prerequisites

Install the following development tools:

- Flutter SDK
- Compatible Dart SDK
- Visual Studio Code or Android Studio
- Git
- Google Chrome
- Android SDK for Android builds
- Firebase CLI and FlutterFire CLI for Firebase configuration

### Step 1 – Clone the Repository

```bash
git clone <REPOSITORY_URL>
```

Replace `<REPOSITORY_URL>` with the HTTPS URL of this repository.

### Step 2 – Open the Project

```bash
cd arrow_app
```

### Step 3 – Check Flutter Installation

```bash
flutter doctor
```

### Step 4 – Install Dependencies

```bash
flutter pub get
```

### Step 5 – Configure Firebase

The supplied application configuration targets the Arrow
Firebase project.

To connect a separate Firebase project:

1. Create a Firebase project.
2. Enable Email/Password authentication.
3. Create a Cloud Firestore database.
4. Configure Android and web applications.
5. Configure Firestore Security Rules.
6. Register the initial owner account.
7. Import the product catalogue.
8. Update the REST API project ID and notification configuration.

Install the FlutterFire CLI if required.

```bash
dart pub global activate flutterfire_cli
```

Authenticate with Firebase.

```bash
firebase login
```

Configure the application.

```bash
flutterfire configure --platforms=android,web --android-package-name=com.omegasteels.app
```

When using a separate Firebase project, review the project
configuration in the following files:

- `lib/firebase_options.dart`
- `lib/services/product_api_service.dart`
- `lib/services/enquiry_push.dart`
- `web/firebase-messaging-sw.js`
- `backend/notification_server.py`

### Step 6 – Run on Chrome

```bash
flutter run -d chrome
```

### Step 7 – Run on Android

Connect an Android device or start an emulator.

```bash
flutter devices
```

```bash
flutter run -d <ANDROID_DEVICE_ID>
```

---

## 18. Notification Backend

The application includes Firebase Cloud Messaging integration
for enquiry alerts.

The Python backend listens for relevant enquiry changes and
sends notifications using Firebase Cloud Messaging.

The backend requires authorized Google Cloud credentials.

Install the Python dependencies from the project root.

```bash
python -m pip install -r backend/requirements.txt
```

After configuring Google Application Default Credentials for
an authorized environment, start the notification server.

```bash
python backend/notification_server.py
```

The notification sender must remain running for automatic
enquiry notifications.

The backend and notification delivery require additional
verification before production deployment.

Private credentials must remain outside the repository.

---

## 19. Testing

The project includes automated unit and widget testing using
the Flutter testing framework.

### Unit Testing

| ID | Test Case | Result |
|---|---|---|
| UT01 | Product image and specification mapping | Passed |
| UT02 | Product model conversion | Passed |
| UT03 | Customer profile conversion | Passed |
| UT04 | HTTP GET pagination | Passed |
| UT05 | HTTP POST category filtering | Passed |
| UT06 | HTTP 403 error handling | Passed |
| UT07 | Invalid JSON handling | Passed |

### Widget Testing

| ID | Test Case | Result |
|---|---|---|
| WT01 | Unavailable product submission | Passed |
| WT02 | Product quantity validation | Passed |
| WT03 | Enquiry confirmation and cancellation | Passed |
| WT04 | Invalid quotation amount validation | Passed |
| WT05 | Order tracking progress | Passed |
| WT06 | Cancelled and unaccepted order display | Passed |

### Testing Summary

| Testing Type | Total | Passed | Failed |
|---|---:|---:|---:|
| Unit Testing | 7 | 7 | 0 |
| Widget Testing | 6 | 6 | 0 |
| Total | 13 | 13 | 0 |

### Run All Tests

```bash
flutter test
```

### Run Unit Tests

```bash
flutter test test/arrow_unit_test.dart
```

### Run Widget Tests

```bash
flutter test test/arrow_widget_test.dart
```

### Display Detailed Test Results

```bash
flutter test --reporter expanded
```

### Static Code Analysis

```bash
flutter analyze
```

The automated tests use sample data and mocked HTTP responses.
Live Firebase operations and end-to-end device testing are
separate verification activities.

---

## 20. Build Instructions

### Android APK

```bash
flutter build apk --release
```

Expected output:

```text
build/app/outputs/flutter-apk/app-release.apk
```

### Android App Bundle

```bash
flutter build appbundle --release
```

Expected output:

```text
build/app/outputs/bundle/release/app-release.aab
```

### Web Build

```bash
flutter build web --release
```

Expected output:

```text
build/web/
```

Android release signing must be configured with an appropriate
release key before Play Store submission.

---

## 21. Current Project Status

| Module | Status |
|---|---|
| User authentication | Implemented |
| Role-based navigation | Implemented |
| Product catalogue | Implemented |
| Customer management | Implemented |
| Retailer management | Implemented |
| Product management | Implemented |
| Shopping cart | Implemented |
| Customer enquiries | Implemented |
| Quotation management | Implemented |
| Order tracking | Implemented |
| Feedback and ratings | Implemented |
| REST API integration | Implemented |
| Postman testing | Completed |
| Automated testing | 13 tests passed |
| Notification integration | Delivery verification pending |
| Android release signing | Pending |
| Beta testing | Pending |
| Store deployment | Pending |

---

## 22. Future Enhancements

- Online payment gateway integration
- Courier and shipment tracking integration
- Automated invoice generation
- Inventory management
- Product comparison
- Advanced sales analytics
- Cloud-hosted notification backend
- Additional accessibility improvements

---

## 23. Security and Privacy

- Authentication is handled through Firebase Authentication.
- Role-based permissions restrict administrative operations.
- Firestore Security Rules control database access.
- Customer data is restricted according to user permissions.
- Passwords are not stored in application profile documents.
- Private service account credentials must not be committed.
- Android signing credentials must remain outside Git.
- Production deployment requires a final security and privacy review.

---

## 24. Developer

**Isha Dave**

Marwadi University

Semester 5

Flutter and Dart Application Development Project

---

## 25. Acknowledgements

- Arrow Kitchen Basket & Utility
- Omega Steel Products
- Marwadi University
- Flutter and Dart
- Firebase
- Postman

The product information and images used in this application
are based on the supplied Arrow electronic brochure.

---

## 26. Usage and Ownership

This project was developed for academic evaluation and
potential business use.

The Arrow brand, product images and catalogue information
belong to their respective owners.

Commercial distribution and public reuse of business assets
require appropriate authorization.

---

**Arrow – A place for everything. A kitchen made for you.**
