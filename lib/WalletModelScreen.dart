import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

// 1. Aksesuar Modelimiz (Alt Kalemler)
class Accessory {
  String name;
  double cost;

  Accessory({required this.name, required this.cost});

  Map<String, dynamic> toJson() => {
        'name': name,
        'cost': cost,
      };

  factory Accessory.fromJson(Map<String, dynamic> json) => Accessory(
        name: json['name'],
        cost: json['cost'],
      );
}

// 2. Cüzdan Modelimiz (Ana Kalem)
class WalletModel {
  String name;
  double baseCost;
  List<Accessory> accessories;

  WalletModel({
    required this.name,
    required this.baseCost,
    required this.accessories,
  });

  // Toplam maliyeti otomatik hesaplayan fonksiyon (Temel Maliyet + Tüm Aksesuarlar)
  double get totalCost {
    double accTotal = accessories.fold(0, (sum, item) => sum + item.cost);
    return baseCost + accTotal;
  }

  Map<String, dynamic> toJson() => {
        'name': name,
        'baseCost': baseCost,
        'accessories': accessories.map((a) => a.toJson()).toList(),
      };

  factory WalletModel.fromJson(Map<String, dynamic> json) => WalletModel(
        name: json['name'],
        baseCost: json['baseCost'],
        accessories: (json['accessories'] as List).map((a) => Accessory.fromJson(a)).toList(),
      );
}

class WalletModelsScreen extends StatefulWidget {
  const WalletModelsScreen({super.key});

  @override
  State<WalletModelsScreen> createState() => _WalletModelsScreenState();
}

class _WalletModelsScreenState extends State<WalletModelsScreen> {
  List<WalletModel> walletModels = [];

  // Ana model için controller'lar
  final TextEditingController _modelNameController = TextEditingController();
  final TextEditingController _baseCostController = TextEditingController();
  
