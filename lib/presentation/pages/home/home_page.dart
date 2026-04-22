import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../widgets/cute_prompt.dart';
import '../../providers/restaurant_provider.dart';
import '../../providers/auth_provider.dart';
import '../../../domain/entities/user_entity.dart';
import '../../widgets/restaurant_card.dart';
import '../../../data/datasources/mock_data.dart';
import '../ai/ai_assistant_page.dart';
import '../search/map_search_page.dart';
import '../auth/login_page.dart';
import '../../providers/user_history_provider.dart';
import '../../providers/expense_provider.dart';
import 'package:google_fonts/google_fonts.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  String? _selectedCuisine;
  String? _selectedPrice;
  final List<String> _selectedFacilities = [];
  bool _isFiltering = false;

  @override
  void initState() {
    super.initState();
    _checkUserIntent();
  }

  void _checkUserIntent() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final history = context.read<UserHistoryProvider>();
      if (history.shouldShowPopup && mounted) {
        _showIntentPopup(history.lastSearchQuery!);
      }
    });
  }

  void _showIntentPopup(String query) {
    CutePrompt.show(
      context: context,
      emoji: '🍜',
      title: 'Bé ơi, có phải vừa rồi bạn đã ăn "$query" không?',
      message: 'Ghi chép lại chi phí vào Hũ chi tiêu để kiểm soát tài chính tốt hơn nhé! ✨',
      confirmLabel: 'Đúng rồi, thêm ngay!',
      onCancel: () {
        Navigator.pop(context);
        context.read<UserHistoryProvider>().snoozePopup();
      },
      onConfirm: () {
        Navigator.pop(context);
        context.read<UserHistoryProvider>().markPopupAsShown();
        _showAddExpenseForm(query);
      },
    );
  }

  void _showAddExpenseForm(String category) {
    final amountController = TextEditingController();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text('Ghi chép cho bữa "$category" 📝', style: GoogleFonts.quicksand(fontWeight: FontWeight.bold)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: amountController,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: 'Số tiền (VNĐ)',
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Hủy')),
          ElevatedButton(
            onPressed: () {
              final amount = double.tryParse(amountController.text) ?? 0;
              if (amount > 0) {
                context.read<ExpenseProvider>().addExpense(amount, category, 'Ăn theo ý định');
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

  @override
  Widget build(BuildContext context) {
    final restaurantProvider = context.watch<RestaurantProvider>();
    final user = context.read<AuthProvider>().currentUser;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Foody App', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20)),
        actions: [
          if (user?.role == UserRole.admin)
            IconButton(
              icon: const Icon(Icons.cloud_download, color: Colors.blue),
              tooltip: 'Khởi tạo dữ liệu mẫu',
              onPressed: () => restaurantProvider.seedData(MockData.restaurants),
            ),
          IconButton(
            icon: const Icon(Icons.map_outlined),
            tooltip: 'Xem bản đồ',
            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const MapSearchPage())),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () => restaurantProvider.fetchRestaurants(),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Chào ${user?.name ?? 'Bạn'},', style: const TextStyle(fontSize: 16, color: Colors.grey)),
                      const Text('Hôm nay bạn\nmuốn ăn gì?', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
                    ],
                  ),
                  IconButton(
                    onPressed: _showFilterDialog,
                    icon: Icon(Icons.tune, color: _isFiltering ? Colors.red : Colors.grey, size: 28),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              // Category Buttons
              SizedBox(
                height: 100,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  children: [
                    _buildCategoryItem(Icons.restaurant, 'Tất cả', _selectedCuisine == null),
                    _buildCategoryItem(Icons.ramen_dining, 'Phở', _selectedCuisine == 'Phở'),
                    _buildCategoryItem(Icons.local_fire_department, 'Nướng', _selectedCuisine == 'Nướng'),
                    _buildCategoryItem(Icons.local_cafe, 'Cafe', _selectedCuisine == 'Cafe'),
                    _buildCategoryItem(Icons.fastfood, 'Ăn vặt', _selectedCuisine == 'Ăn vặt'),
                  ],
                ),
              ),
              const SizedBox(height: 32),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                   Text(
                    _isFiltering ? 'Kết quả tìm kiếm' : 'Gợi ý cho bạn',
                    style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  if (_isFiltering)
                    TextButton(onPressed: _clearFilter, child: const Text('Xóa lọc', style: TextStyle(color: Colors.red))),
                ],
              ),
              const SizedBox(height: 16),
              if (restaurantProvider.isLoading)
                const Center(child: CircularProgressIndicator())
              else if (restaurantProvider.filteredRestaurants.isEmpty && _isFiltering)
                const Center(child: Text('Không tìm thấy quán phù hợp.'))
              else
                ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: _isFiltering ? restaurantProvider.filteredRestaurants.length : restaurantProvider.getPersonalizedSuggestions(user?.id).length,
                  itemBuilder: (context, index) {
                    final restaurant = _isFiltering 
                        ? restaurantProvider.filteredRestaurants[index]
                        : restaurantProvider.getPersonalizedSuggestions(user?.id)[index];
                    return RestaurantCard(restaurant: restaurant);
                  },
                ),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AiAssistantPage())),
        backgroundColor: const Color(0xFFEE2624),
        child: const Icon(Icons.auto_awesome, color: Colors.white),
      ),
    );
  }

  void _clearFilter() {
    setState(() {
      _isFiltering = false;
      _selectedCuisine = null;
      _selectedPrice = null;
      _selectedFacilities.clear();
    });
    context.read<RestaurantProvider>().filter(); // Reset
  }

  void _showFilterDialog() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Container(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Bộ lọc nâng cao', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 24),
                  const Text('Chọn loại hình ẩm thực', style: TextStyle(fontWeight: FontWeight.bold)),
                  Wrap(
                    spacing: 8,
                    children: ['Phở', 'Bún chả', 'Nướng', 'Lẩu', 'Cafe', 'Ăn vặt', 'Bánh mì'].map((c) {
                      return ChoiceChip(
                        label: Text(c),
                        selected: _selectedCuisine == c,
                        onSelected: (val) => setModalState(() => _selectedCuisine = val ? c : null),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 16),
                  const Text('Chọn mức giá', style: TextStyle(fontWeight: FontWeight.bold)),
                  Wrap(
                    spacing: 8,
                    children: ['Dưới 100k', '100k-300k', 'Trên 500k'].map((p) {
                      return ChoiceChip(
                        label: Text(p),
                        selected: _selectedPrice == p,
                        onSelected: (val) => setModalState(() => _selectedPrice = val ? p : null),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 24),
                  ElevatedButton(
                    onPressed: () {
                      setState(() => _isFiltering = true);
                      context.read<RestaurantProvider>().filter(
                        cuisine: _selectedCuisine,
                        price: _selectedPrice,
                      );
                      Navigator.pop(context);
                    },
                    style: ElevatedButton.styleFrom(minimumSize: const Size(double.infinity, 50)),
                    child: const Text('ÁP DỤNG'),
                  ),
                  const SizedBox(height: 16),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildCategoryItem(IconData icon, String label, bool isSelected) {
    return GestureDetector(
      onTap: () {
        setState(() {
          if (label == 'Tất cả') {
            _clearFilter();
          } else {
            _selectedCuisine = label;
            _isFiltering = true;
            context.read<RestaurantProvider>().filter(cuisine: label);
          }
        });
      },
      child: Container(
        width: 80,
        margin: const EdgeInsets.only(right: 16),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: isSelected ? const Color(0xFFEE2624) : Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [if (!isSelected) BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10)],
              ),
              child: Icon(icon, color: isSelected ? Colors.white : Colors.grey[700]),
            ),
            const SizedBox(height: 8),
            Text(label, style: TextStyle(fontSize: 12, fontWeight: isSelected ? FontWeight.bold : FontWeight.normal, color: isSelected ? const Color(0xFFEE2624) : Colors.grey[700])),
          ],
        ),
      ),
    );
  }
}
