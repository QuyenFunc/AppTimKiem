import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import '../../../domain/entities/restaurant_entity.dart';
import '../../../domain/entities/review_entity.dart';
import '../../providers/restaurant_provider.dart';
import '../../providers/auth_provider.dart';
import '../../../core/services/ai_service.dart';
import '../../../data/models/review_model.dart';
import '../../providers/user_history_provider.dart';
import '../../providers/expense_provider.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../widgets/cute_prompt.dart';

class DetailPage extends StatefulWidget {
  final RestaurantEntity restaurant;

  const DetailPage({super.key, required this.restaurant});

  @override
  State<DetailPage> createState() => _DetailPageState();
}

class _DetailPageState extends State<DetailPage> {
  String? _summary;
  bool _isSummarizing = true;
  final _aiService = AiService();

  @override
  void initState() {
    super.initState();
    _summarize();
    
    // Log intent
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<UserHistoryProvider>().setLastVisitedCategory(
        widget.restaurant.cuisineType ?? widget.restaurant.name
      );
    });
  }

  void _summarize() async {
    final summary = await _aiService.summarizeReviews(widget.restaurant.reviews);
    if (mounted) {
      setState(() {
        _summary = summary;
        _isSummarizing = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: DefaultTabController(
        length: 2,
        child: NestedScrollView(
          headerSliverBuilder: (context, innerBoxIsScrolled) {
            return [
              SliverAppBar(
                expandedHeight: 250,
                pinned: true,
                flexibleSpace: FlexibleSpaceBar(
                  background: Image.network(
                    widget.restaurant.imageUrl,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Container(
                      color: Colors.grey[200],
                      child: const Icon(Icons.restaurant, size: 80, color: Colors.grey),
                    ),
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              widget.restaurant.name,
                              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: Colors.amber[100],
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              '★ ${widget.restaurant.rating.toStringAsFixed(1)}',
                              style: const TextStyle(fontWeight: FontWeight.bold),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(widget.restaurant.address, style: const TextStyle(color: Colors.grey)),
                      const SizedBox(height: 12),
                      
                      // Hiển thị Tags mới nếu có
                      Wrap(
                        spacing: 8,
                        children: [
                          if (widget.restaurant.cuisineType != null) 
                            _buildTag(widget.restaurant.cuisineType!, Colors.blue),
                          if (widget.restaurant.priceRange != null) 
                            _buildTag(widget.restaurant.priceRange!, Colors.green),
                          if (widget.restaurant.parkingType != null) 
                            _buildTag('🅿️ ${widget.restaurant.parkingType}', Colors.orange),
                        ],
                      ),
                      
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          const Icon(Icons.access_time, size: 16, color: Colors.green),
                          const SizedBox(width: 4),
                          Text(widget.restaurant.openingHours ?? 'N/A', style: const TextStyle(color: Colors.green)),
                        ],
                      ),
                      const SizedBox(height: 20),
                      const Text('Vị trí nhà hàng', style: TextStyle(fontWeight: FontWeight.bold)),
                      const SizedBox(height: 10),
                      SizedBox(
                        height: 150,
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: FlutterMap(
                            options: MapOptions(
                              initialCenter: LatLng(widget.restaurant.latitude, widget.restaurant.longitude),
                              initialZoom: 15.0,
                            ),
                            children: [
                              TileLayer(
                                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                                userAgentPackageName: 'com.quyenfunc.foody.foody_app',
                              ),
                              MarkerLayer(
                                markers: [
                                  Marker(
                                    point: LatLng(widget.restaurant.latitude, widget.restaurant.longitude),
                                    child: const Icon(Icons.location_on, color: Colors.red, size: 30),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),
                      // Nút Check-in mới
                      SizedBox(
                        width: double.infinity,
                        height: 50,
                        child: ElevatedButton.icon(
                          onPressed: () => _handleCheckIn(context),
                          icon: const Icon(Icons.location_on, color: Colors.white),
                          label: Text(
                            'Check-in tại đây',
                            style: GoogleFonts.quicksand(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.orangeAccent,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                            elevation: 2,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              SliverPersistentHeader(
                pinned: true,
                delegate: _SliverAppBarDelegate(
                  const TabBar(
                    tabs: [
                      Tab(text: 'Thực đơn'),
                      Tab(text: 'Đánh giá'),
                    ],
                    labelColor: Colors.red,
                    unselectedLabelColor: Colors.grey,
                    indicatorColor: Colors.red,
                  ),
                ),
              ),
            ];
          },
          body: TabBarView(
            children: [
              _buildMenuTab(),
              _buildReviewTab(context),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddReviewDialog(context),
        label: const Text('Viết đánh giá'),
        icon: const Icon(Icons.rate_review),
        backgroundColor: Colors.red,
      ),
    );
  }

  Widget _buildTag(String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(12)),
      child: Text(label, style: TextStyle(color: color, fontSize: 12, fontWeight: FontWeight.bold)),
    );
  }

  Widget _buildMenuTab() {
    if (widget.restaurant.menu.isEmpty) {
      return const Center(child: Text('Chưa có thông tin thực đơn.'));
    }
    return ListView.builder(
      padding: const EdgeInsets.all(20),
      itemCount: widget.restaurant.menu.length,
      itemBuilder: (context, index) {
        final item = widget.restaurant.menu[index];
        return Card(
          margin: const EdgeInsets.only(bottom: 16),
          child: ListTile(
            leading: SizedBox(
              width: 60,
              height: 60,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Image.network(
                  item.imageUrl,
                  width: 60,
                  height: 60,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => Container(
                    color: Colors.grey[200],
                    child: const Icon(Icons.fastfood, size: 30, color: Colors.grey),
                  ),
                ),
              ),
            ),
            title: Text(item.name, style: const TextStyle(fontWeight: FontWeight.bold)),
            subtitle: Text(item.description),
            trailing: Text(
              '${item.price.toInt()}đ',
              style: const TextStyle(color: Colors.red, fontWeight: FontWeight.bold),
            ),
          ),
        );
      },
    );
  }

  Widget _buildReviewTab(BuildContext context) {
    final reviews = widget.restaurant.reviews;
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        // AI SUMMARY SECTION
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.blue[50],
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.blue[100]!),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(Icons.auto_awesome, color: Colors.blue),
                  const SizedBox(width: 8),
                  const Text('AI Tóm tắt đánh giá', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Colors.blue)),
                  const Spacer(),
                  if (_isSummarizing)
                    const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
                ],
              ),
              if (!_isSummarizing && _summary != null) ...[
                const SizedBox(height: 8),
                Text(_summary!, style: const TextStyle(fontSize: 14, fontStyle: FontStyle.italic)),
              ],
            ],
          ),
        ),
        const SizedBox(height: 24),
        if (reviews.isEmpty)
          const Center(child: Text('Chưa có đánh giá nào.'))
        else
          ...reviews.map((review) => _buildReviewItem(review)),
      ],
    );
  }

  Widget _buildReviewItem(ReviewEntity review) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            CircleAvatar(child: Text(review.user.name[0])),
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(review.user.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                Text(
                  '★ ${review.rating}',
                  style: const TextStyle(color: Colors.amber, fontSize: 12),
                ),
              ],
            ),
            const Spacer(),
            Text(
              '${review.createdAt.day}/${review.createdAt.month}/${review.createdAt.year}',
              style: const TextStyle(color: Colors.grey, fontSize: 12),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Text(review.comment),
        if (review.imageUrl != null && review.imageUrl!.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: review.imageUrl!.startsWith('http') 
                ? Image.network(review.imageUrl!, height: 150, width: double.infinity, fit: BoxFit.cover)
                : Image.file(File(review.imageUrl!), height: 150, width: double.infinity, fit: BoxFit.cover),
            ),
          ),
        const Divider(height: 32),
      ],
    );
  }

  void _handleCheckIn(BuildContext context) {
    CutePrompt.show(
      context: context,
      emoji: '🌸',
      title: 'Bé ơi, bạn đang ở ${widget.restaurant.name}?',
      message: 'Thêm ngay chi phí vào Hũ chi tiêu để không bị "viêm màng túi" cuối tháng nhé! ✨',
      confirmLabel: 'Thêm chi tiêu',
      onCancel: () => Navigator.pop(context),
      onConfirm: () {
        Navigator.pop(context);
        _showAddExpenseForm(context);
      },
    );
  }

  void _showAddExpenseForm(BuildContext context) {
    final amountController = TextEditingController();
    final category = widget.restaurant.cuisineType ?? 'Ăn uống';
    final restaurantName = widget.restaurant.name;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text('Ghi chép chi tiêu 📝', style: GoogleFonts.quicksand(fontWeight: FontWeight.bold)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: amountController,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: 'Số tiền (VNĐ)',
                hintText: 'Ví dụ: 200000',
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
            const SizedBox(height: 10),
            Text('Danh mục: $category', style: const TextStyle(color: Colors.grey)),
            Text('Ghi chú: $restaurantName', style: const TextStyle(color: Colors.grey)),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Hủy')),
          ElevatedButton(
            onPressed: () {
              final amount = double.tryParse(amountController.text) ?? 0;
              if (amount > 0) {
                context.read<ExpenseProvider>().addExpense(amount, category, restaurantName);
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Đã thêm vào Hũ chi tiêu! 💰'), backgroundColor: Colors.pinkAccent),
                );
              }
            },
            child: const Text('Lưu lại'),
          ),
        ],
      ),
    );
  }

  void _showAddReviewDialog(BuildContext context) {
    final commentController = TextEditingController();
    double rating = 5.0;
    XFile? pickedImage;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: const Text('Thêm đánh giá'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(5, (index) {
                    return IconButton(
                      icon: Icon(index < rating ? Icons.star : Icons.star_border, color: Colors.amber),
                      onPressed: () => setState(() => rating = index + 1.0),
                    );
                  }),
                ),
                TextField(
                  controller: commentController,
                  decoration: const InputDecoration(hintText: 'Nhập nhận xét của bạn...'),
                  maxLines: 3,
                ),
                const SizedBox(height: 16),
                if (pickedImage != null)
                  Stack(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: Image.file(File(pickedImage!.path), height: 100, width: double.infinity, fit: BoxFit.cover),
                      ),
                      Positioned(
                        right: 0,
                        child: IconButton(
                          icon: const Icon(Icons.close, color: Colors.white),
                          onPressed: () => setState(() => pickedImage = null),
                        ),
                      ),
                    ],
                  )
                else
                  TextButton.icon(
                    onPressed: () async {
                      final img = await ImagePicker().pickImage(source: ImageSource.gallery);
                      if (img != null) setState(() => pickedImage = img);
                    },
                    icon: const Icon(Icons.add_a_photo),
                    label: const Text('Thêm ảnh chụp'),
                  ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text('Hủy')),
            ElevatedButton(
              onPressed: () {
                final user = context.read<AuthProvider>().currentUser;
                if (user != null) {
                  final review = ReviewModel(
                    id: DateTime.now().millisecondsSinceEpoch.toString(),
                    user: user,
                    rating: rating,
                    comment: commentController.text,
                    createdAt: DateTime.now(),
                    imageUrl: pickedImage?.path,
                  );
                  context.read<RestaurantProvider>().addReview(widget.restaurant.id, review);
                  Navigator.pop(context);
                }
              },
              child: const Text('Gửi'),
            ),
          ],
        ),
      ),
    );
  }
}

class _SliverAppBarDelegate extends SliverPersistentHeaderDelegate {
  _SliverAppBarDelegate(this._tabBar);

  final TabBar _tabBar;

  @override
  double get minExtent => _tabBar.preferredSize.height;
  @override
  double get maxExtent => _tabBar.preferredSize.height;

  @override
  Widget build(BuildContext context, double shrinkOffset, bool overlapsContent) {
    return Container(
      color: Colors.white,
      child: _tabBar,
    );
  }

  @override
  bool shouldRebuild(_SliverAppBarDelegate oldDelegate) {
    return false;
  }
}


