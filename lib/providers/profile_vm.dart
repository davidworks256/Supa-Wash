import 'package:flutter/material.dart';

import '../models/address.dart';
import '../repositories/order_repository.dart';

class ProfileVM extends ChangeNotifier {
  ProfileVM(this._repo) : _addresses = _repo.loadAddresses();

  OrderRepository _repo;
  List<Address> _addresses;

  /// Adopts the real persisted store once async seeding is done.
  void rebase(OrderRepository repo) {
    _repo = repo;
    _addresses = repo.loadAddresses();
    notifyListeners();
  }

  bool orderUpdates = true;
  bool promotions = false;

  List<Address> get addresses => List.unmodifiable(_addresses);

  Address? get defaultAddress =>
      _addresses.where((a) => a.isDefault).firstOrNull ?? _addresses.firstOrNull;

  Future<void> addAddress(Address address) async {
    _addresses = [..._addresses, address];
    await _persist();
    notifyListeners();
  }

  Future<void> updateAddress(Address address) async {
    _addresses = [
      for (final a in _addresses) a.id == address.id ? address : a,
    ];
    await _persist();
    notifyListeners();
  }

  Future<void> deleteAddress(String id) async {
    _addresses = _addresses.where((a) => a.id != id).toList();
    await _persist();
    notifyListeners();
  }

  void setOrderUpdates(bool v) {
    orderUpdates = v;
    notifyListeners();
  }

  void setPromotions(bool v) {
    promotions = v;
    notifyListeners();
  }

  Future<void> _persist() => _repo.saveAddresses(_addresses);
}
