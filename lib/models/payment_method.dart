enum PaymentMethod { mobileMoney, card, cashOnDelivery;

  String get title => switch (this) {
    PaymentMethod.mobileMoney => 'Mobile Money',
    PaymentMethod.card => 'Card Payment',
    PaymentMethod.cashOnDelivery => 'Cash on delivery',
  };

  String get subtitle => switch (this) {
    PaymentMethod.mobileMoney => 'MTN / Airtel Uganda',
    PaymentMethod.card => 'Debit or Credit Card',
    PaymentMethod.cashOnDelivery => 'Pay when clothes are dropped',
  };

  static PaymentMethod fromName(String name) =>
      PaymentMethod.values.firstWhere((e) => e.name == name);
}
