import 'dart:async';
import 'package:flutter/material.dart';
import 'package:shop_lap_top/sever/order_service.dart';

class DeliveryProgressPage extends StatefulWidget {
  final String orderId;

  const DeliveryProgressPage({super.key, required this.orderId});

  @override
  State<DeliveryProgressPage> createState() => _DeliveryProgressPageState();
}

class _DeliveryProgressPageState extends State<DeliveryProgressPage>
    with SingleTickerProviderStateMixin {
  int _currentStep = 0;
  late AnimationController _controller;
  Timer? _timer1;
  Timer? _timer2;

  final List<String> steps = ["Đã xác nhận", "Đang giao", "Hoàn thành"];

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 1),
    )..repeat(reverse: true);

    _startDeliveryFlow();
  }

  // ================= ORDER FLOW =================

  void _startDeliveryFlow() {
    _timer1 = Timer(const Duration(seconds: 3), () {
      if (!mounted) return;
      setState(() => _currentStep = 1);
      _showNotify("Đơn hàng đang được giao 🚚");
    });

    _timer2 = Timer(const Duration(seconds: 6), () {
      if (!mounted) return;
      setState(() => _currentStep = 2);

      OrderService().completeOrder(widget.orderId);

      _showNotify("Giao hàng thành công 🎉");

      Future.delayed(const Duration(milliseconds: 400), () {
        if (mounted) _showRatingDialog();
      });
    });
  }

  void _showNotify(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  // ================= RATING =================

  void _showRatingDialog() {
    double rating = 5;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text("Đánh giá đơn hàng"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text("Bạn hài lòng với đơn hàng này chứ?"),
            const SizedBox(height: 12),
            StatefulBuilder(
              builder: (context, setState) => Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(5, (i) {
                  return IconButton(
                    icon: Icon(
                      i < rating ? Icons.star : Icons.star_border,
                      color: Colors.amber,
                      size: 30,
                    ),
                    onPressed: () => setState(() => rating = i + 1.0),
                  );
                }),
              ),
            ),
          ],
        ),
        actions: [
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFFF611D),
            ),
            onPressed: () {
              OrderService().rateOrder(widget.orderId, rating);
              Navigator.pop(context);
            },
            child: const Text("Gửi đánh giá"),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _timer1?.cancel();
    _timer2?.cancel();
    _controller.dispose();
    super.dispose();
  }

  // ================= UI =================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Theo dõi đơn hàng"),
        backgroundColor: const Color(0xFFFF611D),
        centerTitle: true,
        automaticallyImplyLeading: false,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.only(bottom: 24),
        child: Column(
          children: [
            const SizedBox(height: 20),

            // ===== TIMELINE =====
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: List.generate(steps.length, (index) {
                  final active = index <= _currentStep;
                  return Expanded(
                    child: Column(
                      children: [
                        CircleAvatar(
                          radius: 16,
                          backgroundColor: active
                              ? const Color(0xFFFF611D)
                              : Colors.grey.shade300,
                          child: Icon(
                            index == 0
                                ? Icons.check
                                : index == 1
                                ? Icons.local_shipping
                                : Icons.home,
                            color: Colors.white,
                            size: 16,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          steps[index],
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: active
                                ? const Color(0xFFFF611D)
                                : Colors.grey,
                          ),
                        ),
                      ],
                    ),
                  );
                }),
              ),
            ),

            const SizedBox(height: 20),

            // ===== PROGRESS =====
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: LinearProgressIndicator(
                value: (_currentStep + 1) / steps.length,
                minHeight: 8,
                backgroundColor: Colors.grey.shade300,
                color: const Color(0xFFFF611D),
              ),
            ),

            const SizedBox(height: 30),

            // ===== ICON =====
            ScaleTransition(
              scale: Tween(begin: 1.0, end: 1.1).animate(_controller),
              child: const Icon(
                Icons.delivery_dining,
                size: 80,
                color: Color(0xFFFF611D),
              ),
            ),

            const SizedBox(height: 30),

            // ===== SHIPPER =====
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Card(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(18),
                ),
                child: const ListTile(
                  leading: CircleAvatar(
                    backgroundColor: Color(0xFFFF611D),
                    child: Icon(Icons.person, color: Colors.white),
                  ),
                  title: Text(
                    "Nguyễn Minh Nhật",
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Text("Shipper • 0898 602 570"),
                ),
              ),
            ),

            const SizedBox(height: 20),

            // ===== MAP =====
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Container(
                height: 160,
                width: double.infinity,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(18),
                  color: Colors.grey.shade300,
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(18),
                  child: Image.asset(
                    "assets/images/image.png",
                    fit: BoxFit.cover,
                  ),
                ),
              ),
            ),

            const SizedBox(height: 30),

            // ===== BACK HOME (BẤM NGAY) =====
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.popUntil(context, (route) => route.isFirst);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFFF611D),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: const Text(
                    "Về trang chủ",
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
