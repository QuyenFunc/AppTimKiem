import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../domain/entities/restaurant_entity.dart';
import '../../providers/restaurant_provider.dart';

class MyRestaurantPage extends StatefulWidget {
  final RestaurantEntity restaurant;

  const MyRestaurantPage({super.key, required this.restaurant});

  @override
  State<MyRestaurantPage> createState() => _MyRestaurantPageState();
}

class _MyRestaurantPageState extends State<MyRestaurantPage> {
  late TextEditingController _nameController;
  late TextEditingController _addressController;
  late TextEditingController _phoneController;
  late String _currentStatus;
  final _imagePicker = ImagePicker();

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.restaurant.name);
    _addressController = TextEditingController(text: widget.restaurant.address);
    _phoneController = TextEditingController(text: widget.restaurant.phoneNumber);
    _currentStatus = widget.restaurant.status ?? 'open';
  }

  @override
  void dispose() {
    _nameController.dispose();
    _addressController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  Future<void> _saveChanges() async {
    final updated = RestaurantEntity(
      id: widget.restaurant.id,
      name: _nameController.text,
      address: _addressController.text,
      imageUrl: widget.restaurant.imageUrl,
      rating: widget.restaurant.rating,
      reviewCount: widget.restaurant.reviewCount,
      latitude: widget.restaurant.latitude,
      longitude: widget.restaurant.longitude,
      phoneNumber: _phoneController.text,
      openingHours: widget.restaurant.openingHours,
      cuisineType: widget.restaurant.cuisineType,
      priceRange: widget.restaurant.priceRange,
      facilities: widget.restaurant.facilities,
      vibes: widget.restaurant.vibes,
      dietaryTags: widget.restaurant.dietaryTags,
      menu: widget.restaurant.menu,
      reviews: widget.restaurant.reviews,
      ownerId: widget.restaurant.ownerId,
      status: _currentStatus,
      gallery: widget.restaurant.gallery,
    );

    await context.read<RestaurantProvider>().updateRestaurant(updated);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Đã cập nhật thông tin thành công!'), backgroundColor: Colors.green),
      );
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Thông tin quán', style: GoogleFonts.quicksand(fontWeight: FontWeight.bold)),
        actions: [
          TextButton(
            onPressed: _saveChanges,
            child: const Text('LƯU', style: TextStyle(fontWeight: FontWeight.bold)),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildSectionHeader('Thông tin cơ bản'),
            const SizedBox(height: 16),
            TextField(
              controller: _nameController,
              decoration: const InputDecoration(labelText: 'Tên quán ăn', prefixIcon: Icon(Icons.restaurant)),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _addressController,
              decoration: const InputDecoration(labelText: 'Địa chỉ', prefixIcon: Icon(Icons.location_on)),
              maxLines: 2,
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _phoneController,
              decoration: const InputDecoration(labelText: 'Số điện thoại', prefixIcon: Icon(Icons.phone)),
              keyboardType: TextInputType.phone,
            ),
            const SizedBox(height: 32),
            _buildSectionHeader('Trạng thái hoạt động'),
            const SizedBox(height: 12),
            Row(
              children: [
                _buildStatusChip('Đang mở', 'open', Colors.green),
                const SizedBox(width: 12),
                _buildStatusChip('Tạm đóng', 'closed', Colors.red),
                const SizedBox(width: 12),
                _buildStatusChip('Bận', 'busy', Colors.orange),
              ],
            ),
            const SizedBox(height: 32),
            _buildSectionHeader('Bộ sưu tập ảnh'),
            const SizedBox(height: 16),
            _buildGalleryGrid(),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _pickGalleryImage,
        backgroundColor: Colors.redAccent,
        child: const Icon(Icons.add_a_photo, color: Colors.white),
      ),
    );
  }

  Future<void> _pickGalleryImage() async {
    final XFile? image = await _imagePicker.pickImage(source: ImageSource.gallery);
    if (image != null) {
      setState(() {
        widget.restaurant.gallery.add(image.path);
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Đã thêm ảnh vào bộ sưu tập! Nhấn LƯU để hoàn tất.'), backgroundColor: Colors.blue),
      );
    }
  }

  Widget _buildSectionHeader(String title) {
    return Text(
      title,
      style: GoogleFonts.quicksand(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black87),
    );
  }

  Widget _buildStatusChip(String label, String value, Color color) {
    final isSelected = _currentStatus == value;
    return GestureDetector(
      onTap: () => setState(() => _currentStatus = value),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? color : Colors.grey[200],
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? Colors.white : Colors.grey[600],
            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
          ),
        ),
      ),
    );
  }

  Widget _buildGalleryGrid() {
    final images = widget.restaurant.gallery;
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        mainAxisSpacing: 8,
        crossAxisSpacing: 8,
      ),
      itemCount: images.length + 1,
      itemBuilder: (context, index) {
        if (index == images.length) {
          return GestureDetector(
            onTap: _pickGalleryImage,
            child: Container(
              decoration: BoxDecoration(
                color: Colors.grey[100],
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.grey[300]!, style: BorderStyle.solid),
              ),
              child: const Icon(Icons.add_photo_alternate_outlined, color: Colors.grey),
            ),
          );
        }
        final path = images[index];
        return ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: path.startsWith('http')
              ? Image.network(path, fit: BoxFit.cover)
              : Image.file(File(path), fit: BoxFit.cover),
        );
      },
    );
  }
}
