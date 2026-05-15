import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import '../../../domain/entities/restaurant_entity.dart';
import '../../../domain/entities/menu_item_entity.dart';
import '../../../data/models/menu_item_model.dart';
import '../../../data/models/restaurant_model.dart';
import '../../providers/restaurant_provider.dart';

class MenuManagementPage extends StatefulWidget {
  final RestaurantEntity restaurant;

  const MenuManagementPage({super.key, required this.restaurant});

  @override
  State<MenuManagementPage> createState() => _MenuManagementPageState();
}

class _MenuManagementPageState extends State<MenuManagementPage> {
  @override
  Widget build(BuildContext context) {
    final menu = widget.restaurant.menu;

    return Scaffold(
      appBar: AppBar(
        title: Text('Quản lý thực đơn', style: GoogleFonts.quicksand(fontWeight: FontWeight.bold)),
      ),
      body: menu.isEmpty
          ? _buildEmptyMenu()
          : ListView.builder(
              padding: const EdgeInsets.all(20),
              itemCount: menu.length,
              itemBuilder: (context, index) {
                final item = menu[index];
                return _buildMenuItemCard(item);
              },
            ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddItemDialog(context),
        label: const Text('Thêm món mới'),
        icon: const Icon(Icons.add),
        backgroundColor: Colors.redAccent,
      ),
    );
  }

