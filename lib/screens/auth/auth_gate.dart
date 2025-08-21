import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart' hide EmailAuthProvider;
import 'package:firebase_ui_auth/firebase_ui_auth.dart' as ui_auth;
import '../products_screen.dart';
import '../../models/product.dart';

// هنا ممكن تعريف بعض المنتجات التجريبية
final List<Product> dummyProducts = [
  Product(
    id: '1',
    name: 'منتج 1',
    description: 'وصف المنتج 1',
    price: 99.99,
    image: 'assets/images/product1.png',
  ),
  Product(
    id: '2',
    name: 'منتج 2',
    description: 'وصف المنتج 2',
    price: 149.99,
    image: 'assets/images/product2.png',
  ),
];

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        // حالة التحميل
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        // حالة الخطأ
        if (snapshot.hasError) {
          return const Scaffold(
            body: Center(child: Text("حدث خطأ أثناء تسجيل الدخول")),
          );
        }

        // المستخدم مسجّل دخول
        if (snapshot.hasData) {
          return ProductsScreen(
            products: dummyProducts.map((product) => product.toMap()).toList(),
          ); // تمرير المنتجات
        }

        // المستخدم غير مسجّل دخول → عرض خيارات تسجيل الدخول أو زيارة كضيف
        return Scaffold(
          body: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                ElevatedButton(
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => ui_auth.SignInScreen(
                          providers: [ui_auth.EmailAuthProvider()],
                        ),
                      ),
                    );
                  },
                  child: const Text("تسجيل الدخول"),
                ),
                const SizedBox(height: 20),
                ElevatedButton(
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                          builder: (_) => ProductsScreen(
                              products: dummyProducts
                                  .map((product) => product.toMap())
                                  .toList())
                          // تمرير المنتجات للضيف
                          ),
                    );
                  },
                  child: const Text("الدخول كضيف"),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
