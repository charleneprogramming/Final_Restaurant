import 'package:flutter/material.dart';
import '../../routes/app_routes.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mobile/services/cart_service.dart';
import 'package:mobile/services/api_service.dart';

class MenuScreen extends StatefulWidget {
  final int restaurantId;

  const MenuScreen({super.key, required this.restaurantId});

  @override
  State<MenuScreen> createState() => _MenuScreenState();
}

class _MenuScreenState extends State<MenuScreen> {
  String _selectedCategory = 'All';
  bool _isLoading = true;
  String? _error;
  List<Map<String, dynamic>> _menuItems = [];
  final ApiService _apiService = ApiService();


  @override
  void initState() {
    super.initState();
    _fetchMenuFromApi();
  }

  String _formatPrice(dynamic value) {
    final double numPrice = parsePrice(value);
    return '₱' + numPrice.toStringAsFixed(2);
  }

  Map<String, dynamic> _ensureItemShape(Map<String, dynamic> raw) {
    final String name = (raw['itemName'] ?? '').toString();
    final String image = (raw['imageUrl'] ?? '').toString();

    // Assign a category based on keywords in the name
    String category = 'Main Course'; // Default category
    if (name.toLowerCase().contains('salad')) {
      category = 'Appetizers';
    } else if (name.toLowerCase().contains('cake') || name.toLowerCase().contains('sundae')) {
      category = 'Desserts';
    } else if (name.toLowerCase().contains('soda') || name.toLowerCase().contains('tea') || name.toLowerCase().contains('coffee') || name.toLowerCase().contains('milkshake')) {
      category = 'Beverages';
    } else if (name.toLowerCase().contains('fries') || name.toLowerCase().contains('bread') || name.toLowerCase().contains('rings')) {
      category = 'Sides';
    }

    return {
      'id': raw['itemID'],
      'name': name,
      'category': category,
      'price': _formatPrice(raw['itemPrice']),
      'description': (raw['itemDescription'] ?? '').toString(),
      'isAvailable': true, // Assuming all items from the new API are available
      'image': image.isNotEmpty ? image : 'https://images.unsplash.com/photo-1504674900247-0877df9cc836',
    };
  }

  Future<void> _fetchMenuFromApi() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      final itemsJson = await _apiService.fetchMenuItems(widget.restaurantId);
      final items = itemsJson
          .whereType<Map>()
          .map((e) => e.map((k, v) => MapEntry(k.toString(), v)))
          .map<Map<String, dynamic>>(_ensureItemShape)
          .toList(growable: false);

