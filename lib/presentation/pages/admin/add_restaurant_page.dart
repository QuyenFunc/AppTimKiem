import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:image_picker/image_picker.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import '../../providers/auth_provider.dart';
import '../../providers/restaurant_provider.dart';
import '../../../data/models/restaurant_model.dart';
import '../../../data/models/menu_item_model.dart';
import '../../../domain/entities/restaurant_entity.dart';
import '../../../domain/entities/user_entity.dart';

class AddRestaurantPage extends StatefulWidget {
  final RestaurantEntity? restaurant;
  const AddRestaurantPage({super.key, this.restaurant});

  @override
  State<AddRestaurantPage> createState() => _AddRestaurantPageState();
}

class _AddRestaurantPageState extends State<AddRestaurantPage> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late TextEditingController _addressController;
  late TextEditingController _imageUrlController;
  late TextEditingController _hoursController;
  late TextEditingController _phoneController;
  late TextEditingController _latController;
  late TextEditingController _lngController;
  
  String? _parkingType;
  final List<String> _selectedFacilities = [];
  String? _capacity;
  final List<String> _selectedVibes = [];
  String? _cuisineType;
  final List<String> _selectedDietary = [];
  String? _origin;
  String? _priceRange;
  String? _status;
  List<String> _gallery = [];

  List<MenuItemModel> _menuItems = [];
  bool _isSearching = false;
  final MapController _mapController = MapController();
  LatLng _currentLocation = const LatLng(21.0285, 105.8542);

  final List<String> _facilitiesOptions = [
    'Wi-Fi miễn phí', 'Điều hòa', 'Chỗ ngồi ngoài trời', 'Phòng riêng', 
    'Ghế cho trẻ em', 'Thanh toán thẻ', 'Máy chiếu/Tivi', 'Khu vui chơi trẻ em', 
    'Bàn dài cho nhóm lớn', 'Cho phép mang thú cưng', 'Ổ cắm điện (Làm việc)', 
    'Sân khấu ca nhạc', 'Chỗ hút thuốc riêng'
  ];
  final List<String> _vibesOptions = [
    'Yên tĩnh', 'Sôi động', 'Lãng mạn (Hẹn hò)', 'Sang trọng', 
    'Bình dân/Vỉa hè', 'Ấm cúng gia đình', 'Vintage/Hoài cổ', 
    'View đẹp/Check-in', 'Tối giản (Minimalist)', 'Hầm hố/Industrial'
  ];
  final List<String> _dietaryOptions = [
    'Thanh đạm (Healthy)', 'Ăn chay', 'Cay nóng', 'Nhiều dầu mỡ', 
    'Hải sản tươi sống', 'Không bột ngọt', 'Ít calo', 'Thực phẩm hữu cơ', 
    'Đặc sản vùng miền'
  ];

  @override
  void initState() {
    super.initState();
    final r = widget.restaurant;
    _nameController = TextEditingController(text: r?.name ?? '');
    _addressController = TextEditingController(text: r?.address ?? '');
    _imageUrlController = TextEditingController(text: r?.imageUrl ?? '');
    _hoursController = TextEditingController(text: r?.openingHours ?? '08:00 - 22:00');
    _phoneController = TextEditingController(text: r?.phoneNumber ?? '');
    _latController = TextEditingController(text: r?.latitude.toString() ?? '21.0285');
    _lngController = TextEditingController(text: r?.longitude.toString() ?? '105.8542');
    
    if (r != null) {
      _menuItems = r.menu.map((i) => i as MenuItemModel).toList();
      _currentLocation = LatLng(r.latitude, r.longitude);
      
      // Mapping dữ liệu cũ sang mới để tránh lỗi Dropdown
      _parkingType = r.parkingType == 'Xe máy' ? 'Có chỗ để xe máy' : 
                     r.parkingType == 'Ô tô' ? 'Có bãi đỗ ô tô' : 
                     r.parkingType == 'Valet' ? 'Có hỗ trợ đỗ xe (Valet)' : r.parkingType;
                     
      _selectedFacilities.addAll(r.facilities);
      _capacity = r.capacity;
      _selectedVibes.addAll(r.vibes);
      _cuisineType = r.cuisineType;
      _selectedDietary.addAll(r.dietaryTags);
      _origin = r.origin;
      _priceRange = r.priceRange;
      _status = r.status;
      _gallery = List<String>.from(r.gallery);
    }
  }

  Future<void> _searchAddress() async {
    if (_addressController.text.isEmpty) return;
    setState(() => _isSearching = true);
    try {
      final query = Uri.encodeComponent(_addressController.text);
      final url = 'https://nominatim.openstreetmap.org/search?q=$query&format=json&limit=1';
      final response = await http.get(Uri.parse(url), headers: {'User-Agent': 'FoodyApp'});
      if (response.statusCode == 200) {
        final List data = json.decode(response.body);
        if (data.isNotEmpty) {
          final lat = double.parse(data[0]['lat']);
          final lon = double.parse(data[0]['lon']);
          setState(() {
            _latController.text = lat.toString();
            _lngController.text = lon.toString();
            _currentLocation = LatLng(lat, lon);
            _mapController.move(_currentLocation, 15);
          });
        }
      }
    } catch (_) {}
    finally { setState(() => _isSearching = false); }
  }

  Future<String?> _pickImage() async {
    final ImagePicker picker = ImagePicker();
    final XFile? image = await picker.pickImage(source: ImageSource.gallery);
    return image?.path;
  }

  Future<void> _pickGalleryImage() async {
    final path = await _pickImage();
    if (path != null) {
      setState(() => _gallery.add(path));
    }
  }

  Widget _buildGalleryGrid() {
    if (_gallery.isEmpty) return const SizedBox.shrink();
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 4,
        mainAxisSpacing: 8,
        crossAxisSpacing: 8,
      ),
      itemCount: _gallery.length,
      itemBuilder: (context, index) {
        final path = _gallery[index];
        return Stack(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: path.startsWith('http')
                  ? Image.network(path, fit: BoxFit.cover, width: double.infinity, height: double.infinity)
                  : Image.file(File(path), fit: BoxFit.cover, width: double.infinity, height: double.infinity),
            ),
            Positioned(
              top: 0,
              right: 0,
              child: GestureDetector(
                onTap: () => setState(() => _gallery.removeAt(index)),
                child: Container(
                  padding: const EdgeInsets.all(2),
                  decoration: const BoxDecoration(color: Colors.black54, shape: BoxShape.circle),
                  child: const Icon(Icons.close, size: 14, color: Colors.white),
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.restaurant == null ? 'Thêm địa điểm' : 'Sửa địa điểm')),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildSectionTitle('Thông tin cơ bản'),
              TextFormField(controller: _nameController, decoration: const InputDecoration(labelText: 'Tên nhà hàng/quán ăn'), validator: (v) => v!.isEmpty ? 'Nhập tên' : null),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(child: TextFormField(controller: _addressController, decoration: const InputDecoration(labelText: 'Địa chỉ chi tiết'))),
                  IconButton(icon: _isSearching ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2)) : const Icon(Icons.search), onPressed: _searchAddress),
                ],
              ),
              const SizedBox(height: 16),
              TextFormField(controller: _phoneController, decoration: const InputDecoration(labelText: 'Số điện thoại'), keyboardType: TextInputType.phone),
              const SizedBox(height: 16),
              TextFormField(controller: _hoursController, decoration: const InputDecoration(labelText: 'Giờ mở cửa (VD: 08:00 - 22:00)')),
              
              _buildSectionTitle('Hình ảnh'),
              Row(
                children: [
                  Expanded(child: TextFormField(controller: _imageUrlController, decoration: const InputDecoration(labelText: 'URL ảnh bìa'))),
                  IconButton(icon: const Icon(Icons.image), onPressed: () async {
                    final path = await _pickImage();
                    if (path != null) setState(() => _imageUrlController.text = path);
                  }),
                ],
              ),

              _buildSectionTitle('Vị trí (Nhấn để chọn)'),
              SizedBox(
                height: 200,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: FlutterMap(
                    mapController: _mapController,
                    options: MapOptions(
                      initialCenter: _currentLocation,
                      initialZoom: 15,
                      onTap: (_, p) => setState(() {
                        _currentLocation = p;
                        _latController.text = p.latitude.toString();
                        _lngController.text = p.longitude.toString();
                      }),
                    ),
                    children: [
                      TileLayer(urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png', userAgentPackageName: 'com.quyenfunc.foody.foody_app'),
                      MarkerLayer(markers: [Marker(point: _currentLocation, child: const Icon(Icons.location_on, color: Colors.red, size: 40))]),
                    ],
                  ),
                ),
              ),

              _buildSectionTitle('Cơ sở vật chất & Tiện ích'),
              _buildDropdown('Bãi đỗ xe', _parkingType, ['Không có', 'Có chỗ để xe máy', 'Có bãi đỗ ô tô', 'Có hỗ trợ đỗ xe (Valet)'], (v) => setState(() => _parkingType = v)),
              const SizedBox(height: 8),
              _buildMultiSelect('Tiện nghi khác', _facilitiesOptions, _selectedFacilities),

              _buildSectionTitle('Không gian & Sức chứa'),
              _buildDropdown('Sức chứa', _capacity, ['Phù hợp 1-2 người', 'Nhóm nhỏ (3-5 người)', 'Nhóm lớn (>10 người)', 'Tổ chức tiệc'], (v) => setState(() => _capacity = v)),
              const SizedBox(height: 8),
              _buildMultiSelect('Không gian (Vibe)', _vibesOptions, _selectedVibes),

              _buildSectionTitle('Ẩm thực & Giá'),
              _buildDropdown('Loại hình', _cuisineType, ['Phở', 'Bún chả', 'Nướng', 'Lẩu', 'Cafe', 'Pizza', 'Trà sữa', 'Ăn vặt', 'Cơm văn phòng'], (v) => setState(() => _cuisineType = v)),
              const SizedBox(height: 8),
              _buildDropdown('Quốc gia', _origin, ['Việt Nam', 'Thái Lan', 'Hàn Quốc', 'Nhật Bản', ' Âu-Mỹ'], (v) => setState(() => _origin = v)),
              const SizedBox(height: 8),
              _buildDropdown('Phân khúc giá', _priceRange, ['Dưới 100k', '100k-300k', 'Trên 500k'], (v) => setState(() => _priceRange = v)),
              const SizedBox(height: 8),
              _buildMultiSelect('Đặc điểm món ăn', _dietaryOptions, _selectedDietary),

              _buildSectionTitle('Trạng thái & Hình ảnh bổ sung'),
              _buildDropdown('Trạng thái hoạt động', _status, ['open', 'closed', 'busy'], (v) => setState(() => _status = v)),
              const SizedBox(height: 16),
              const Text('Bộ sưu tập ảnh', style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.grey)),
              const SizedBox(height: 8),
              _buildGalleryGrid(),
              const SizedBox(height: 8),
              OutlinedButton.icon(
                onPressed: _pickGalleryImage,
                icon: const Icon(Icons.add_a_photo),
                label: const Text('THÊM ẢNH VÀO BỘ SƯU TẬP'),
                style: OutlinedButton.styleFrom(minimumSize: const Size(double.infinity, 50)),
              ),

              _buildSectionTitle('Thực đơn'),
              ..._menuItems.asMap().entries.map((entry) {
                final idx = entry.key;
                final item = entry.value;
                return Card(
                  child: ListTile(
                    leading: item.imageUrl.isNotEmpty 
                      ? ClipRRect(borderRadius: BorderRadius.circular(4), child: Image.network(item.imageUrl, width: 50, height: 50, fit: BoxFit.cover))
                      : const Icon(Icons.fastfood),
                    title: Text(item.name),
                    subtitle: Text('${item.price.toInt()}đ'),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(icon: const Icon(Icons.edit, size: 20), onPressed: () => _showMenuItemDialog(item: item, index: idx)),
                        IconButton(icon: const Icon(Icons.delete, size: 20, color: Colors.red), onPressed: () => setState(() => _menuItems.removeAt(idx))),
                      ],
                    ),
                  ),
                );
              }),
              const SizedBox(height: 8),
              OutlinedButton.icon(
                onPressed: () => _showMenuItemDialog(),
                icon: const Icon(Icons.add),
                label: const Text('THÊM MÓN VÀO THỰC ĐƠN'),
                style: OutlinedButton.styleFrom(minimumSize: const Size(double.infinity, 50)),
              ),

              const SizedBox(height: 32),
              ElevatedButton(
                onPressed: _save,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFEE2624),
                  foregroundColor: Colors.white,
                  minimumSize: const Size(double.infinity, 60),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                child: const Text('LƯU TOÀN BỘ THÔNG TIN', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              ),
              const SizedBox(height: 50),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) => Padding(padding: const EdgeInsets.only(top: 24, bottom: 12), child: Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)));

  Widget _buildDropdown(String label, String? value, List<String> items, ValueChanged<String?> onChanged) {
    return DropdownButtonFormField<String>(
      value: value,
      decoration: InputDecoration(labelText: label, border: const OutlineInputBorder()),
      items: items.map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
      onChanged: onChanged,
    );
  }

  Widget _buildMultiSelect(String label, List<String> options, List<String> selected) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label, style: const TextStyle(fontSize: 14, color: Colors.grey, fontWeight: FontWeight.bold)),
            TextButton.icon(
              onPressed: () => _showAddCustomOption(options, selected),
              icon: const Icon(Icons.add, size: 16),
              label: const Text('Thêm mới', style: TextStyle(fontSize: 12)),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          children: options.map((opt) {
            final isSelected = selected.contains(opt);
            return FilterChip(
              label: Text(opt),
              selected: isSelected,
              onSelected: (val) => setState(() => val ? selected.add(opt) : selected.remove(opt)),
              selectedColor: Colors.red.withOpacity(0.2),
              checkmarkColor: Colors.red,
            );
          }).toList(),
        ),
      ],
    );
  }

  void _showAddCustomOption(List<String> options, List<String> selected) {
    final ctrl = TextEditingController();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Thêm lựa chọn tùy chỉnh'),
        content: TextField(
          controller: ctrl,
          decoration: const InputDecoration(hintText: 'Nhập tên (VD: Có hồ bơi, View tầng cao...)'),
          autofocus: true,
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Hủy')),
          ElevatedButton(
            onPressed: () {
              final val = ctrl.text.trim();
              if (val.isNotEmpty) {
                setState(() {
                  if (!options.contains(val)) options.add(val);
                  if (!selected.contains(val)) selected.add(val);
                });
              }
              Navigator.pop(context);
            },
            child: const Text('Thêm'),
          ),
        ],
      ),
    );
  }

  void _showMenuItemDialog({MenuItemModel? item, int? index}) {
    final nameCtrl = TextEditingController(text: item?.name ?? '');
    final priceCtrl = TextEditingController(text: item?.price.toInt().toString() ?? '');
    final imgCtrl = TextEditingController(text: item?.imageUrl ?? '');

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(item == null ? 'Thêm món ăn' : 'Sửa món ăn'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min, 
            children: [
              TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: 'Tên món')),
              const SizedBox(height: 8),
              TextField(controller: priceCtrl, decoration: const InputDecoration(labelText: 'Giá (VNĐ)'), keyboardType: TextInputType.number),
              const SizedBox(height: 8),
              TextField(
                controller: imgCtrl, 
                decoration: const InputDecoration(
                  labelText: 'Link ảnh món ăn', 
                  hintText: 'Dán link Unsplash hoặc ảnh web...'
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Hủy')),
          ElevatedButton(
            onPressed: () {
              String imageUrl = imgCtrl.text.trim();
              if (imageUrl.contains('unsplash.com/photos/')) {
                final photoId = imageUrl.split('/').last.split('?').first;
                imageUrl = 'https://images.unsplash.com/photo-$photoId?q=80&w=400';
              }
              
              final newItem = MenuItemModel(
                id: item?.id ?? DateTime.now().toString(),
                name: nameCtrl.text,
                description: '',
                price: double.tryParse(priceCtrl.text) ?? 0.0,
                imageUrl: imageUrl,
              );

              setState(() {
                if (index != null) _menuItems[index] = newItem;
                else _menuItems.add(newItem);
              });
              Navigator.pop(context);
            }, 
            child: Text(item == null ? 'Thêm' : 'Cập nhật')
          ),
        ],
      ),
    );
  }

  void _save() {
    if (_formKey.currentState!.validate()) {
      String imageUrl = _imageUrlController.text.trim();
      
      // Tự động chuyển đổi link Unsplash (nếu là link trang web) sang link ảnh trực tiếp
      if (imageUrl.contains('unsplash.com/photos/')) {
        final photoId = imageUrl.split('/').last.split('?').first;
        imageUrl = 'https://images.unsplash.com/photo-$photoId?q=80&w=800';
      }

      final currentUser = context.read<AuthProvider>().currentUser;
      String? ownerId = widget.restaurant?.ownerId;
      
      // Nếu là Chủ quán đang thêm quán mới, tự động gán ownerId
      if (widget.restaurant == null && currentUser?.role == UserRole.owner) {
        ownerId = currentUser?.id;
      }

      final restaurant = RestaurantModel(
        id: widget.restaurant?.id ?? DateTime.now().millisecondsSinceEpoch.toString(),
        name: _nameController.text,
        address: _addressController.text,
        imageUrl: imageUrl.isNotEmpty ? imageUrl : 'https://images.unsplash.com/photo-1517248135467-4c7edcad34c4',
        rating: widget.restaurant?.rating ?? 5.0,
        reviewCount: widget.restaurant?.reviewCount ?? 0,
        openingHours: _hoursController.text,
        phoneNumber: _phoneController.text,
        latitude: double.tryParse(_latController.text) ?? 21.0285,
        longitude: double.tryParse(_lngController.text) ?? 105.8542,
        parkingType: _parkingType,
        facilities: _selectedFacilities,
        capacity: _capacity,
        vibes: _selectedVibes,
        cuisineType: _cuisineType,
        dietaryTags: _selectedDietary,
        origin: _origin,
        priceRange: _priceRange,
        menu: _menuItems,
        reviews: widget.restaurant?.reviews ?? [],
        ownerId: ownerId,
        status: _status ?? widget.restaurant?.status ?? 'open',
        gallery: _gallery,
        views: widget.restaurant?.views ?? 0,
      );
      
      if (widget.restaurant == null) {
        context.read<RestaurantProvider>().addRestaurant(restaurant);
      } else {
        context.read<RestaurantProvider>().updateRestaurant(restaurant);
      }
      Navigator.pop(context);
      
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Đã lưu địa điểm thành công!')),
      );
    }
  }
}
