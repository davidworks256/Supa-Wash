import 'catalog_item.dart';
import 'service_type.dart';

class OrderLine {
  const OrderLine({required this.item, required this.qty});

  final CatalogItem item;
  final int qty;

  int get lineTotal => item.unitPriceUgx * qty;

  /// "Shirt x2"
  String get summaryLabel => '${item.name} x$qty';

  factory OrderLine.fromJson(Map<String, dynamic> json) => OrderLine(
    item: CatalogItem(
      id: json['itemId'] as String,
      service: ServiceTypeX.fromName(json['service'] as String),
      name: json['name'] as String,
      unitPriceUgx: json['unitPrice'] as int,
    ),
    qty: json['qty'] as int,
  );

  Map<String, dynamic> toJson() => {
    'itemId': item.id,
    'service': item.service.name,
    'name': item.name,
    'unitPrice': item.unitPriceUgx,
    'qty': qty,
  };
}
