import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shop_lap_top/home/about_page.dart';
import 'package:shop_lap_top/home/cart_page.dart';
import 'package:shop_lap_top/home/favorites_page.dart';
import 'package:shop_lap_top/home/order_history_page.dart';
import 'package:shop_lap_top/login/login_page.dart';
import 'package:shop_lap_top/login/profile_screen.dart';
import 'package:shop_lap_top/model/food.dart';
import 'package:shop_lap_top/setting/setting.dart';
import 'package:shop_lap_top/sever/api_food.dart';
import 'package:shop_lap_top/home/detail_page.dart';

class HomePage extends StatefulWidget {
  final String accessToken;
  const HomePage({super.key, required this.accessToken});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  late Future<List<Food>> futureFoods;
  List<CartItem> cartItems = [];

  String selectedCategory = "all";
  String searchText = "";

  // Banner
  final PageController _bannerController = PageController();
  Timer? _timer;
  int _currentBanner = 0;

  final List<String> banners = [
    "https://images.unsplash.com/photo-1600891964599-f61ba0e24092",
    "https://images.unsplash.com/photo-1550547660-d9450f859349",
    "https://images.unsplash.com/photo-1540189549336-e6e99c3679fe",
  ];

  void addToCart(Food food, int quantity, List<Addon> addons) {
    setState(() {
      cartItems.add(CartItem(food: food, quantity: quantity, addons: addons));
    });
  }

  @override
  void initState() {
    super.initState();
    futureFoods = api.getAllProducts();

    // Status bar cùng màu nền
    SystemChrome.setSystemUIOverlayStyle(
      const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
      ),
    );

