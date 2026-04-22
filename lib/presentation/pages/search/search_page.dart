import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import '../../providers/restaurant_provider.dart';
import '../../providers/user_history_provider.dart';
import '../../widgets/restaurant_card.dart';

class SearchPage extends StatefulWidget {
  const SearchPage({super.key});

  @override
  State<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage> {
  final _searchController = TextEditingController();
  bool _showMap = false;

  @override
  Widget build(BuildContext context) {
    final restaurantProvider = context.watch<RestaurantProvider>();
    final restaurants = restaurantProvider.filteredRestaurants;

    return Scaffold(
      appBar: AppBar(
        title: TextField(
          controller: _searchController,
          decoration: InputDecoration(
            hintText: 'Tìm nhà hàng, món ăn...',
            prefixIcon: const Icon(Icons.search),
            contentPadding: const EdgeInsets.symmetric(vertical: 0),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(30),
              borderSide: BorderSide.none,
            ),
            filled: true,
            fillColor: Colors.grey[100],
          ),
          onChanged: (value) {
            restaurantProvider.search(value);
            context.read<UserHistoryProvider>().setLastSearchQuery(value);
          },
        ),
        actions: [
          IconButton(
            icon: Icon(_showMap ? Icons.list : Icons.map_outlined),
            onPressed: () => setState(() => _showMap = !_showMap),
          ),
        ],
      ),
      body: _showMap
          ? FlutterMap(
              options: MapOptions(
                initialCenter: LatLng(21.0285, 105.8542), // Center of Hanoi
                initialZoom: 13.0,
              ),
              children: [
                TileLayer(
                  urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                  userAgentPackageName: 'com.quyenfunc.foody.foody_app',
                ),
                MarkerLayer(
                  markers: restaurants.map((r) {
                    return Marker(
                      point: LatLng(r.latitude, r.longitude),
                      width: 40,
                      height: 40,
                      child: GestureDetector(
                        onTap: () {
                          // Show brief info or navigate
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text(r.name), duration: const Duration(seconds: 1)),
                          );
                        },
                        child: const Icon(Icons.location_on, color: Colors.red, size: 40),
                      ),
                    );
                  }).toList(),
                ),
              ],
            )
          : ListView.builder(
              padding: const EdgeInsets.all(20),
              itemCount: restaurants.length,
              itemBuilder: (context, index) {
                return RestaurantCard(restaurant: restaurants[index]);
              },
            ),
    );
  }
}
