import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

// 1. Satış Modelimiz
class Sale {
  String modelName;
  int quantity;
  double unitPrice;
  String date;

  Sale({
    required this.modelName,
    required this.quantity,
    required this.unitPrice,
    required this.date,
  });

  // Toplam kazancı hesaplayan fonksiyon
  double get totalPrice => quantity * unitPrice;

  Map<String, dynamic> toJson() => {
        'modelName': modelName,
        'quantity': quantity,
        'unitPrice': unitPrice,
        'date': date,
      };

  factory Sale.fromJson(Map<String, dynamic> json) => Sale(
        modelName: json['modelName'],
        quantity: json['quantity'],
        unitPrice: json['unitPrice'],
        date: json['date'],
      );
}

class SalesScreen extends StatefulWidget {
  const SalesScreen({super.key});

  @override
  State<SalesScreen> createState() => _SalesScreenState();
}

class _SalesScreenState extends State<SalesScreen> {
  // Kayıtlı cüzdan modellerinin isimlerini tutacağımız liste
  List<String> availableModels = [];
  
  // Geçmiş satışları tutacağımız liste
  List<Sale> sales = [];

  String? selectedModel;
  final TextEditingController _quantityController = TextEditingController();
  final TextEditingController _priceController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadAvailableModels(); // Önce üretilen cüzdan modellerini çek
    _loadSales();           // Sonra geçmiş satışları çek
  }

  @override
  void dispose() {
    _quantityController.dispose();
    _priceController.dispose();
    super.dispose();
  }

  // --- SHARED PREFERENCES İŞLEMLERİ ---

  // Cüzdan Modelleri sayfasından kaydedilen modelleri okuyoruz
  Future<void> _loadAvailableModels() async {
    final prefs = await SharedPreferences.getInstance();
    final String? modelsString = prefs.getString('wallet_models_list');

    if (modelsString != null) {
      final List<dynamic> decodedList = jsonDecode(modelsString);
      setState(() {
        // Sadece isimlerini alıp listeye ekliyoruz
        availableModels = decodedList.map((item) => item['name'] as String).toList();
      });
    }
  }

  // Geçmiş satışları okuyoruz
  Future<void> _loadSales() async {
    final prefs = await SharedPreferences.getInstance();
    final String? salesString = prefs.getString('sales_list');

    if (salesString != null) {
      final List<dynamic> decodedList = jsonDecode(salesString);
      setState(() {
        sales = decodedList.map((item) => Sale.fromJson(item)).toList();
      });
    }
  }

  // Satışları kaydediyoruz
  Future<void> _saveSales() async {
    final prefs = await SharedPreferences.getInstance();
    final String encodedList = jsonEncode(sales.map((s) => s.toJson()).toList());
    await prefs.setString('sales_list', encodedList);
  }

  void _addSale() {
    if (selectedModel == null || _quantityController.text.isEmpty || _priceController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Lütfen tüm alanları doldurun!'), backgroundColor: Colors.red),
      );
      return;
    }

    final now = DateTime.now();
    final dateString = "${now.day.toString().padLeft(2, '0')}-${now.month.toString().padLeft(2, '0')}-${now.year} ${now.hour}:${now.minute.toString().padLeft(2, '0')}";

    final newSale = Sale(
      modelName: selectedModel!,
      quantity: int.tryParse(_quantityController.text) ?? 1,
      unitPrice: double.tryParse(_priceController.text) ?? 0.0,
      date: dateString,
    );

    setState(() {
      sales.insert(0, newSale); // En yeni satış en üste gelsin
      
      // Formu sıfırla
      selectedModel = null;
      _quantityController.clear();
      _priceController.clear();
    });

    _saveSales();
    
    // Başarı mesajı göster
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Satış başarıyla kaydedildi!'), backgroundColor: Colors.green),
    );
    
    // Klavyeyi kapat
    FocusScope.of(context).unfocus();
  }

  // --- ARAYÜZ ---

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Satış İşlemleri')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // --- ÜST KISIM: SATIŞ FORMU ---
            Card(
              elevation: 4,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  children: [
                    // Eğer model yoksa uyarı göster, varsa Dropdown göster
                    availableModels.isEmpty
                        ? const Text('Önce "Cüzdan Modelleri" sayfasından model eklemelisiniz!', style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold))
                        : DropdownButtonFormField<String>(
                            decoration: const InputDecoration(labelText: 'Satılan Modeli Seçin', border: OutlineInputBorder()),
                            value: selectedModel,
                            items: availableModels.map((String value) {
                              return DropdownMenuItem<String>(
                                value: value,
                                child: Text(value),
                              );
                            }).toList(),
                            onChanged: (newValue) {
                              setState(() {
                                selectedModel = newValue;
                              });
                            },
                          ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          flex: 1,
                          child: TextField(
                            controller: _quantityController,
                            decoration: const InputDecoration(labelText: 'Adet', border: OutlineInputBorder()),
                            keyboardType: TextInputType.number,
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          flex: 2,
                          child: TextField(
                            controller: _priceController,
                            decoration: const InputDecoration(labelText: 'Birim Fiyatı (₺)', border: OutlineInputBorder()),
                            keyboardType: TextInputType.number,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        minimumSize: const Size(double.infinity, 50),
                        backgroundColor: Colors.green,
                        foregroundColor: Colors.white,
                      ),
                      icon: const Icon(Icons.point_of_sale),
                      label: const Text('Satışı Kaydet', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                      onPressed: availableModels.isEmpty ? null : _addSale, // Model yoksa butonu devre dışı bırak
                    ),
                  ],
                ),
              ),
            ),
            
            const SizedBox(height: 24),
            const Text('Geçmiş Satışlar', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const Divider(),
            
            // --- ALT KISIM: SATIŞ LİSTESİ ---
            // Expanded, listenin kalan tüm boşluğu kaplamasını ve kaydırılabilir olmasını sağlar
            Expanded(
              child: sales.isEmpty
                  ? const Center(child: Text('Henüz satış yapılmadı.', style: TextStyle(color: Colors.grey)))
                  : ListView.builder(
                      itemCount: sales.length,
                      itemBuilder: (context, index) {
                        final sale = sales[index];
                        return Card(
                          child: ListTile(
                            leading: CircleAvatar(
                              backgroundColor: Colors.green.shade100,
                              child: const Icon(Icons.check_circle, color: Colors.green),
                            ),
                            title: Text('${sale.quantity}x ${sale.modelName}', style: const TextStyle(fontWeight: FontWeight.bold)),
                            subtitle: Text('Tarih: ${sale.date}\nBirim Fiyat: ${sale.unitPrice} ₺'),
                            isThreeLine: true,
                            trailing: Text(
                              '+ ${sale.totalPrice} ₺',
                              style: const TextStyle(color: Colors.green, fontWeight: FontWeight.bold, fontSize: 16),
                            ),
                            onLongPress: () {
                              // Satışı iptal etme (silme) özelliği
                              showDialog(
                                context: context,
                                builder: (context) => AlertDialog(
                                  title: const Text('Satışı İptal Et'),
                                  content: const Text('Bu satışı silmek istediğinize emin misiniz?'),
                                  actions: [
                                    TextButton(onPressed: () => Navigator.pop(context), child: const Text('Vazgeç')),
                                    TextButton(
                                      onPressed: () {
                                        setState(() {
                                          sales.removeAt(index);
                                        });
                                        _saveSales();
                                        Navigator.pop(context);
                                      },
                                      child: const Text('Sil', style: TextStyle(color: Colors.red)),
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}