      if (!mounted) return;
      setState(() {
        _menuItems = items;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _error = 'Failed to load menu: $e';
      });
    }
  }

  // Measure text width for underline sizing
  double _measureTextWidth(String text, TextStyle style) {
    final tp = TextPainter(
      text: TextSpan(text: text, style: style),
      maxLines: 1,
      textDirection: TextDirection.ltr,
    )..layout();
    return tp.size.width;
  }

  @override
  Widget build(BuildContext context) {
    final List<Map<String, dynamic>> categories = [
      {'name': 'All'},
      {'name': 'Appetizers'},
      {'name': 'Main Course'},
      {'name': 'Sides'},
      {'name': 'Beverages'},
      {'name': 'Desserts'},
    ];


    // Filtered list based on selected category
    final List<Map<String, dynamic>> filteredFromApi = _selectedCategory == 'All'
        ? _menuItems
        : _menuItems
            .where((item) => item['category'] == _selectedCategory)
            .toList();

    // Fallback to hardcoded list if API not loaded
    final List<Map<String, dynamic>> filteredItems = filteredFromApi;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Our Menu',
          style: GoogleFonts.poppins(
            fontWeight: FontWeight.bold,
            fontSize: 28,
            color: Colors.white,
          ),
        ),
        centerTitle: true,
        backgroundColor: const Color(0xFF0038A8),
        elevation: 0,
        toolbarHeight: 88,
        iconTheme: const IconThemeData(color: Colors.white),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () => Navigator.pushReplacementNamed(
              context,
              AppRoutes.login,
            ),
          ),
        ],
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withOpacity(0.2),
              spreadRadius: 1,
              blurRadius: 5,
              offset: const Offset(0, -1),
            ),
          ],
        ),
        child: ElevatedButton.icon(
          onPressed: () {
            Navigator.pushNamed(context, AppRoutes.cart);
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: Color(0xFF0038A8),
            padding: const EdgeInsets.symmetric(vertical: 16),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          icon: const Icon(Icons.shopping_cart, color: Colors.white),
          label: const Text(
            'View Your Cart',
            style: TextStyle(
              color: Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ),
      body: Container(
        color: const Color(0xFF0038A8),
        child: Column(
          children: [
            // Categories horizontal scroll
            SizedBox(
              height: 60,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: categories.length,
                itemBuilder: (context, index) {
                  return Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    child: GestureDetector(
                      onTap: () {
                        setState(() {
                          _selectedCategory = categories[index]['name'];
                        });
                      },
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Builder(
                            builder: (context) {
                              final String label = categories[index]['name'];
                              final bool isSelected =
                                  _selectedCategory == label;
                              final TextStyle textStyle = TextStyle(
                                color: isSelected
                                    ? Colors.white
                                    : Colors.white70,
                                fontWeight: isSelected
                                    ? FontWeight.w700
                                    : FontWeight.w500,
                              );
                              final double lineWidth = _measureTextWidth(
                                label,
                                textStyle,
                              );

                              return Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(label, style: textStyle),
                                  const SizedBox(height: 6),
                                  AnimatedContainer(
                                    duration: const Duration(milliseconds: 200),
                                    height: 3,
                                    width: lineWidth,
                                    decoration: BoxDecoration(
                                      color: isSelected
                                          ? Colors.white
                                          : Colors.transparent,
                                      borderRadius: BorderRadius.circular(2),
                                    ),
                                  ),
                                ],
                              );
                            },
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 8),

            // Menu items grid inside rounded white panel
            Expanded(
              child: Container(
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(28),
                    topRight: Radius.circular(28),
                  ),
                ),
                child: _buildMenuContent(filteredItems),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMenuContent(List<Map<String, dynamic>> filteredItems) {
    if (_isLoading && _menuItems.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_error != null && _menuItems.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                _error!,
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.redAccent),
              ),
              const SizedBox(height: 12),
              ElevatedButton(
                onPressed: _fetchMenuFromApi,
                style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF0038A8)),
                child: const Text('Retry', style: TextStyle(color: Colors.white)),
              ),
            ],
          ),
        ),
      );
    }

    return GridView.builder(
      padding: const EdgeInsets.all(16),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
        childAspectRatio: 0.78,
      ),
      itemCount: filteredItems.length,
      itemBuilder: (context, index) {
        final item = filteredItems[index];
        return GestureDetector(
          onTap: () {
            Navigator.pushNamed(
              context,
              AppRoutes.menuDetail,
              arguments: item,
            );
          },
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // Image area expands to fill available height
              Expanded(
                child: Hero(
                  tag: 'menu-item-${item['id']}',
                  child: Material(
                    type: MaterialType.transparency,
                    child: Stack(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(18),
                        child: SizedBox.expand(
                          child: Image.network(
                            item['image'],
                            fit: BoxFit.cover,
                          ),
                        ),
                      ),
                      Positioned(
                        bottom: 8,
                        right: 8,
                        child: InkWell(
                          onTap: () {
                            cartService.addItem(item);
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text('${item['name']} added to cart'),
                                duration: const Duration(seconds: 1),
                              ),
                            );
                          },
                          borderRadius: BorderRadius.circular(20),
                          child: Container(
                            width: 30,
                            height: 30,
                            decoration: const BoxDecoration(
                              color: Colors.white,
                              shape: BoxShape.circle,
                              boxShadow: [
                                BoxShadow(
                                  color: Color(0x22000000),
                                  blurRadius: 4,
                                  offset: Offset(0, 2),
                                ),
                              ],
                            ),
                            child: const Icon(Icons.add, size: 18, color: Colors.black87),
                          ),
                        ),
                      ),
                    ],
                  ),
                  ),
                ),
              ),
              const SizedBox(height: 4),
              // Centered item name
              Text(
                item['name'],
                textAlign: TextAlign.center,
                style: GoogleFonts.poppins(
                  color: Color(0xFF0038A8),
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        );
      },
    );
  }
}
