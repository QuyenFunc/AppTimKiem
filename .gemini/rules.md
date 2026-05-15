# Foody App — Project Rules & Conventions

## 📋 Tổng Quan Dự Án

**Tên dự án:** Foody App — Ứng dụng Tìm Kiếm Dịch Vụ Ăn Uống  
**Loại dự án:** Đồ án tốt nghiệp  
**Nền tảng:** Flutter (Dart) — Cross-platform Mobile App  
**Backend:** Firebase (Realtime Database + Authentication)  
**AI Integration:** OpenRouter API (Google Gemini models)  
**Ngôn ngữ giao diện:** Tiếng Việt  
**Package name:** `com.quyenfunc.foody.foody_app`

---

## 🏗️ Kiến Trúc — Clean Architecture

Dự án tuân theo mô hình **Clean Architecture** với 4 layer chính:

```
lib/
├── core/              # Hạ tầng cốt lõi, dùng chung toàn app
│   ├── services/      # Dịch vụ bên ngoài (AI, API,...)
│   └── theme/         # Theme, màu sắc, typography
├── domain/            # Business Logic — KHÔNG phụ thuộc framework
│   ├── entities/      # Entity thuần (immutable data classes)
│   ├── repositories/  # Abstract repository interfaces
│   └── usecases/      # Use case (1 class = 1 chức năng)
├── data/              # Data Layer — Triển khai cụ thể
│   ├── models/        # Model kế thừa Entity + fromJson/toJson
│   ├── repositories/  # Implement abstract repositories
│   └── datasources/   # Mock data, local data
├── presentation/      # UI Layer
│   ├── pages/         # Các trang màn hình (theo feature folder)
│   ├── providers/     # State management (ChangeNotifier)
│   └── widgets/       # Widget tái sử dụng
└── main.dart          # Entry point
```

### Quy tắc Layer

1. **Domain Layer** KHÔNG được import bất kỳ package Flutter/Firebase nào. Chỉ dùng Dart thuần.
2. **Data Layer** implement các abstract class từ Domain Layer.
3. **Presentation Layer** chỉ tương tác với Domain thông qua Provider/UseCase.
4. **Dependency flow:** `presentation → domain ← data`. Data và Presentation không bao giờ import lẫn nhau trực tiếp.

---

## 📁 Quy Tắc Đặt Tên File

| Loại | Quy tắc | Ví dụ |
|---|---|---|
| **Entity** | `{tên}_entity.dart` | `restaurant_entity.dart` |
| **Model** | `{tên}_model.dart` | `restaurant_model.dart` |
| **Repository (abstract)** | `{tên}_repository.dart` | `auth_repository.dart` |
| **Repository (Firebase RT)** | `rt_{tên}_repository.dart` | `rt_auth_repository.dart` |
| **Repository (Firestore)** | `firebase_{tên}_repository.dart` | `firebase_auth_repository.dart` |
| **Repository (Mock)** | `mock_{tên}_repository.dart` | `mock_restaurant_repository.dart` |
| **UseCase** | `{hành_động}_usecase.dart` | `get_restaurants_usecase.dart` |
| **Provider** | `{tên}_provider.dart` | `restaurant_provider.dart` |
| **Page** | `{tên}_page.dart` | `home_page.dart`, `detail_page.dart` |
| **Widget** | `{tên}.dart` hoặc `{mô_tả}.dart` | `restaurant_card.dart`, `cute_prompt.dart` |
| **Service** | `{tên}_service.dart` | `ai_service.dart` |

### Tổ chức thư mục Pages

Các page được nhóm theo **feature folder**:

```
pages/
├── auth/       # Đăng nhập, đăng ký
├── home/       # Trang chủ, navigation
├── search/     # Tìm kiếm, bản đồ
├── detail/     # Chi tiết nhà hàng
├── admin/      # Quản trị (chỉ admin)
├── profile/    # Trang cá nhân
└── ai/         # Trợ lý AI
```

---

## 🧩 Quy Tắc Viết Code

### Entity (Domain Layer)

- Dùng `final` cho tất cả fields (immutable).
- Dùng **named parameters** với `required` cho các field bắt buộc.
- KHÔNG có method `fromJson`/`toJson` — chỉ ở Model.
- Có thể dùng `const` constructor khi phù hợp.

