import '../model/order.dart';

class OrderService {
  static final OrderService _instance = OrderService._internal();
  factory OrderService() => _instance;
  OrderService._internal();

  final List<Order> orders = [];

  void addOrder(Order order) {
    orders.insert(0, order);
  }

  void completeOrder(String orderId) {
    final order = orders.firstWhere((o) => o.id == orderId);
    order.status = OrderStatus.completed;
  }

  void rateOrder(String orderId, double rating) {
    final order = orders.firstWhere((o) => o.id == orderId);
    order.rating = rating;
  }
}