  Widget _buildMenuItemCard(MenuItemEntity item) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      child: ListTile(
        contentPadding: const EdgeInsets.all(12),
        leading: ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: item.imageUrl.startsWith('http')
              ? Image.network(item.imageUrl, width: 65, height: 65, fit: BoxFit.cover, errorBuilder: (_, __, ___) => const Icon(Icons.fastfood))
              : Image.file(File(item.imageUrl), width: 65, height: 65, fit: BoxFit.cover),
        ),
        title: Row(
          children: [
            Expanded(child: Text(item.name, style: const TextStyle(fontWeight: FontWeight.bold))),
            if (!item.isAvailable)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(color: Colors.red[50], borderRadius: BorderRadius.circular(4)),
                child: const Text('Hết hàng', style: TextStyle(color: Colors.red, fontSize: 10, fontWeight: FontWeight.bold)),
              ),
          ],
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('${item.category ?? "Chưa phân loại"} • ${item.calories?.toInt() ?? 0} kcal', style: TextStyle(color: Colors.grey[600], fontSize: 11)),
            const SizedBox(height: 4),
            Text(item.description, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 12)),
            const SizedBox(height: 4),
            Text('${item.price.toInt()}đ', style: const TextStyle(color: Colors.red, fontWeight: FontWeight.bold)),
          ],
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(icon: const Icon(Icons.edit, color: Colors.blue, size: 20), onPressed: () {}),
            IconButton(
              icon: const Icon(Icons.delete, color: Colors.red, size: 20),
              onPressed: () => _confirmDelete(item.id),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyMenu() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.restaurant_menu, size: 80, color: Colors.grey[300]),
          const SizedBox(height: 16),
          const Text('Thực đơn đang trống', style: TextStyle(fontSize: 18, color: Colors.grey)),
        ],
      ),
    );
  }

  void _confirmDelete(String itemId) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Xác nhận xóa'),
        content: const Text('Bạn có chắc muốn xóa món ăn này khỏi thực đơn?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Hủy')),
          TextButton(
            onPressed: () {
              final updatedMenu = List<MenuItemEntity>.from(widget.restaurant.menu)..removeWhere((i) => i.id == itemId);
              _updateRestaurantMenu(updatedMenu);
              Navigator.pop(context);
            },
            child: const Text('Xóa', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  void _showAddItemDialog(BuildContext context) {
    final nameController = TextEditingController();
    final descController = TextEditingController();
    final priceController = TextEditingController();
    final calorieController = TextEditingController();
    String? selectedCategory = 'Món chính';
    bool isAvailable = true;
    String? selectedImagePath;

    final List<String> categories = ['Khai vị', 'Món chính', 'Tráng miệng', 'Đồ uống', 'Ăn vặt', 'Combo'];

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)),
          title: Text('Thêm món mới 🍱', style: GoogleFonts.quicksand(fontWeight: FontWeight.bold)),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                GestureDetector(
                  onTap: () async {
                    final picker = ImagePicker();
                    final XFile? image = await picker.pickImage(source: ImageSource.gallery);
                    if (image != null) {
                      setDialogState(() => selectedImagePath = image.path);
                    }
                  },
                  child: Container(
                    height: 120,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: Colors.grey[100],
                      borderRadius: BorderRadius.circular(15),
                      border: Border.all(color: Colors.grey[300]!),
                    ),
                    child: selectedImagePath == null
                        ? const Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [Icon(Icons.add_a_photo, size: 30, color: Colors.grey), Text('Chọn ảnh món ăn', style: TextStyle(color: Colors.grey, fontSize: 12))],
                          )
                        : ClipRRect(
                            borderRadius: BorderRadius.circular(15),
                            child: Image.file(File(selectedImagePath!), fit: BoxFit.cover),
                          ),
                  ),
                ),
                const SizedBox(height: 16),
                TextField(controller: nameController, decoration: const InputDecoration(labelText: 'Tên món', border: OutlineInputBorder())),
                const SizedBox(height: 12),
                TextField(controller: descController, decoration: const InputDecoration(labelText: 'Mô tả ngắn', border: OutlineInputBorder())),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(child: TextField(controller: priceController, decoration: const InputDecoration(labelText: 'Giá (đ)', border: OutlineInputBorder()), keyboardType: TextInputType.number)),
                    const SizedBox(width: 12),
                    Expanded(child: TextField(controller: calorieController, decoration: const InputDecoration(labelText: 'Calories', border: OutlineInputBorder()), keyboardType: TextInputType.number)),
                  ],
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  value: selectedCategory,
                  decoration: const InputDecoration(labelText: 'Danh mục', border: OutlineInputBorder()),
                  items: categories.map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
                  onChanged: (v) => setDialogState(() => selectedCategory = v),
                ),
                const SizedBox(height: 12),
                SwitchListTile(
                  title: const Text('Còn hàng', style: TextStyle(fontSize: 14)),
                  value: isAvailable,
                  onChanged: (v) => setDialogState(() => isAvailable = v),
                  contentPadding: EdgeInsets.zero,
                ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text('Hủy')),
            ElevatedButton(
              onPressed: () {
                if (nameController.text.isEmpty || priceController.text.isEmpty) return;

                final newItem = MenuItemModel(
                  id: DateTime.now().millisecondsSinceEpoch.toString(),
                  name: nameController.text,
                  description: descController.text,
                  price: double.tryParse(priceController.text) ?? 0,
                  imageUrl: selectedImagePath ?? 'https://images.unsplash.com/photo-1546069901-ba9599a7e63c?w=500&auto=format&fit=crop&q=60',
                  category: selectedCategory,
                  calories: double.tryParse(calorieController.text),
                  isAvailable: isAvailable,
                );
                final updatedMenu = List<MenuItemEntity>.from(widget.restaurant.menu)..add(newItem);
                _updateRestaurantMenu(updatedMenu);
                Navigator.pop(context);
              },
              child: const Text('Lưu món'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _updateRestaurantMenu(List<MenuItemEntity> newMenu) async {
    final updated = RestaurantModel(
      id: widget.restaurant.id,
      name: widget.restaurant.name,
      address: widget.restaurant.address,
      imageUrl: widget.restaurant.imageUrl,
      rating: widget.restaurant.rating,
      reviewCount: widget.restaurant.reviewCount,
      latitude: widget.restaurant.latitude,
      longitude: widget.restaurant.longitude,
      phoneNumber: widget.restaurant.phoneNumber,
      openingHours: widget.restaurant.openingHours,
      cuisineType: widget.restaurant.cuisineType,
      priceRange: widget.restaurant.priceRange,
      facilities: widget.restaurant.facilities,
      vibes: widget.restaurant.vibes,
      dietaryTags: widget.restaurant.dietaryTags,
      menu: newMenu,
      reviews: widget.restaurant.reviews,
      ownerId: widget.restaurant.ownerId,
      status: widget.restaurant.status,
      gallery: widget.restaurant.gallery,
    );

    await context.read<RestaurantProvider>().updateRestaurant(updated);
    if (mounted) {
      setState(() {}); // Refresh local UI
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Thực đơn đã được cập nhật!'), backgroundColor: Colors.green),
      );
    }
  }
}