    _timer = Timer.periodic(const Duration(seconds: 3), (_) {
      if (_bannerController.hasClients) {
        _currentBanner = (_currentBanner + 1) % banners.length;
        _bannerController.animateToPage(
          _currentBanner,
          duration: const Duration(milliseconds: 400),
          curve: Curves.easeInOut,
        );
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _bannerController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      // ✅ NỀN BAO TRÙM CẢ APPBAR + BODY
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFFFF611D), Color(0xFF982121)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Scaffold(
        backgroundColor: Colors.transparent,
        drawer: MyDrawer(accessToken: widget.accessToken),

        // ================= APP BAR =================
        appBar: AppBar(
          elevation: 0,
          backgroundColor: Colors.transparent,
          surfaceTintColor: Colors.transparent,
          centerTitle: true,
          foregroundColor: Colors.white,
          title: Column(
            mainAxisSize: MainAxisSize.min,
            children: const [
              Text(
                "Giao đến",
                style: TextStyle(fontSize: 13, color: Colors.white70),
              ),
              Text(
                "2/91 kiệt 131 Trần Phú - TP Huế",
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
              ),
            ],
          ),
          actions: [
            Stack(
              children: [
                IconButton(
                  icon: const Icon(Icons.shopping_cart_outlined),
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => CartPage(cartItems: cartItems),
                    ),
                  ),
                ),
                if (cartItems.isNotEmpty)
                  Positioned(
                    right: 6,
                    top: 6,
                    child: CircleAvatar(
                      radius: 9,
                      backgroundColor: Colors.yellow,
                      child: Text(
                        cartItems.length.toString(),
                        style: const TextStyle(
                          fontSize: 11,
                          color: Colors.black,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ],
        ),

        // ================= BODY =================
        body: SafeArea(
          child: FutureBuilder<List<Food>>(
            future: futureFoods,
            builder: (context, snapshot) {
              if (!snapshot.hasData) {
                return const Center(child: CircularProgressIndicator());
              }

              final foods = snapshot.data!;
              final filteredFoods = foods.where((f) {
                final matchSearch = f.name.toLowerCase().contains(
                  searchText.toLowerCase(),
                );
                final matchCategory =
                    selectedCategory == "all" ||
                    f.category.name == selectedCategory;
                return matchSearch && matchCategory;
              }).toList();

              final saleFoods = filteredFoods.take(6).toList();

              return ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  // 🔍 SEARCH
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: TextField(
                      onChanged: (v) => setState(() => searchText = v),
                      decoration: const InputDecoration(
                        hintText: "Tìm kiếm món ăn...",
                        border: InputBorder.none,
                        icon: Icon(Icons.search),
                      ),
                    ),
                  ),

                  const SizedBox(height: 16),

                  // 📂 DANH MỤC
                  categorySection(),

                  const SizedBox(height: 20),

                  // 🖼 BANNER AUTO SLIDE
                  SizedBox(
                    height: 170,
                    child: PageView.builder(
                      controller: _bannerController,
                      itemCount: banners.length,
                      itemBuilder: (_, i) => ClipRRect(
                        borderRadius: BorderRadius.circular(18),
                        child: Image.network(banners[i], fit: BoxFit.cover),
                      ),
                    ),
                  ),

                  const SizedBox(height: 24),

                  // 🔥 SALE
                  sectionTitle("🔥 Sale hôm nay"),
                  horizontalFoodList(saleFoods),

                  const SizedBox(height: 24),

                  // 🍔 PHỔ BIẾN
                  sectionTitle("🍔 Món phổ biến"),
                  horizontalFoodList(filteredFoods),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  // ================= WIDGET PHỤ =================

  Widget sectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.bold,
          color: Colors.white,
        ),
      ),
    );
  }

  Widget horizontalFoodList(List<Food> foods) {
    return SizedBox(
      height: 260,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: foods.length,
        itemBuilder: (_, index) {
          final food = foods[index];
          return Container(
            width: 180,
            margin: const EdgeInsets.only(right: 14),
            child: GestureDetector(
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => DetailPage(food: food, addToCart: addToCart),
                ),
              ),
              child: Card(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ClipRRect(
                      borderRadius: const BorderRadius.vertical(
                        top: Radius.circular(18),
                      ),
                      child: Image.network(
                        food.networkImage,
                        height: 120,
                        width: double.infinity,
                        fit: BoxFit.cover,
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(8),
                      child: Text(
                        food.name,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      child: Text(
                        "\$${food.price.toStringAsFixed(2)}",
                        style: TextStyle(
                          color: Colors.red.shade600,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  // ================= CATEGORY =================
  Widget categorySection() {
    return SizedBox(
      height: 95,
      child: ListView(
        scrollDirection: Axis.horizontal,
        children: [
          categoryItem("all", Icons.apps, "Tất cả"),
          categoryItem("burgers", Icons.lunch_dining, "Burger"),
          categoryItem("salads", Icons.eco, "Salad"),
          categoryItem("sides", Icons.fastfood, "Món phụ"),
          categoryItem("desserts", Icons.cake, "Tráng miệng"),
          categoryItem("drink", Icons.local_drink, "Đồ uống"),
        ],
      ),
    );
  }

  Widget categoryItem(String value, IconData icon, String label) {
    final isSelected = selectedCategory == value;
    return GestureDetector(
      onTap: () => setState(() => selectedCategory = value),
      child: Container(
        width: 80,
        margin: const EdgeInsets.only(right: 12),
        child: Column(
          children: [
            CircleAvatar(
              radius: 28,
              backgroundColor: isSelected
                  ? Colors.teal
                  : Colors.white.withOpacity(0.9),
              child: Icon(
                icon,
                color: isSelected ? Colors.white : Colors.black,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              label,
              style: const TextStyle(color: Colors.white, fontSize: 13),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

// ✅ Drawer dùng chung
class MyDrawer extends StatelessWidget {
  final String accessToken;

  const MyDrawer({super.key, required this.accessToken});

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          // ✅ Header gradient
          const UserAccountsDrawerHeader(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFFFF611D), Color(0xFF982121)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            accountName: Text("Xin chào!"),
            accountEmail: Text("Chúc bạn một ngày tốt lành"),
            currentAccountPicture: CircleAvatar(
              backgroundColor: Colors.white,
              child: Icon(Icons.person, size: 40, color: Color(0xFFFF611D)),
            ),
          ),

          ListTile(
            leading: const Icon(Icons.person, color: Color(0xFFFF611D)),
            title: const Text("Hồ sơ cá nhân"),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => ProfileScreen(accessToken: accessToken),
                ),
              );
            },
          ),

          ListTile(
            leading: const Icon(Icons.home, color: Color(0xFFFF611D)),
            title: const Text("Trang chủ"),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => HomePage(accessToken: accessToken),
                ),
              );
            },
          ),

          ListTile(
            leading: const Icon(Icons.history_toggle_off, color: Color(0xFFFF611D)),
            title: const Text("Lịch sử đơn hàng"),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => OrderHistoryPage()),
              );
            },
          ),
          ListTile(
            leading: const Icon(Icons.favorite, color: Color(0xFFFF611D)),
            title: const Text("Yêu Thích"),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => FavoritesPage()),
              );
            },
          ),

          ListTile(
            leading: const Icon(Icons.info, color: Color(0xFFFF611D)),
            title: const Text("Giới thiệu"),
            onTap: () {
              Navigator.pop(context);
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const AboutPage(accessToken: '',)),
              );
            },
          ),

          ListTile(
            leading: const Icon(Icons.settings, color: Color(0xFFFF611D)),
            title: const Text("Cài đặt"),
            onTap: () {
              Navigator.pop(context);
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const SettingsPage()),
              );
            },
          ),

          ListTile(
            leading: const Icon(Icons.login, color: Color(0xFFFF611D)),
            title: const Text("Đăng Nhập"),
            onTap: () {
              Navigator.pop(context);
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const LoginPage()),
              );
            },
          ),

          const Divider(),

          ListTile(
            leading: const Icon(Icons.logout, color: Colors.red),
            title: const Text("Đăng xuất", style: TextStyle(color: Colors.red)),
            onTap: () {
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(builder: (context) => LoginPage()),
                (route) => false,
              );
            },
          ),
        ],
      ),
    );
  }
}
