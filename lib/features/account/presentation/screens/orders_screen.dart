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

  Future<dynamic> _load() => _api.get(
    ApiEndpoints.orders,
    token: Get.find<AuthController>().accessToken.value,
  );

  @override
  void dispose() {
    _api.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: Column(
        children: [
          const StorefrontHeader(showBack: true, title: 'My orders'),
          Expanded(
            child: FutureBuilder<dynamic>(
              future: _orders,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(
                    child: CircularProgressIndicator(color: AppColors.primary),
                  );
                }
                if (snapshot.hasError) {
                  return Center(
                    child: Padding(
                      padding: EdgeInsets.all(24.r),
                      child: Text(
                        'Could not load orders.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: AppColors.muted,
                          fontSize: 12.sp,
                        ),
                      ),
                    ),
                  );
                }
                final response = snapshot.data;
                final data = response is Map ? response['data'] : null;
                final orders = data is List
                    ? data.whereType<Map>().where((order) {
                        return order['orderNumber'] != null ||
                            order['id'] != null ||
                            order['status'] != null ||
                            order['total'] != null ||
                            order['totalAmount'] != null;
                      }).toList()
                    : const <Map>[];
                if (orders.isEmpty) {
                  return Center(
                    child: Text(
                      'No orders available.',
                      style: TextStyle(color: AppColors.muted, fontSize: 13.sp),
                    ),
                  );
                }
                return ListView.separated(
                  padding: EdgeInsets.fromLTRB(18.r, 18.r, 18.r, 130.h),
                  itemCount: orders.length,
                  separatorBuilder: (_, __) => 10.verticalSpace,
                  itemBuilder: (context, index) => _orderCard(orders[index]),
                );
              },
            ),
          ),
        ],
      ),
    ),
  );

  Widget _orderCard(Map order) {
    final orderNumber = '${order['orderNumber'] ?? order['id'] ?? ''}';
    final status = '${order['status'] ?? ''}';
    final total = double.tryParse(
      '${order['total'] ?? order['totalAmount'] ?? ''}',
    );
    final createdAt = '${order['createdAt'] ?? ''}';

    return Container(
      padding: EdgeInsets.all(14.r),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15.r),
        border: Border.all(color: AppColors.primaryBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (orderNumber.isNotEmpty || status.isNotEmpty)
            Row(
              children: [
                if (orderNumber.isNotEmpty)
                  Expanded(
                    child: Text(
                      orderNumber,
                      style: TextStyle(
                        color: AppColors.ink,
                        fontSize: 12.sp,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                if (status.isNotEmpty)
                  Text(
                    status,
                    style: TextStyle(
                      color: AppColors.success,
                      fontSize: 10.sp,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
              ],
            ),
          if (total != null) ...[
            8.verticalSpace,
            Text(
              'Total ${money(total)}',
              style: TextStyle(
                color: AppColors.primary,
                fontSize: 13.sp,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
          if (createdAt.isNotEmpty) ...[
            4.verticalSpace,
            Text(
              createdAt,
              style: TextStyle(color: AppColors.muted, fontSize: 9.sp),
            ),
          ],
        ],
      ),
    );
  }
}
