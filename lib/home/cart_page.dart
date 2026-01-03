import 'package:flutter/material.dart';
import 'package:shop_lap_top/pay/delivery_page.dart';
import 'package:shop_lap_top/pay/payment_page.dart';
import 'package:shop_lap_top/model/food.dart';
import 'package:shop_lap_top/model/order.dart';
import 'package:shop_lap_top/sever/order_service.dart';

enum PaymentMethod { cash, card }

class CartPage extends StatefulWidget {
  final List<CartItem> cartItems;

  const CartPage({super.key, required this.cartItems});

  @override
  State<CartPage> createState() => _CartPageState();
}

class CartItem {
  Food food;
  int quantity;
  List<Addon> addons;
  bool isSelected;

  CartItem({
    required this.food,
    this.quantity = 1,
    this.addons = const [],
    this.isSelected = true,
  });
}

class _CartPageState extends State<CartPage> {
  PaymentMethod _paymentMethod = PaymentMethod.cash;

  // ================= TOTAL =================
  double getTotalPrice() {
    double total = 0;

    for (var item in widget.cartItems) {
      if (!item.isSelected) continue;

      double addonPrice =
          item.addons.fold(0, (sum, addon) => sum + addon.price);

      total += (item.food.price + addonPrice) * item.quantity;
    }

    return total;
  }

  // ================= CHECKOUT =================
  void _handleCheckout() {
    final selectedItems =
        widget.cartItems.where((item) => item.isSelected).toList();

    if (selectedItems.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Vui lòng chọn ít nhất 1 sản phẩm"),
        ),
      );
      return;
    }

    if (_paymentMethod == PaymentMethod.cash) {
      final newOrder = Order(
        id: "DH${DateTime.now().millisecondsSinceEpoch}",
        date: DateTime.now(),
        total: getTotalPrice(),
        status: OrderStatus.delivering,
      );

      OrderService().addOrder(newOrder);

      // Xoá các sản phẩm đã mua
      widget.cartItems.removeWhere((item) => item.isSelected);

      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (_) => AlertDialog(
          title: const Text("Đặt hàng thành công"),
          content: const Text("Đơn hàng đã được lưu vào lịch sử."),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(
                    builder: (_) =>
                        DeliveryProgressPage(orderId: newOrder.id),
                  ),
                );
              },
              child: const Text("OK"),
            ),
          ],
        ),
      );
    } else {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => PaymentPage(
            totalPrice: getTotalPrice(),
          ),
        ),
      );
    }
  }

  // ================= UI =================
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFFFF611D), Color(0xFF982121)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: Column(
          children: [
            // ===== HEADER =====
            Padding(
              padding: const EdgeInsets.only(top: 50, bottom: 20),
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back,
                        color: Colors.white, size: 28),
                    onPressed: () => Navigator.pop(context),
                  ),
                  const Expanded(
                    child: Center(
                      child: Text(
                        "Giỏ hàng",
                        style: TextStyle(
                          fontSize: 26,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // ===== CART LIST =====
            Expanded(
              child: widget.cartItems.isEmpty
                  ? const Center(
                      child: Text(
                        "Giỏ hàng trống",
                        style:
                            TextStyle(fontSize: 18, color: Colors.white),
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.all(16),
                      itemCount: widget.cartItems.length,
                      itemBuilder: (context, index) {
                        final item = widget.cartItems[index];

                        return Card(
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(20),
                          ),
                          margin: const EdgeInsets.only(bottom: 16),
                          child: Padding(
                            padding: const EdgeInsets.all(14),
                            child: Row(
                              children: [
                                // ✅ CHECKBOX
                                Checkbox(
                                  value: item.isSelected,
                                  activeColor:
                                      const Color(0xFFFF611D),
                                  onChanged: (value) {
                                    setState(() {
                                      item.isSelected = value!;
                                    });
                                  },
                                ),

                                ClipRRect(
                                  borderRadius:
                                      BorderRadius.circular(14),
                                  child: Image.network(
                                    item.food.networkImage,
                                    width: 90,
                                    height: 90,
                                    fit: BoxFit.cover,
                                  ),
                                ),
                                const SizedBox(width: 12),

                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        item.food.name,
                                        style: const TextStyle(
                                          fontSize: 18,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      const SizedBox(height: 6),
                                      Text(
                                        "${item.food.price.toStringAsFixed(2)} \$",
                                        style: const TextStyle(
                                          color: Color(0xFFFF611D),
                                          fontSize: 16,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),

                                Column(
                                  children: [
                                    IconButton(
                                      icon: const Icon(
                                          Icons.add_circle,
                                          color:
                                              Color(0xFFFF611D)),
                                      onPressed: () => setState(
                                          () => item.quantity++),
                                    ),
                                    Text(item.quantity.toString()),
                                    IconButton(
                                      icon: const Icon(
                                          Icons.remove_circle,
                                          color:
                                              Color(0xFF982121)),
                                      onPressed: () {
                                        setState(() {
                                          if (item.quantity > 1) {
                                            item.quantity--;
                                          } else {
                                            widget.cartItems
                                                .removeAt(index);
                                          }
                                        });
                                      },
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
            ),

            // ===== PAYMENT =====
            Container(
              padding: const EdgeInsets.all(18),
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius:
                    BorderRadius.vertical(top: Radius.circular(24)),
              ),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment:
                        MainAxisAlignment.spaceBetween,
                    children: [
                      const Text("Tổng cộng",
                          style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w600)),
                      Text(
                        "${getTotalPrice().toStringAsFixed(2)} \$",
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFFFF611D),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  RadioListTile(
                    value: PaymentMethod.cash,
                    groupValue: _paymentMethod,
                    title: const Text("Tiền mặt"),
                    onChanged: (value) =>
                        setState(() => _paymentMethod = value!),
                  ),
                  RadioListTile(
                    value: PaymentMethod.card,
                    groupValue: _paymentMethod,
                    title: const Text("Thanh toán thẻ"),
                    onChanged: (value) =>
                        setState(() => _paymentMethod = value!),
                  ),

                  const SizedBox(height: 10),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: _handleCheckout,
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(
                            vertical: 16),
                        backgroundColor:
                            const Color(0xFFFF611D),
                        shape: RoundedRectangleBorder(
                          borderRadius:
                              BorderRadius.circular(16),
                        ),
                      ),
                      child: Text(
                        _paymentMethod == PaymentMethod.cash
                            ? "Mua ngay"
                            : "Thanh toán",
                        style: const TextStyle(
                            fontSize: 18, color: Colors.white),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