```dart
class RestaurantEntity {
  final String id;
  final String name;
  final List<String> facilities;

  RestaurantEntity({
    required this.id,
    required this.name,
    this.facilities = const [],
  });
}
```

### Model (Data Layer)

- **Kế thừa** Entity tương ứng bằng `extends`.
- Dùng `super.fieldName` syntax cho constructor.
- Bắt buộc có `factory fromJson(Map<String, dynamic> json)` và `Map<String, dynamic> toJson()`.
- Xử lý null-safety khi parse JSON: dùng `?? defaultValue`, `as num).toDouble()`.

```dart
class RestaurantModel extends RestaurantEntity {
  RestaurantModel({required super.id, required super.name, super.facilities});

  factory RestaurantModel.fromJson(Map<String, dynamic> json) {
    return RestaurantModel(
      id: json['id'],
      name: json['name'],
      facilities: List<String>.from(json['facilities'] ?? []),
    );
  }

  Map<String, dynamic> toJson() => {'id': id, 'name': name, 'facilities': facilities};
}
```

### Repository (Domain Layer — Abstract)

- Định nghĩa **abstract class** với các method trả về `Future`.
- KHÔNG chứa logic implementation.

```dart
abstract class RestaurantRepository {
  Future<List<RestaurantEntity>> getRestaurants();
  Future<void> addRestaurant(RestaurantEntity restaurant);
}
```

### Repository (Data Layer — Implementation)

- `implements` abstract class từ Domain.
- Prefix `Realtime` cho Firebase Realtime Database, `Firebase` cho Firestore, `Mock` cho mock.
- Sử dụng `DatabaseReference` trực tiếp (không qua datasource trung gian).

```dart
class RealtimeRestaurantRepository implements RestaurantRepository {
  final DatabaseReference _dbRef = FirebaseDatabase.instance.ref('restaurants');
  // ...
}
```

### Provider (Presentation Layer)

- Kế thừa `ChangeNotifier`.
- State fields dùng prefix `_` (private), expose qua getters.
- Mỗi async operation phải set `_isLoading = true/false` và gọi `notifyListeners()`.
- Nhận Repository qua **constructor injection**.

```dart
class RestaurantProvider extends ChangeNotifier {
  final RestaurantRepository repository;
  List<RestaurantEntity> _restaurants = [];
  bool _isLoading = false;

  RestaurantProvider(this.repository);

  List<RestaurantEntity> get restaurants => _restaurants;
  bool get isLoading => _isLoading;

  Future<void> fetchRestaurants() async {
    _isLoading = true;
    notifyListeners();
    _restaurants = await repository.getRestaurants();
    _isLoading = false;
    notifyListeners();
  }
}
```

### Pages & Widgets (Presentation Layer)

- Dùng `StatefulWidget` khi có local state (filters, controllers...).
- Dùng `StatelessWidget` khi chỉ đọc dữ liệu từ Provider.
- Truy cập Provider qua `context.watch<T>()` (rebuild khi data thay đổi) hoặc `context.read<T>()` (đọc 1 lần).
- Dùng `const` constructor khi có thể: `const MyWidget({super.key})`.
- Widget nhận dữ liệu qua constructor, KHÔNG tự fetch.

---

## 🎨 UI & Design System

### Theme

- **Primary Color:** `Color(0xFFEE2624)` — Foody Red
- **Secondary Color:** `Color(0xFF2E2E2E)` — Dark Grey
- **Background:** `Color(0xFFF8F8F8)` — Light Grey
- **Surface:** `Colors.white`
- **Text Theme:** Google Fonts — `Outfit` (mặc định), `Quicksand` (tiêu đề, nút)
- **Material Design:** Material 3 (`useMaterial3: true`)

### Quy tắc UI

1. **Border Radius:** Mặc định `12px` cho Card/Button/Input, `16px` cho Container lớn, `20-30px` cho Dialog/Prompt.
2. **Padding:** Mặc định `20px` cho body, `16px` cho Card content, `24px` cho Dialog.
3. **Spacing (SizedBox):** `8px` (nhỏ), `12px` (vừa), `16px` (chuẩn), `20-24px` (lớn), `32px` (section gap).
4. **Shadow:** `BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: Offset(0, 5))`.
5. **Image Error Handling:** Luôn dùng `errorBuilder` cho `Image.network`:
   ```dart
   errorBuilder: (_, __, ___) => Container(
     color: Colors.grey[200],
     child: const Icon(Icons.restaurant, size: 50, color: Colors.grey),
   ),
   ```
