import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

// 1. Gider Modelimiz
class Expense {
  String type;
  String description;
  double amount;
  String date;

  Expense({
    required this.type,
    required this.description,
    required this.amount,
    required this.date,
  });

  Map<String, dynamic> toJson() => {
        'type': type,
        'description': description,
        'amount': amount,
        'date': date,
      };

  factory Expense.fromJson(Map<String, dynamic> json) => Expense(
        type: json['type'],
        description: json['description'],
        amount: json['amount'],
        date: json['date'],
      );
}

class ExpensesScreen extends StatefulWidget {
  const ExpensesScreen({super.key});

  @override
  State<ExpensesScreen> createState() => _ExpensesScreenState();
}

class _ExpensesScreenState extends State<ExpensesScreen> {
  List<Expense> expenses = [];

  final TextEditingController _descController = TextEditingController();
  final TextEditingController _amountController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadExpenses();
  }

  @override
  void dispose() {
    _descController.dispose();
    _amountController.dispose();
    super.dispose();
  }

  // --- SHARED PREFERENCES ---

  Future<void> _loadExpenses() async {
    final prefs = await SharedPreferences.getInstance();
    final String? expensesString = prefs.getString('expenses_list');

    if (expensesString != null) {
      final List<dynamic> decodedList = jsonDecode(expensesString);
      setState(() {
        expenses = decodedList.map((item) => Expense.fromJson(item)).toList();
      });
    }
  }

  Future<void> _saveExpenses() async {
    final prefs = await SharedPreferences.getInstance();
    final String encodedList = jsonEncode(expenses.map((e) => e.toJson()).toList());
    await prefs.setString('expenses_list', encodedList);
  }

  void _addExpense(String selectedType) {
    if (_amountController.text.isEmpty) return;

    // Günün tarihini basit bir string olarak alıyoruz (Örn: 23-04-2026)
    final now = DateTime.now();
    final dateString = "${now.day.toString().padLeft(2, '0')}-${now.month.toString().padLeft(2, '0')}-${now.year}";

    final newExpense = Expense(
      type: selectedType,
      description: _descController.text.isEmpty ? 'Açıklama yok' : _descController.text,
      amount: double.tryParse(_amountController.text) ?? 0.0,
      date: dateString,
    );

    setState(() {
      // Yeni eklenen gider en üstte görünsün diye insert(0) kullanıyoruz
      expenses.insert(0, newExpense); 
    });

    _saveExpenses();

    _descController.clear();
    _amountController.clear();
    Navigator.pop(context);
  }

  // Gider türüne göre ikon belirleyen yardımcı fonksiyon
  IconData _getIconForType(String type) {
    switch (type) {
      case 'Fatura': return Icons.flash_on;
      case 'Kira': return Icons.home;
      case 'Malzeme (Hırdavat)': return Icons.build;
      case 'Mutfak/Çay': return Icons.local_cafe;
      default: return Icons.receipt;
    }
  }

  // --- ARAYÜZ ---

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Gider Takibi')),
      body: expenses.isEmpty
          ? const Center(child: Text('Henüz gider eklenmedi.'))
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: expenses.length,
              itemBuilder: (context, index) {
                final expense = expenses[index];
                return Card(
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: Colors.red.shade100,
                      child: Icon(_getIconForType(expense.type), color: Colors.red),
                    ),
                    title: Text(expense.type),
                    subtitle: Text('${expense.date}\n${expense.description}'),
                    isThreeLine: true,
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          '- ${expense.amount} ₺',
                          style: const TextStyle(color: Colors.red, fontWeight: FontWeight.bold, fontSize: 16),
                        ),
                        IconButton(
                          icon: const Icon(Icons.delete_outline, color: Colors.grey),
                          onPressed: () {
                            setState(() {
                              expenses.removeAt(index);
                            });
                            _saveExpenses();
                          },
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddExpenseDialog(context),
        icon: const Icon(Icons.add_shopping_cart),
        label: const Text('Gider Ekle'),
        backgroundColor: Colors.red,
        foregroundColor: Colors.white,
      ),
    );
  }

  void _showAddExpenseDialog(BuildContext context) {
    String localSelectedType = 'Fatura'; // Varsayılan seçim

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        // StatefulBuilder, Dialog içindeki state'i güncelleyebilmek (Dropdown seçimi için) şarttır.
        return StatefulBuilder(
          builder: (BuildContext context, StateSetter setModalState) {
            return Padding(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(context).viewInsets.bottom,
                left: 16,
                right: 16,
                top: 24,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text(
                    'Yeni Gider Ekle',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),
                  DropdownButtonFormField<String>(
                    decoration: const InputDecoration(labelText: 'Gider Türü'),
                    value: localSelectedType,
                    items: ['Fatura', 'Kira', 'Malzeme (Hırdavat)', 'Mutfak/Çay', 'Diğer'].map((String value) {
                      return DropdownMenuItem<String>(
                        value: value,
                        child: Text(value),
                      );
                    }).toList(),
                    onChanged: (newValue) {
                      // setModalState kullanarak sadece dialog ekranını güncelliyoruz
                      setModalState(() {
                        localSelectedType = newValue!;
                      });
                    },
                  ),
                  TextField(
                    controller: _descController,
                    decoration: const InputDecoration(labelText: 'Açıklama (İsteğe bağlı)'),
                  ),
                  TextField(
                    controller: _amountController,
                    decoration: const InputDecoration(labelText: 'Tutar (₺)'),
                    keyboardType: TextInputType.number,
                  ),
                  const SizedBox(height: 24),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
                    onPressed: () => _addExpense(localSelectedType),
                    child: const Text('Gideri Kaydet', style: TextStyle(color: Colors.white)),
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            );
          },
        );
      },
    );
  }
}