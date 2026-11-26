enum OrderStatus {
  placed,
  pickedUp,
  washing,
  ready,
  outForDelivery,
  delivered,
  cancelled;

  /// Index along the 6-step tracking timeline (cancelled is off-timeline).
  int get stepIndex => switch (this) {
    OrderStatus.placed => 0,
    OrderStatus.pickedUp => 1,
    OrderStatus.washing => 2,
    OrderStatus.ready => 3,
    OrderStatus.outForDelivery => 4,
    OrderStatus.delivered => 5,
    OrderStatus.cancelled => -1,
  };

  bool get isCancelled => this == OrderStatus.cancelled;

  bool get isActive => !isCancelled && this != OrderStatus.delivered;

  bool get isTerminal =>
      this == OrderStatus.delivered || this == OrderStatus.cancelled;

  String get timelineLabel => switch (this) {
    OrderStatus.placed => 'Order placed',
    OrderStatus.pickedUp => 'Picked up',
    OrderStatus.washing => 'Washing',
    OrderStatus.ready => 'Ready',
    OrderStatus.outForDelivery => 'Out for delivery',
    OrderStatus.delivered => 'Delivered',
    OrderStatus.cancelled => 'Cancelled',
  };

  /// Short label for status chips on Home/History.
  String get chipLabel => switch (this) {
    OrderStatus.placed => 'Placed',
    OrderStatus.pickedUp => 'Picked up',
    OrderStatus.washing => 'Washing',
    OrderStatus.ready => 'Ready',
    OrderStatus.outForDelivery => 'Out for delivery',
    OrderStatus.delivered => 'Delivered',
    OrderStatus.cancelled => 'Cancelled',
  };

  static List<OrderStatus> get timelineSteps => const [
    placed,
    pickedUp,
    washing,
    ready,
    outForDelivery,
    delivered,
  ];

  static OrderStatus fromName(String name) =>
      OrderStatus.values.firstWhere((e) => e.name == name);
}
