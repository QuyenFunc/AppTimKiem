import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../providers/auth_provider.dart';
import '../../providers/restaurant_provider.dart';
import '../../../domain/entities/restaurant_entity.dart';
import 'my_restaurant_page.dart';
import 'menu_management_page.dart';
import 'review_management_page.dart';
import '../admin/add_restaurant_page.dart';

class OwnerDashboardPage extends StatefulWidget {
  const OwnerDashboardPage({super.key});

  @override
  State<OwnerDashboardPage> createState() => _OwnerDashboardPageState();
}

class _OwnerDashboardPageState extends State<OwnerDashboardPage> {
  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().currentUser;
    final restaurantProvider = context.watch<RestaurantProvider>();
    
    // Tìm các quán ăn thuộc quyền sở hữu của user này
    final myRestaurants = restaurantProvider.restaurants.where((r) => r.ownerId == user?.id).toList();

    return Scaffold(
      appBar: AppBar(
        title: Text('Kênh Chủ Quán', style: GoogleFonts.quicksand(fontWeight: FontWeight.bold)),
        actions: [
          IconButton(
            icon: const Icon(Icons.add_business_outlined),
            tooltip: 'Đăng ký thêm quán',
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const AddRestaurantPage()),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.notifications_outlined),
            onPressed: () {},
          ),
        ],
      ),
      body: myRestaurants.isEmpty 
          ? _buildNoRestaurantView()
          : RefreshIndicator(
              onRefresh: () => restaurantProvider.fetchRestaurants(),
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildWelcomeHeader(user?.name ?? 'Chủ quán'),
                    const SizedBox(height: 24),
                    _buildStatsGrid(myRestaurants.first),
                    const SizedBox(height: 32),
                    _buildSectionHeader('Thao tác nhanh', Icons.bolt),
                    const SizedBox(height: 16),
                    _buildQuickActions(context, myRestaurants.first),
                    const SizedBox(height: 32),
                    _buildSectionHeader('Quán của tôi', Icons.storefront),
                    const SizedBox(height: 16),
                    _buildRestaurantCard(myRestaurants.first),
                    const SizedBox(height: 32),
                    _buildSectionHeader('Đánh giá gần đây', Icons.rate_review_outlined),
                    const SizedBox(height: 16),
                    _buildRecentReviews(myRestaurants.first),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildWelcomeHeader(String name) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Chào mừng trở lại,', style: TextStyle(fontSize: 16, color: Colors.grey[600])),
        Text(name, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
      ],
    );
  }

  Widget _buildStatsGrid(RestaurantEntity restaurant) {
    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: 2,
      mainAxisSpacing: 16,
      crossAxisSpacing: 16,
      childAspectRatio: 1.5,
      children: [
        _buildStatCard('Đánh giá', '${restaurant.reviewCount}', Icons.star, Colors.amber),
        _buildStatCard('Điểm số', restaurant.reviewCount > 0 ? restaurant.rating.toStringAsFixed(1) : 'Chưa có', Icons.assessment, Colors.blue),
        _buildStatCard('Lượt xem', '${restaurant.views}', Icons.visibility, Colors.green),
        _buildStatCard('Trạng thái', restaurant.status == 'open' ? 'Đang mở' : restaurant.status == 'busy' ? 'Bận' : 'Tạm đóng', Icons.info_outline, Colors.orange),
      ],
    );
  }

  Widget _buildStatCard(String title, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 4)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(title, style: TextStyle(color: Colors.grey[600], fontSize: 12)),
              Icon(icon, color: color, size: 16),
            ],
          ),
          Text(value, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  Widget _buildQuickActions(BuildContext context, RestaurantEntity restaurant) {
    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: 3,
      mainAxisSpacing: 16,
      crossAxisSpacing: 8,
      children: [
        _buildActionItem(context, 'Thực đơn', Icons.restaurant_menu, Colors.orange, () {
          Navigator.push(context, MaterialPageRoute(builder: (_) => MenuManagementPage(restaurant: restaurant)));
        }),
        _buildActionItem(context, 'Đánh giá', Icons.star_outline, Colors.amber, () {
          Navigator.push(context, MaterialPageRoute(builder: (_) => ReviewManagementPage(restaurant: restaurant)));
        }),
        _buildActionItem(context, 'Thống kê', Icons.bar_chart_outlined, Colors.purple, () {}),
      ],
    );
  }

  Widget _buildActionItem(BuildContext context, String label, IconData icon, Color color, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: color),
          ),
          const SizedBox(height: 4),
          Text(label, style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold), textAlign: TextAlign.center),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title, IconData icon) {
    return Row(
      children: [
        Icon(icon, size: 20, color: Colors.redAccent),
        const SizedBox(width: 8),
        Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
      ],
    );
  }

  Widget _buildRestaurantCard(RestaurantEntity restaurant) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 4)),
        ],
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Image.network(
              restaurant.imageUrl,
              width: 80,
              height: 80,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => Container(color: Colors.grey[200], width: 80, height: 80, child: const Icon(Icons.restaurant)),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(restaurant.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                const SizedBox(height: 4),
                Text(restaurant.address, style: TextStyle(color: Colors.grey[600], fontSize: 12), maxLines: 1, overflow: TextOverflow.ellipsis),
                const SizedBox(height: 8),
                TextButton(
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => AddRestaurantPage(restaurant: restaurant)),
                  ),
                  style: TextButton.styleFrom(
                    padding: EdgeInsets.zero,
                    minimumSize: Size.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  child: const Text('Chỉnh sửa thông tin', style: TextStyle(color: Colors.blue, fontSize: 12)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRecentReviews(RestaurantEntity restaurant) {
    if (restaurant.reviews.isEmpty) {
      return const Center(child: Padding(
        padding: EdgeInsets.all(20.0),
        child: Text('Chưa có đánh giá nào.'),
      ));
    }
    return Column(
      children: restaurant.reviews.take(3).map((review) => Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.grey[50],
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(radius: 12, child: Text(review.user.name[0], style: const TextStyle(fontSize: 10))),
                const SizedBox(width: 8),
                Text(review.user.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                const Spacer(),
                Text('★ ${review.rating}', style: const TextStyle(color: Colors.amber, fontSize: 12)),
              ],
            ),
            const SizedBox(height: 8),
            Text(review.comment, style: const TextStyle(fontSize: 12), maxLines: 2, overflow: TextOverflow.ellipsis),
          ],
        ),
      )).toList(),
    );
  }

  Widget _buildNoRestaurantView() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.storefront, size: 80, color: Colors.grey),
            const SizedBox(height: 24),
            const Text(
              'Bạn chưa có quán ăn nào trên hệ thống',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            const Text(
              'Hãy đăng ký quán ăn của bạn để bắt đầu kinh doanh ngay hôm nay!',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey),
            ),
            const SizedBox(height: 32),
            ElevatedButton(
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const AddRestaurantPage()),
              ),
              child: const Text('ĐĂNG KÝ QUÁN ĂN NGAY'),
            ),
          ],
        ),
      ),
    );
  }
}
