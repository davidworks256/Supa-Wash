import 'service_type.dart';

/// A priced laundry item in a service's catalog.
class CatalogItem {
  const CatalogItem({
    required this.id,
    required this.service,
    required this.name,
    required this.unitPriceUgx,
  });

  final String id; // e.g. "wf_shirt"
  final ServiceType service;
  final String name; // Shirt / Trousers / Dress / Bedsheet / Towel
  final int unitPriceUgx;
}
