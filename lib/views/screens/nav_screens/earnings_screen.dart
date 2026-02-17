import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mac_vendor_store/controllers/order_controller.dart';
import 'package:mac_vendor_store/provider/order_provider.dart';
import 'package:mac_vendor_store/provider/total_earnings_provider.dart';
import 'package:mac_vendor_store/provider/vendor_provider.dart';

class EarningsScreen extends ConsumerStatefulWidget {
  const EarningsScreen({super.key});

  @override
  ConsumerState<EarningsScreen> createState() => _EarningsScreenState();
}

class _EarningsScreenState extends ConsumerState<EarningsScreen> {
  @override
  void initState() {
    super.initState();
    _fetchOrders();
  }

  Future<void> _fetchOrders() async {
    final user = ref.read(vendorProvider);
    if (user != null) {
      final OrderController orderController = OrderController();
      try {
        print(user.id);
        final orders = await orderController.loadOrders(vendorId: user.id);
        ref.read(orderProvider.notifier).setOrders(orders);
        ref.read(totalEarningProvider.notifier).calculateEarnings(orders);
      } catch (e) {
        print('Error fetching orders $e');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final vendor = ref.watch(vendorProvider);
    final totalEarnings = ref.watch(totalEarningProvider);

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            CircleAvatar(
              backgroundColor: Colors.purple,
              child: Text(
                vendor!.fullName.isNotEmpty?
                vendor.fullName[0].toUpperCase(): "?",
                style: GoogleFonts.montserrat(
                    color: Colors.white, fontWeight: FontWeight.bold),
              ),
            ),
            const SizedBox(
              width: 10,
            ),
            SizedBox(
                width: 200,
                child: Text("Welcome! ${vendor.fullName}",
                    style: GoogleFonts.montserrat(fontWeight: FontWeight.bold)))
          ],
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                'Total Orders',
                style: GoogleFonts.montserrat(color: Colors.grey, fontSize: 18),
              ),
              const SizedBox(
                height: 8,
              ),
              Text(
                '${totalEarnings['totalOrders']}',
                style: GoogleFonts.montserrat(
                  color: Colors.blue,
                  fontSize: 36,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                'Total Earnings',
                style: GoogleFonts.montserrat(color: Colors.grey, fontSize: 18),
              ),
              const SizedBox(
                height: 8,
              ),
              Text(
                '\$${totalEarnings['totalEarnings'].toStringAsFixed(2)}',
                style: GoogleFonts.montserrat(
                  color: Colors.green,
                  fontSize: 36,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
