class Accessory {
  String name;
  double cost;

  Accessory({required this.name, required this.cost});
}

class WalletModel {
  String id;
  String name;
  double baseMaterialCost; // Deri, ip vb. temel maliyet
  List<Accessory> accessories; // Çıtçıt, fermuar, logo vb.

  WalletModel({
    required this.id,
    required this.name,
    required this.baseMaterialCost,
    required this.accessories,
  });

  // Toplam maliyeti hesaplayan yardımcı fonksiyon
  double get totalCost {
    double accCost = accessories.fold(0, (sum, item) => sum + item.cost);
    return baseMaterialCost + accCost;
  }
}

class Sale {
  DateTime date;
  WalletModel model;
  int quantity;
  double salePricePerUnit;

  Sale({
    required this.date,
    required this.model,
    required this.quantity,
    required this.salePricePerUnit,
  });
}