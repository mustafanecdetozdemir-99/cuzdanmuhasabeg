import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert'; // JSON işlemleri için

// 1. İşçi Modelimizi Oluşturuyoruz (JSON'a çevirebilmek için)
class Worker {
  String name;
  String role;
  double dailyWage;

  Worker({required this.name, required this.role, required this.dailyWage});

  // Obje -> JSON (Kaydederken)
  Map<String, dynamic> toJson() => {
        'name': name,
        'role': role,
        'dailyWage': dailyWage,
      };

  // JSON -> Obje (Okurken)
  factory Worker.fromJson(Map<String, dynamic> json) => Worker(
        name: json['name'],
        role: json['role'],
        dailyWage: json['dailyWage'],
      );
}

class WorkersScreen extends StatefulWidget {
  const WorkersScreen({super.key});

  @override
  State<WorkersScreen> createState() => _WorkersScreenState();
}

class _WorkersScreenState extends State<WorkersScreen> {
  // İşçi listemiz
  List<Worker> workers = [];

  // TextField'lardan veri almak için Controller'lar
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _roleController = TextEditingController();
  final TextEditingController _wageController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadWorkers(); // Sayfa açıldığında kayıtlı işçileri yükle
  }

  @override
  void dispose() {
    // Hafıza sızıntısını önlemek için controller'ları temizliyoruz
    _nameController.dispose();
    _roleController.dispose();
    _wageController.dispose();
    super.dispose();
  }

  // --- SHARED PREFERENCES İŞLEMLERİ ---

  // Verileri Yükle
  Future<void> _loadWorkers() async {
    final prefs = await SharedPreferences.getInstance();
    final String? workersString = prefs.getString('workers_list');

    if (workersString != null) {
      final List<dynamic> decodedList = jsonDecode(workersString);
      setState(() {
        workers = decodedList.map((item) => Worker.fromJson(item)).toList();
      });
    }
  }

  // Verileri Kaydet
  Future<void> _saveWorkers() async {
    final prefs = await SharedPreferences.getInstance();
    final String encodedList = jsonEncode(workers.map((w) => w.toJson()).toList());
    await prefs.setString('workers_list', encodedList);
  }

  // Yeni İşçi Ekleme Fonksiyonu
  void _addWorker() {
    if (_nameController.text.isEmpty || _wageController.text.isEmpty) return;

    final newWorker = Worker(
      name: _nameController.text,
      role: _roleController.text.isEmpty ? 'Belirtilmedi' : _roleController.text,
      dailyWage: double.tryParse(_wageController.text) ?? 0.0,
    );

    setState(() {
      workers.add(newWorker);
    });

    _saveWorkers(); // Listeye ekledikten sonra kaydet

    // Formu temizle ve pencereyi kapat
    _nameController.clear();
    _roleController.clear();
    _wageController.clear();
    Navigator.pop(context);
  }

  // --- ARAYÜZ ---

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('İşçi Yönetimi')),
      // 2. ListView.builder ile listemizi dinamik hale getirdik
      body: workers.isEmpty
          ? const Center(child: Text('Henüz işçi eklenmedi.'))
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: workers.length,
              itemBuilder: (context, index) {
                final worker = workers[index];
                return Card(
                  child: ListTile(
                    leading: const CircleAvatar(
                      backgroundColor: Colors.orange,
                      child: Icon(Icons.person, color: Colors.white),
                    ),
                    title: Text(worker.name),
                    subtitle: Text('${worker.role} | Günlük Yevmiye: ${worker.dailyWage} ₺'),
                    trailing: IconButton(
                      icon: const Icon(Icons.delete, color: Colors.red), // Silme butonu ekledik
                      onPressed: () {
                        setState(() {
                          workers.removeAt(index);
                        });
                        _saveWorkers(); // Sildikten sonra güncel listeyi kaydet
                      },
                      tooltip: 'İşçiyi Sil',
                    ),
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddWorkerDialog(context),
        icon: const Icon(Icons.person_add),
        label: const Text('İşçi Ekle'),
        backgroundColor: Colors.orange,
      ),
    );
  }

  void _showAddWorkerDialog(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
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
                'Yeni İşçi Kaydı',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              // Controller'ları bağladık
              TextField(
                controller: _nameController,
                decoration: const InputDecoration(labelText: 'Ad Soyad'),
              ),
              TextField(
                controller: _roleController,
                decoration: const InputDecoration(labelText: 'Görevi (Kesim, Dikim vb.)'),
              ),
              TextField(
                controller: _wageController,
                decoration: const InputDecoration(labelText: 'Günlük Ücret (₺)'),
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: Colors.orange),
                onPressed: _addWorker, // Butona basılınca fonksiyon çalışacak
                child: const Text('İşçiyi Kaydet', style: TextStyle(color: Colors.white)),
              ),
              const SizedBox(height: 20),
            ],
          ),
        );
      },
    );
  }
}