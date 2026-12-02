import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shob_now_app/core/common/widgets/storefront_widgets.dart';
import 'package:shob_now_app/core/constants/api_endpoints.dart';
import 'package:shob_now_app/core/services/api_client.dart';
import 'package:shob_now_app/core/utils/constants/colors.dart';
import 'package:shob_now_app/core/utils/sizer.dart';
import 'package:shob_now_app/features/authentication/controllers/auth_controller.dart';

class OrdersScreen extends StatefulWidget {
  const OrdersScreen({super.key});

  @override
  State<OrdersScreen> createState() => _OrdersScreenState();
}

class _OrdersScreenState extends State<OrdersScreen> {
  final ApiClient _api = ApiClient();
  late Future<dynamic> _orders;

  @override
  void initState() {
    super.initState();
    _orders = _load();
  }

  Future<dynamic> _load() => _api.get(ApiEndpoints.orders, token: Get.find<AuthController>().accessToken.value);

  @override
  void dispose() {
    _api.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(body: SafeArea(child: Column(children: [
    const StorefrontHeader(showBack: true, title: 'My orders'),
    Expanded(child: FutureBuilder<dynamic>(future: _orders, builder: (context, snapshot) {
      if (snapshot.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator(color: AppColors.primary));
      if (snapshot.hasError) return Center(child: Padding(padding: EdgeInsets.all(24.r), child: Text('Could not load your orders. Please try again after signing in.', textAlign: TextAlign.center, style: TextStyle(color: AppColors.muted, fontSize: 12.sp))));
      final result = snapshot.data;
      final data = result is Map ? result['data'] : null;
      final orders = data is List ? data : const [];
      if (orders.isEmpty) return Center(child: Column(mainAxisSize: MainAxisSize.min, children: [Icon(Icons.receipt_long_outlined, size: 43.r, color: AppColors.primary), 12.verticalSpace, Text('No orders yet', style: TextStyle(color: AppColors.ink, fontSize: 17.sp, fontWeight: FontWeight.w800)), 5.verticalSpace, Text('Your purchases will appear here.', style: TextStyle(color: AppColors.muted, fontSize: 11.sp))]));
      return ListView.separated(padding: EdgeInsets.all(18.r), itemCount: orders.length, separatorBuilder: (_, __) => 10.verticalSpace, itemBuilder: (context, index) {
        final order = orders[index] is Map ? orders[index] as Map : const {};
        return Container(padding: EdgeInsets.all(14.r), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(15.r), border: Border.all(color: AppColors.primaryBorder)), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Row(children: [Expanded(child: Text('${order['orderNumber'] ?? order['id'] ?? 'Order'}', style: TextStyle(color: AppColors.ink, fontSize: 12.sp, fontWeight: FontWeight.w800))), Text('${order['status'] ?? 'Processing'}', style: TextStyle(color: AppColors.success, fontSize: 10.sp, fontWeight: FontWeight.w700))]), 8.verticalSpace, Text('Total ${money(double.tryParse('${order['total'] ?? order['totalAmount'] ?? 0}') ?? 0)}', style: TextStyle(color: AppColors.primary, fontSize: 13.sp, fontWeight: FontWeight.w800)), 4.verticalSpace, Text('${order['createdAt'] ?? ''}', style: TextStyle(color: AppColors.muted, fontSize: 9.sp))]));
      });
    })),
  ])));
}
