import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mac_vendor_store/models/order.dart';

class OrderProvider extends StateNotifier<List<Order>> {
  OrderProvider() : super([]);

  void setOrders(List<Order> orders) {
    state = orders;
  }

  void updateOrderStatus(String orderId, {bool? processing, bool? delivered}) {
    //Updating the state of provider
    state = [
      for (final order in state)
        if (order.id == orderId)
          Order(
              id: order.id,
              fullName: order.fullName,
              email: order.email,
              state:order.state,
              city: order.city,
              locality: order.locality,
              productName: order.productName,
              productPrice: order.productPrice,
              quantity: order.quantity,
              category: order.category,
              image: order.image,
              buyerId: order.buyerId,
              vendorId: order.vendorId,
              //Use the new processing status if provided, otherwise keep the current state
              processing: processing??order.processing,
              //Use the new delivery status if provided, otherwise keep the current state
              delivered: delivered??order.delivered)
              else
              order,
    ];
  }
}

final orderProvider = StateNotifierProvider<OrderProvider, List<Order>>((ref) {
  return OrderProvider();
});
