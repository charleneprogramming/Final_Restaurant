import 'package:flutter/material.dart';
import 'package:mobile/screens/auth/login_screen.dart';
import 'package:mobile/screens/auth/register_screen.dart';
import 'package:mobile/screens/restaurants/restaurant_list_screen.dart';
import 'package:mobile/screens/menu/menu.dart';
import 'package:mobile/screens/menu/menu_detail_screen.dart';
import 'package:mobile/screens/cart/cart_screen.dart';
import 'package:mobile/screens/orders/orders_screen.dart';
import 'routes/app_routes.dart';
import 'package:mobile/services/order_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await orderService.loadFromLocalStorage();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Restaurant Menu & Ordering',
      theme: ThemeData(primarySwatch: Colors.blue),

      // 👇 This is the key part
      initialRoute: AppRoutes.login,

      routes: {
        AppRoutes.login: (context) => const LoginScreen(),
        AppRoutes.register: (context) => const RegisterScreen(),
        AppRoutes.restaurantList: (context) => const RestaurantListScreen(),
        AppRoutes.menu: (context) {
          final restaurantId = ModalRoute.of(context)!.settings.arguments as int;
          return MenuScreen(restaurantId: restaurantId);
        },
        AppRoutes.menuDetail: (context) {
          final args =
              ModalRoute.of(context)!.settings.arguments
                  as Map<String, dynamic>;
          return MenuDetailScreen(menuItem: args);
        },
        AppRoutes.cart: (context) => const CartScreen(),
        AppRoutes.orders: (context) => const OrdersScreen(),
      },
    );
  }
}