6. **Font chính cho tiêu đề:** `GoogleFonts.quicksand(fontWeight: FontWeight.bold)`
7. **Gradient chính:** `LinearGradient(colors: [Color(0xFFEE2624), Color(0xFFFF6B6B)])` — dùng cho card nổi bật.
8. **SnackBar:** Dùng `backgroundColor: Colors.pinkAccent` cho thông báo thành công.

---

## 🔐 Hệ Thống Phân Quyền

### User Roles

```dart
enum UserRole { user, admin }
```

| Role | Quyền hạn |
|---|---|
| `user` | Tìm kiếm, xem chi tiết, đánh giá, yêu thích, chi tiêu, AI chatbot |
| `admin` | Tất cả quyền user + CRUD nhà hàng + quản lý users + analytics + seed data |

### Phân quyền trong UI

- Sử dụng điều kiện `if (isAdmin)` trong `MainNavigation` để hiển thị/ẩn tab.
- Kiểm tra `user?.role == UserRole.admin` trước khi hiển thị nút admin.

---

## 🔥 Firebase Structure

### Database: Firebase Realtime Database

```
root/
├── restaurants/
│   ├── {restaurant_id}/
│   │   ├── id, name, address, imageUrl
│   │   ├── rating, reviewCount
│   │   ├── latitude, longitude
│   │   ├── openingHours, phoneNumber
│   │   ├── cuisineType, priceRange, origin
│   │   ├── parkingType, capacity
│   │   ├── facilities: [String]
│   │   ├── vibes: [String]
│   │   ├── dietaryTags: [String]
│   │   ├── menu: [{id, name, description, price, imageUrl}]
│   │   └── reviews: [{id, user: {...}, rating, comment, createdAt, imageUrl}]
├── users/
│   ├── {user_id}/
│   │   ├── id, name, email, avatarUrl
│   │   ├── role: 'user' | 'admin'
│   │   └── favoriteIds: [String]
├── expenses/
│   ├── {user_id}/
│   │   ├── {expense_id}/
│   │   │   ├── amount, category, note, createdAt
├── search_logs/
│   ├── {log_id}/
│   │   ├── query, timestamp
```

### Authentication: Firebase Auth

- Đăng nhập/đăng ký bằng **Email & Password**.
- User profile lưu song song trong Realtime Database tại `users/{uid}`.

---

## 📦 Dependencies Chính

| Package | Mục đích | Version |
|---|---|---|
| `provider` | State management | ^6.1.2 |
| `google_fonts` | Typography (Outfit, Quicksand) | ^6.2.1 |
| `font_awesome_flutter` | Icons bổ sung | ^10.7.0 |
| `intl` | Format tiền tệ VNĐ | ^0.19.0 |
| `flutter_map` | Bản đồ OpenStreetMap | ^7.0.2 |
| `latlong2` | Tọa độ GPS | ^0.9.1 |
| `firebase_core` | Firebase core | ^3.11.0 |
| `firebase_auth` | Authentication | ^5.5.0 |
| `firebase_database` | Realtime Database | ^11.1.8 |
| `cloud_firestore` | Firestore (có sẵn, chưa dùng chính) | ^5.6.3 |
| `image_picker` | Chọn ảnh từ gallery | ^1.1.2 |
| `http` | HTTP requests (cho AI API) | ^1.2.2 |

---

## 🤖 AI Integration

### Service: `AiService` (core/services/)

- **API:** OpenRouter (`https://openrouter.ai/api/v1`)
- **Model chính:** `google/gemini-2.0-flash-lite-001` (chat, tóm tắt)
- **Model vision:** `google/gemini-flash-1.5` (nhận diện món ăn)
- **3 chức năng AI:**
  1. `aiChatSearch()` — Trợ lý tìm kiếm thông minh (trả về JSON `{type, ids?, message}`)
  2. `summarizeReviews()` — Tóm tắt đánh giá bằng AI
  3. `recognizeFood()` — Nhận diện món ăn từ ảnh (base64)

