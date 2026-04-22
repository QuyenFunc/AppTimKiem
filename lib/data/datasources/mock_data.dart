import '../models/restaurant_model.dart';
import '../models/menu_item_model.dart';
import '../models/user_model.dart';
import '../models/review_model.dart';
import '../../domain/entities/user_entity.dart';
import 'dart:math';

class MockData {
  static final List<UserModel> users = [
    UserModel(id: 'u1', name: 'Admin Hệ Thống', email: 'admin@foody.vn', role: UserRole.admin, favoriteIds: []),
    UserModel(id: 'u2', name: 'Trần Thị Mai', email: 'mai@gmail.com', role: UserRole.user, favoriteIds: []),
    UserModel(id: 'u3', name: 'Lê Văn Tám', email: 'tam@gmail.com', role: UserRole.user, favoriteIds: []),
    UserModel(id: 'u4', name: 'Phạm Minh Đức', email: 'duc@gmail.com', role: UserRole.user, favoriteIds: []),
    UserModel(id: 'u5', name: 'Hoàng Thanh Hương', email: 'huong@gmail.com', role: UserRole.user, favoriteIds: []),
    UserModel(id: 'u6', name: 'Đặng Quốc Bảo', email: 'bao@gmail.com', role: UserRole.user, favoriteIds: []),
    UserModel(id: 'u7', name: 'Bùi Thị Lan', email: 'lan@gmail.com', role: UserRole.user, favoriteIds: []),
  ];

  static final List<String> _comments = [
    'Đồ ăn ở đây rất ngon, vị đậm đà, chuẩn vị Hà Nội.',
    'Không gian quán hơi chật nhưng phục vụ rất nhiệt tình.',
    'Giá hơi cao so với mặt bằng chung nhưng chất lượng xứng đáng.',
    'Mình sẽ quay lại đây cùng gia đình, con mình rất thích món này.',
    'Phục vụ hơi chậm vào giờ cao điểm, cần cải thiện.',
    'Quán sạch sẽ, view đẹp, đồ uống cũng rất ổn.',
    'Nước lẩu hơi nhạt, mình phải gọi thêm gia vị.',
    'Món ăn trình bày đẹp mắt, chụp ảnh sống ảo cực chất.',
    'Chỗ để xe hơi bất tiện, phải gửi xe ở ngoài.',
    'Mọi thứ đều hoàn hảo, 10 điểm cho chất lượng!',
  ];

  static List<ReviewModel> _genReviews(int count) {
    final rand = Random();
    return List.generate(count, (index) {
      final user = users[rand.nextInt(users.length)];
      return ReviewModel(
        id: 'rev_${rand.nextInt(100000)}',
        user: user,
        rating: 4.0 + rand.nextDouble(),
        comment: _comments[rand.nextInt(_comments.length)],
        createdAt: DateTime.now().subtract(Duration(days: rand.nextInt(30))),
      );
    });
  }

  static List<MenuItemModel> _genMenu(String category, String resId) {
    final rand = Random();
    
    // Links từ người dùng cung cấp (1b, 2a, 3a)
    final pizzaMenuImages = [
      'https://images.unsplash.com/photo-1513104890138-7c749659a591?q=80&w=800',
      'https://images.unsplash.com/photo-1565299624946-b28f40a0ae38?q=80&w=800',
      'https://images.unsplash.com/photo-1604382354936-07c5d9983bd3?q=80&w=800',
    ];
    final phoMenuImages = [
      'https://plus.unsplash.com/premium_photo-1691009755924-65b8a076df9b?q=80&w=700',
      'https://images.unsplash.com/photo-1582878826629-29b7ad1cdc43?q=80&w=700',
      'https://images.unsplash.com/photo-1590420882553-4f9150b71f92?q=80&w=700',
      'https://images.unsplash.com/photo-1533787761082-492a5b83e614?q=80&w=700',
    ];
    final cafeMenuImages = [
      'https://plus.unsplash.com/premium_photo-1674327105074-46dd8319164b?q=80&w=700',
      'https://plus.unsplash.com/premium_photo-1675435644687-562e8042b9db?q=80&w=700',
      'https://images.unsplash.com/photo-1509042239860-f550ce710b93?q=80&w=700',
      'https://images.unsplash.com/photo-1511920170033-f8396924c348?q=80&w=700',
    ];

    final menus = {
      'Phở': [
        {'n': 'Phở Bò Tái Lăn', 'p': 65000},
        {'n': 'Phở Bò Chín', 'p': 60000},
        {'n': 'Phở Gà Lá Chanh', 'p': 55000},
        {'n': 'Quẩy Giòn', 'p': 10000},
      ],
      'Pizza': [
        {'n': 'Pizza Hải Sản', 'p': 220000},
        {'n': 'Pizza Phô Mai', 'p': 180000},
        {'n': 'Mì Ý Sốt Bò Bằm', 'p': 140000},
        {'n': 'Salad Hoàng Đế', 'p': 90000},
      ],
      'Cafe': [
        {'n': 'Cà Phê Sữa Đá', 'p': 35000},
        {'n': 'Bạc Xỉu', 'p': 40000},
        {'n': 'Trà Đào Cam Sả', 'p': 50000},
        {'n': 'Bánh Tiramisu', 'p': 65000},
      ],
      'Nướng': [
        {'n': 'Ba Chỉ Bò Mỹ', 'p': 180000},
        {'n': 'Thăn Bò Úc', 'p': 250000},
        {'n': 'Nầm Heo Nướng', 'p': 120000},
      ],
    };

    final items = menus[category] ?? menus['Phở']!;
    final categoryImages = category == 'Pizza' ? pizzaMenuImages 
                         : category == 'Phở' ? phoMenuImages
                         : category == 'Cafe' ? cafeMenuImages 
                         : ['https://images.unsplash.com/photo-1544025162-d76694265947?q=80&w=400'];

    return items.asMap().entries.map((entry) {
      final i = entry.key;
      final e = entry.value;
      return MenuItemModel(
        id: '${resId}_m$i',
        name: e['n'] as String,
        description: 'Món ăn ngon đậm đà bản sắc.',
        price: (e['p'] as num).toDouble(),
        imageUrl: categoryImages[i % categoryImages.length],
      );
    }).toList();
  }

