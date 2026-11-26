import '../models/catalog_item.dart';
import '../models/service_type.dart';

/// Static price lists per service (UGX), matching the wireframes.
abstract final class CatalogRepository {
  static const washAndFold = [
    CatalogItem(id: 'wf_shirt', service: ServiceType.washAndFold, name: 'Shirt', unitPriceUgx: 2500),
    CatalogItem(id: 'wf_trousers', service: ServiceType.washAndFold, name: 'Trousers', unitPriceUgx: 3500),
    CatalogItem(id: 'wf_dress', service: ServiceType.washAndFold, name: 'Dress', unitPriceUgx: 5000),
    CatalogItem(id: 'wf_bedsheet', service: ServiceType.washAndFold, name: 'Bedsheet', unitPriceUgx: 7000),
    CatalogItem(id: 'wf_towel', service: ServiceType.washAndFold, name: 'Towel', unitPriceUgx: 2000),
  ];

  static const dryCleaning = [
    CatalogItem(id: 'dc_suit', service: ServiceType.dryCleaning, name: 'Suit', unitPriceUgx: 15000),
    CatalogItem(id: 'dc_dress', service: ServiceType.dryCleaning, name: 'Cocktail dress', unitPriceUgx: 12000),
    CatalogItem(id: 'dc_blazer', service: ServiceType.dryCleaning, name: 'Blazer', unitPriceUgx: 9000),
    CatalogItem(id: 'dc_coat', service: ServiceType.dryCleaning, name: 'Winter coat', unitPriceUgx: 14000),
    CatalogItem(id: 'dc_tie', service: ServiceType.dryCleaning, name: 'Silk tie', unitPriceUgx: 4000),
  ];

  static const ironingOnly = [
    CatalogItem(id: 'ir_shirt', service: ServiceType.ironingOnly, name: 'Shirt', unitPriceUgx: 1500),
    CatalogItem(id: 'ir_trousers', service: ServiceType.ironingOnly, name: 'Trousers', unitPriceUgx: 2000),
    CatalogItem(id: 'ir_dress', service: ServiceType.ironingOnly, name: 'Dress', unitPriceUgx: 3000),
    CatalogItem(id: 'ir_bedside', service: ServiceType.ironingOnly, name: 'Bedside sheet', unitPriceUgx: 2500),
    CatalogItem(id: 'ir_towel', service: ServiceType.ironingOnly, name: 'Towel', unitPriceUgx: 1000),
  ];

  static const bedding = [
    CatalogItem(id: 'bd_duvet', service: ServiceType.bedding, name: 'Duvet cover', unitPriceUgx: 8000),
    CatalogItem(id: 'bd_sheet', service: ServiceType.bedding, name: 'Bedsheet', unitPriceUgx: 7000),
    CatalogItem(id: 'bd_pillowcase', service: ServiceType.bedding, name: 'Pillowcases (pair)', unitPriceUgx: 3000),
    CatalogItem(id: 'bd_blanket', service: ServiceType.bedding, name: 'Blanket', unitPriceUgx: 6000),
    CatalogItem(id: 'bd_mattress', service: ServiceType.bedding, name: 'Mattress protector', unitPriceUgx: 9000),
  ];

  static List<CatalogItem> forService(ServiceType s) => switch (s) {
    ServiceType.washAndFold => washAndFold,
    ServiceType.dryCleaning => dryCleaning,
    ServiceType.ironingOnly => ironingOnly,
    ServiceType.bedding => bedding,
  };

  /// Wash-and-fold weight option shown as a dashed info box.
  static const weightBagLabel = '5kg bag';
  static const weightBagEstimateUgx = 20000;
}