### Quy tắc khi làm việc với AI

- Luôn trả về JSON format cho chat search.
- Có fallback message khi API lỗi.
- Dùng `temperature: 0.7` cho chatbot (tự nhiên hơn).
- System prompt phải chứa dữ liệu nhà hàng hiện có.

---

## 🧭 Navigation

### Cấu trúc Navigation

- **MainNavigation** dùng `BottomNavigationBar` với `IndexedStack` pattern.
- Các tab: Trang chủ → Tìm kiếm → [Quản trị (admin only)] → Cá nhân.
- Điều hướng chi tiết dùng `Navigator.push(MaterialPageRoute(...))`.
- Logout sử dụng `Navigator.pushAndRemoveUntil` để xóa toàn bộ stack.

---

## 🌐 Ngôn Ngữ & Nội Dung

- **Giao diện hoàn toàn bằng Tiếng Việt.**
- Labels, placeholder, messages, tooltips — tất cả tiếng Việt.
- Tên biến, class, method — tiếng Anh (theo chuẩn Dart).
- Comment trong code — tiếng Việt (đồ án tốt nghiệp).
- Format tiền: `NumberFormat.currency(locale: 'vi_VN', symbol: 'đ')`.

---

## ✅ Checklist Khi Tạo Feature Mới

1. [ ] Tạo **Entity** trong `domain/entities/` (immutable, Dart thuần)
2. [ ] Tạo **Model** trong `data/models/` (extends Entity + fromJson/toJson)
3. [ ] Định nghĩa **Repository interface** trong `domain/repositories/`
4. [ ] Implement **Repository** trong `data/repositories/` (prefix `rt_` cho Realtime DB)
5. [ ] Tạo **Provider** trong `presentation/providers/` (extends ChangeNotifier)
6. [ ] Đăng ký Provider trong `main.dart` → `MultiProvider`
7. [ ] Tạo **Page** trong `presentation/pages/{feature}/`
8. [ ] Cập nhật **Navigation** nếu cần thêm tab
9. [ ] Xử lý **loading state** và **error handling**
10. [ ] UI tuân theo **Design System** (borderRadius, padding, fonts, colors)

---

## ⚠️ Lưu Ý Quan Trọng

1. **KHÔNG hardcode Firebase references** — Dùng abstract repository.
2. **KHÔNG dùng `setState` cho global state** — Dùng Provider.
3. **KHÔNG bỏ qua error handling** cho Image.network — Luôn có `errorBuilder`.
4. **KHÔNG import trực tiếp** giữa `data/` và `presentation/` — Đi qua `domain/`.
5. **Luôn check `mounted`** trước khi gọi `setState` hoặc show SnackBar trong async callback.
6. **Luôn dùng `const`** cho widget không thay đổi để tối ưu performance.
7. **Rating trung bình** được tính lại khi thêm review: `(oldRating * oldCount + newRating) / (oldCount + 1)`.
8. **Bản đồ** dùng OpenStreetMap (miễn phí), KHÔNG dùng Google Maps.
9. **API Key** của AI service nằm trực tiếp trong code (chấp nhận cho đồ án, production cần env).

---

## 🔄 State Management Flow

```
User Action → Provider method → Repository method → Firebase
                    ↓
            notifyListeners()
                    ↓
        Consumer/context.watch rebuild UI
```

### Provider Registration (main.dart)

```dart
MultiProvider(
  providers: [
    ChangeNotifierProvider(create: (_) => AuthProvider(authRepository)),
    ChangeNotifierProvider(create: (_) => AiProvider()),
    ChangeNotifierProvider(create: (_) => UserHistoryProvider()),
    ChangeNotifierProxyProvider<AuthProvider, ExpenseProvider>(...),
    ChangeNotifierProvider(create: (_) => AnalyticsProvider()),
    ChangeNotifierProvider(create: (_) => RestaurantProvider(repo)..fetchRestaurants()),
  ],
)
```

- Dùng `ChangeNotifierProxyProvider` khi Provider phụ thuộc Provider khác (ví dụ: `ExpenseProvider` cần `AuthProvider`).
- Gọi `..fetchRestaurants()` cascade khi khởi tạo để load data ngay.