  static List<RestaurantModel> get restaurants {
    final rand = Random();
    final categories = ['Phở', 'Nướng', 'Pizza', 'Cafe', 'Lẩu', 'Bún chả', 'Ăn vặt', 'Cơm văn phòng'];
    final prices = ['Dưới 100k', '100k-300k', 'Trên 500k'];
    final parkings = ['Không có', 'Có chỗ để xe máy', 'Có bãi đỗ ô tô', 'Có hỗ trợ đỗ xe (Valet)'];
    final capacities = ['Phù hợp 1-2 người', 'Nhóm nhỏ (3-5 người)', 'Nhóm lớn (>10 người)', 'Tổ chức tiệc'];
    final vibes = ['Bình dân', 'Sang trọng', 'Yên tĩnh', 'Sôi động', 'Lãng mạn'];
    final facilities = ['Wi-Fi', 'Điều hòa', 'Ngoài trời', 'Phòng riêng', 'Ghế trẻ em'];

    // Links Profile từ người dùng cung cấp (1a, 2a, 3a)
    final pizzaProfiles = [
      'https://plus.unsplash.com/premium_vector-1730515692314-ba66a6869cc2?q=80&w=800',
      'https://plus.unsplash.com/premium_vector-1731576866464-b6d351e21cef?q=80&w=800',
      'https://images.unsplash.com/photo-1593504049359-74330189a345?q=80&w=800',
      'https://plus.unsplash.com/premium_vector-1730644528817-4b142f96c647?q=80&w=800',
    ];
    final phoProfiles = [
      'https://plus.unsplash.com/premium_photo-1691009755924-65b8a076df9b?q=80&w=800',
      'https://images.unsplash.com/photo-1582878826629-29b7ad1cdc43?q=80&w=800',
      'https://images.unsplash.com/photo-1590420882553-4f9150b71f92?q=80&w=800',
      'https://images.unsplash.com/photo-1533787761082-492a5b83e614?q=80&w=800',
    ];
    final cafeProfiles = [
      'https://plus.unsplash.com/premium_photo-1674327105074-46dd8319164b?q=80&w=800',
      'https://plus.unsplash.com/premium_photo-1675435644687-562e8042b9db?q=80&w=800',
      'https://images.unsplash.com/photo-1509042239860-f550ce710b93?q=80&w=800',
      'https://images.unsplash.com/photo-1511920170033-f8396924c348?q=80&w=800',
    ];

    return List.generate(60, (index) {
      final category = categories[index % categories.length];
      
      String profileUrl = 'https://images.unsplash.com/photo-1552566626-52f8b828add9?q=80&w=800';
      if (category == 'Pizza') profileUrl = pizzaProfiles[rand.nextInt(pizzaProfiles.length)];
      else if (category == 'Phở') profileUrl = phoProfiles[rand.nextInt(phoProfiles.length)];
      else if (category == 'Cafe') profileUrl = cafeProfiles[rand.nextInt(cafeProfiles.length)];

      return RestaurantModel(
        id: 'res_hanoi_$index',
        name: '${category} Hà Nội Street - Số ${index + 1}',
        address: '${index + 1} Đường Thanh Niên, Tây Hồ, Hà Nội',
        imageUrl: profileUrl,
        rating: 4.0 + rand.nextDouble(),
        reviewCount: 100 + rand.nextInt(5000),
        openingHours: '08:00 - 22:00',
        phoneNumber: '0987654$index',
        latitude: 21.0285 + rand.nextDouble() * 0.05,
        longitude: 105.7801 + rand.nextDouble() * 0.1,
        cuisineType: category,
        priceRange: prices[rand.nextInt(prices.length)],
        parkingType: parkings[rand.nextInt(parkings.length)],
        capacity: capacities[rand.nextInt(capacities.length)],
        facilities: [facilities[rand.nextInt(facilities.length)], facilities[rand.nextInt(facilities.length)]],
        vibes: [vibes[rand.nextInt(vibes.length)]],
        origin: 'Việt Nam',
        menu: _genMenu(category, 'res_$index'),
        reviews: _genReviews(5 + rand.nextInt(10)),
      );
    });
  }
}
