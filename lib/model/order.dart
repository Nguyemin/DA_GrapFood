enum OrderStatus { delivering, completed, canceled }

class Order {
  final String id;
  final DateTime date;
  final double total;
  OrderStatus status;
  double? rating; // ⭐ thêm đánh giá

  Order({
    required this.id,
    required this.date,
    required this.total,
    required this.status,
    this.rating,
  });
}
