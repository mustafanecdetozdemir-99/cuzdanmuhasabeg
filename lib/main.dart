import 'package:cuzdanmuhasabeg/HomeScreen.dart';
import 'package:cuzdanmuhasabeg/WalletModelScreen.dart';
import 'package:cuzdanmuhasabeg/SalesScreen.dart';
import 'package:cuzdanmuhasabeg/Workerscreen.dart';
import 'package:cuzdanmuhasabeg/ExpensesScreen.dart';
import 'package:flutter/material.dart';

void main() {
  runApp(const AccountingApp());
}

class AccountingApp extends StatelessWidget {
  const AccountingApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Cüzdan Muhasebe',
      debugShowCheckedModeBanner: false, // Sağ üstteki debug bandını kaldırır
      theme: ThemeData(
        // Uygulamanın genel renk şeması
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blueGrey),
        useMaterial3: true,
      ),
      // Uygulama açıldığında ilk hangi sayfa gelsin?
      initialRoute: '/home',
      
      // Sayfalar arası geçiş rotaları
      routes: {
        '/home': (context) => const HomeScreen(),
        '/workers': (context) => const WorkersScreen(),
        '/expenses': (context) => const ExpensesScreen(),
        '/models': (context) => const WalletModelsScreen(),
        '/sales': (context) => const SalesScreen(),
      },
    );
  }
}