  // Aksesuar için controller'lar
  final TextEditingController _accNameController = TextEditingController();
  final TextEditingController _accCostController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadModels();
  }

  @override
  void dispose() {
    _modelNameController.dispose();
    _baseCostController.dispose();
    _accNameController.dispose();
    _accCostController.dispose();
    super.dispose();
  }

  // --- SHARED PREFERENCES İŞLEMLERİ ---

  Future<void> _loadModels() async {
    final prefs = await SharedPreferences.getInstance();
    final String? modelsString = prefs.getString('wallet_models_list');

    if (modelsString != null) {
      final List<dynamic> decodedList = jsonDecode(modelsString);
      setState(() {
        walletModels = decodedList.map((item) => WalletModel.fromJson(item)).toList();
      });
    }
  }

  Future<void> _saveModels() async {
    final prefs = await SharedPreferences.getInstance();
    final String encodedList = jsonEncode(walletModels.map((m) => m.toJson()).toList());
    await prefs.setString('wallet_models_list', encodedList);
  }

  // --- ARAYÜZ ---

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Cüzdan Modelleri')),
      body: walletModels.isEmpty
          ? const Center(child: Text('Henüz cüzdan modeli eklenmedi.'))
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: walletModels.length,
              itemBuilder: (context, index) {
                final model = walletModels[index];
                return Card(
                  elevation: 3,
                  margin: const EdgeInsets.only(bottom: 16),
                  child: ExpansionTile(
                    leading: const Icon(Icons.account_balance_wallet, color: Colors.blueGrey),
                    title: Text(model.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                    subtitle: Text(
                      'Temel: ${model.baseCost} ₺ | Toplam: ${model.totalCost} ₺',
                      style: const TextStyle(color: Colors.green, fontWeight: FontWeight.w600),
                    ),
                    children: [
                      const Divider(),
                      const Padding(
                        padding: EdgeInsets.symmetric(horizontal: 16.0, vertical: 4.0),
                        child: Align(
                          alignment: Alignment.centerLeft,
                          child: Text('Kullanılan Malzemeler:', style: TextStyle(fontWeight: FontWeight.bold)),
                        ),
                      ),
                      // Modelin içindeki aksesuarları listeliyoruz
                      ...model.accessories.map((acc) => ListTile(
                            dense: true,
                            title: Text(acc.name),
                            trailing: Text('${acc.cost} ₺'),
                          )),
                      ButtonBar(
                        children: [
                          TextButton.icon(
                            onPressed: () {
                              setState(() {
                                walletModels.removeAt(index);
                              });
                              _saveModels();
                            },
                            icon: const Icon(Icons.delete, color: Colors.red),
                            label: const Text('Modeli Sil', style: TextStyle(color: Colors.red)),
                          )
                        ],
                      )
                    ],
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddModelDialog(context),
        icon: const Icon(Icons.add),
        label: const Text('Yeni Model Ekle'),
        backgroundColor: Colors.blueGrey,
        foregroundColor: Colors.white,
      ),
    );
  }

  void _showAddModelDialog(BuildContext context) {
    // Dialog açıldığında önceki yazıları temizle
    _modelNameController.clear();
    _baseCostController.clear();
    _accNameController.clear();
    _accCostController.clear();
    
    // Sadece bu dialog içinde geçerli olacak geçici aksesuar listesi
    List<Accessory> tempAccessories = [];

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        // Alt pencere içinde anlık güncelleme yapabilmek için StatefulBuilder şart
        return StatefulBuilder(
          builder: (BuildContext context, StateSetter setModalState) {
            return Padding(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(context).viewInsets.bottom, // Klavye açılınca ekranı yukarı iter
                left: 16, right: 16, top: 24,
              ),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Text('Yeni Cüzdan Modeli', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold), textAlign: TextAlign.center),
                    const SizedBox(height: 10),
                    
                    // Ana Model Bilgileri
                    TextField(controller: _modelNameController, decoration: const InputDecoration(labelText: 'Model Adı (Örn: Slim Deri)')),
                    TextField(controller: _baseCostController, decoration: const InputDecoration(labelText: 'Temel Maliyet (Deri, İşçilik vb. - ₺)'), keyboardType: TextInputType.number),
                    
                    const Divider(height: 30, thickness: 2),
                    
                    // Aksesuar Ekleme Bölümü
                    const Text('Kullanılan Eşyalar / Aksesuarlar', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                    Row(
                      children: [
                        Expanded(child: TextField(controller: _accNameController, decoration: const InputDecoration(labelText: 'Eşya Adı (Fermuar vb.)'))),
                        const SizedBox(width: 10),
                        Expanded(child: TextField(controller: _accCostController, decoration: const InputDecoration(labelText: 'Maliyeti (₺)'), keyboardType: TextInputType.number)),
                        IconButton(
                          icon: const Icon(Icons.add_circle, color: Colors.green, size: 36),
                          onPressed: () {
                            if (_accNameController.text.isNotEmpty && _accCostController.text.isNotEmpty) {
                              setModalState(() {
                                tempAccessories.add(Accessory(
                                  name: _accNameController.text,
                                  cost: double.tryParse(_accCostController.text) ?? 0.0,
                                ));
                                _accNameController.clear();
                                _accCostController.clear();
                              });
                            }
                          },
                        )
                      ],
                    ),
                    const SizedBox(height: 10),

                    // Eklenen Aksesuarların Önizleme Listesi
                    if (tempAccessories.isNotEmpty)
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(color: Colors.grey.shade200, borderRadius: BorderRadius.circular(10)),
                        child: Column(
                          children: tempAccessories.map((acc) => Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text('- ${acc.name}'),
                              Text('${acc.cost} ₺', style: const TextStyle(fontWeight: FontWeight.bold)),
                            ],
                          )).toList(),
                        ),
                      ),

                    const SizedBox(height: 24),
                    
                    // Modeli Kaydetme Butonu
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(backgroundColor: Colors.blueGrey, padding: const EdgeInsets.symmetric(vertical: 12)),
                      onPressed: () {
                        if (_modelNameController.text.isEmpty || _baseCostController.text.isEmpty) return;

                        final newModel = WalletModel(
                          name: _modelNameController.text,
                          baseCost: double.tryParse(_baseCostController.text) ?? 0.0,
                          accessories: List.from(tempAccessories), // Listeyi kopyalayarak aktarıyoruz
                        );

                        setState(() {
                          walletModels.add(newModel);
                        });
                        _saveModels();
                        Navigator.pop(context); // Pencereyi kapat
                      },
                      child: const Text('Cüzdan Modelini Kaydet', style: TextStyle(color: Colors.white, fontSize: 16)),
                    ),
                    const SizedBox(height: 20),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }
}