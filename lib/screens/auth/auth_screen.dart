import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../home/home_screen.dart'; // استيراد HomeScreen بدلاً من ProductsScreen
// صفحة عرض المنتجات
import 'package:gizmo_store/screens/home/home_screen.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  bool isLogin = true;
  bool isLoading = false;

  // دالة تسجيل الدخول أو إنشاء حساب
  Future<void> _submit() async {
    final email = _emailController.text.trim();
    final password = _passwordController.text.trim();
    if (email.isEmpty || password.isEmpty) return;

    setState(() => isLoading = true);

    try {
      if (isLogin) {
        await FirebaseAuth.instance.signInWithEmailAndPassword(
          email: email,
          password: password,
        );
      } else {
        await FirebaseAuth.instance.createUserWithEmailAndPassword(
          email: email,
          password: password,
        );
      }
      _goToProducts(); // الانتقال مباشرة بعد نجاح المصادقة
    } on FirebaseAuthException catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(e.message ?? "خطأ غير متوقع")));
    } finally {
      setState(() => isLoading = false);
    }
  }

  // دالة تسجيل الدخول كضيف
  Future<void> _continueAsGuest() async {
    try {
      await FirebaseAuth.instance.signInAnonymously();
      _goToProducts(); // الانتقال مباشرة بعد تسجيل الضيف
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("فشل تسجيل الدخول كضيف")));
    }
  }

  // الانتقال للصفحة الرئيسية
  void _goToProducts() {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => HomeScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(isLogin ? "تسجيل الدخول" : "إنشاء حساب")),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            TextField(
              controller: _emailController,
              decoration: const InputDecoration(labelText: "البريد الإلكتروني"),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _passwordController,
              decoration: const InputDecoration(labelText: "كلمة المرور"),
              obscureText: true,
            ),
            const SizedBox(height: 20),
            if (isLoading)
              const CircularProgressIndicator()
            else
              ElevatedButton(
                onPressed: _submit,
                child: Text(isLogin ? "تسجيل الدخول" : "إنشاء حساب"),
              ),
            TextButton(
              onPressed: () => setState(() => isLogin = !isLogin),
              child: Text(
                isLogin ? "إنشاء حساب جديد" : "لديك حساب؟ تسجيل الدخول",
              ),
            ),
            const SizedBox(height: 20),
            OutlinedButton(
              onPressed: _continueAsGuest,
              child: const Text("الدخول كضيف"),
            ),
          ],
        ),
      ),
    );
  }
}
