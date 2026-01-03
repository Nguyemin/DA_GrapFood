import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shop_lap_top/model/food.dart';
import 'package:shop_lap_top/sever/favorite_service.dart';
import 'package:shop_lap_top/home/favorites_page.dart';

class DetailPage extends StatefulWidget {
  final Food food;
  final Function(Food food, int quantity, List<Addon> addons) addToCart;

  const DetailPage({super.key, required this.food, required this.addToCart});

  @override
  State<DetailPage> createState() => _DetailPageState();
}

class _DetailPageState extends State<DetailPage> {
  final List<Addon> selectedAddons = [];
  int quantity = 1;

  double getTotalPrice() {
    double addonTotal = selectedAddons.fold(
      0,
      (sum, addon) => sum + addon.price,
    );
    return (widget.food.price + addonTotal) * quantity;
  }

  @override
  Widget build(BuildContext context) {
    final food = widget.food;
    final favoriteService = context.watch<FavoriteService>();
    final isFavorite = favoriteService.isFavorite(food);

    return Scaffold(
      backgroundColor: Colors.transparent,

      // ===== BOTTOM BAR =====
      bottomNavigationBar: Container(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.08),
              blurRadius: 12,
              offset: const Offset(0, -3),
            ),
          ],
        ),
        child: Row(
          children: [
            // Quantity
            Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: Colors.grey.shade300),
              ),
              child: Row(
                children: [
                  IconButton(
                    onPressed: () {
                      if (quantity > 1) setState(() => quantity--);
                    },
                    icon: const Icon(Icons.remove),
                  ),
                  Text(
                    quantity.toString(),
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  IconButton(
                    onPressed: () => setState(() => quantity++),
                    icon: const Icon(Icons.add),
                  ),
                ],
              ),
            ),

            const SizedBox(width: 14),

            // Add to cart
            Expanded(
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.teal.shade600,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                onPressed: () {
                  widget.addToCart(food, quantity, selectedAddons);

                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text("Đã thêm $quantity x ${food.name} vào giỏ"),
                    ),
                  );

                  Navigator.pop(context);
                },
                child: Text(
                  "Thêm vào giỏ • ${getTotalPrice().toStringAsFixed(2)} \$",
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),

      // ===== BODY =====
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFFFF611D), Color(0xFF982121)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: Stack(
          children: [
            // ===== IMAGE =====
            SizedBox(
              height: 330,
              width: double.infinity,
              child: Stack(
                children: [
                  Image.network(
                    food.networkImage,
                    width: double.infinity,
                    fit: BoxFit.cover,
                  ),

                  Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          Colors.black.withOpacity(0.4),
                          Colors.transparent,
                        ],
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                      ),
                    ),
                  ),

                  // Back
                  Positioned(
                    top: 20,
                    left: 16,
                    child: CircleAvatar(
                      backgroundColor: Colors.black.withOpacity(0.5),
                      child: IconButton(
                        icon: const Icon(Icons.arrow_back, color: Colors.white),
                        onPressed: () => Navigator.pop(context),
                      ),
                    ),
                  ),

                  // ❤️ FAVORITE BUTTON
                  Positioned(
                    top: 20,
                    right: 16,
                    child: CircleAvatar(
                      backgroundColor: Colors.black.withOpacity(0.5),
                      child: IconButton(
                        icon: Icon(
                          isFavorite ? Icons.favorite : Icons.favorite_border,
                          color: Colors.redAccent,
                        ),
                        onPressed: () {
                          favoriteService.toggleFavorite(food);

                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const FavoritesPage(),
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // ===== CONTENT =====
            DraggableScrollableSheet(
              initialChildSize: 0.58,
              minChildSize: 0.58,
              maxChildSize: 0.95,
              builder: (context, controller) {
                return Container(
                  padding: const EdgeInsets.all(22),
                  decoration: const BoxDecoration(
                    borderRadius: BorderRadius.vertical(
                      top: Radius.circular(32),
                    ),
                    gradient: LinearGradient(
                      colors: [Color(0xFFFF611D), Color(0xFF982121)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                  ),
                  child: ListView(
                    controller: controller,
                    children: [
                      Text(
                        food.name,
                        style: const TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.w800,
                          color: Colors.black,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        "${food.price.toStringAsFixed(2)} \$",
                        style: const TextStyle(
                          fontSize: 26,
                          color: Colors.yellow,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 20),
                      const Text(
                        "Mô tả",
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        food.description,
                        style: TextStyle(
                          fontSize: 16,
                          color: Colors.white.withOpacity(0.9),
                        ),
                      ),
                      const SizedBox(height: 24),

                      // Addons
                      if (food.availableAddons.isNotEmpty) ...[
                        const Text(
                          "Tùy chọn thêm",
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Wrap(
                          spacing: 10,
                          runSpacing: 10,
                          children: food.availableAddons.map((addon) {
                            final isSelected = selectedAddons.contains(addon);

                            return GestureDetector(
                              onTap: () {
                                setState(() {
                                  isSelected
                                      ? selectedAddons.remove(addon)
                                      : selectedAddons.add(addon);
                                });
                              },
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 10,
                                ),
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(14),
                                  color: isSelected
                                      ? Colors.white
                                      : Colors.white.withOpacity(0.2),
                                ),
                                child: Text(
                                  "${addon.name} (+${addon.price.toStringAsFixed(2)} \$)",
                                  style: TextStyle(
                                    color: isSelected
                                        ? Colors.black
                                        : Colors.white,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                      ],
                      const SizedBox(height: 40),
                    ],
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
