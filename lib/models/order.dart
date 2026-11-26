import 'address.dart';
import 'order_line.dart';
import 'order_status.dart';
import 'payment_method.dart';
import 'service_type.dart';
import 'time_slot.dart';

/// A placed order. [reachedAt] records when each timeline stage happened;
/// the effective live status is derived from the demo clock, not stored.
class Order {
  const Order({
    required this.number,
    required this.userId,
    required this.service,
    required this.lines,
    required this.notes,
    required this.placedAt,
    required this.pickupDate,
    required this.pickupSlot,
    required this.deliveryDate,
    required this.deliverySlot,
    required this.address,
    required this.contactPhone,
    required this.subtotalUgx,
    required this.deliveryFeeUgx,
    required this.discountUgx,
    required this.totalUgx,
    this.appliedPromo,
    this.payment = PaymentMethod.cashOnDelivery,
    required this.status,
    required this.reachedAt,
    this.riderName,
    this.riderPhone,
  });

  final int number;
  final String userId;
  final ServiceType service;
  final List<OrderLine> lines;
  final String notes;
  final DateTime placedAt;

  final DateTime pickupDate;
  final TimeSlot pickupSlot;
  final DateTime deliveryDate;
  final TimeSlot deliverySlot;
  final Address address;
  final String contactPhone;

  final int subtotalUgx;
  final int deliveryFeeUgx;
  final int discountUgx;
  final int totalUgx;
  final String? appliedPromo;
  final PaymentMethod payment;

  final OrderStatus status;

  /// Stage -> wall-clock time it was reached. Absent key = not reached yet.
  final Map<OrderStatus, DateTime> reachedAt;
  final String? riderName;
  final String? riderPhone;

  int get itemCount => lines.fold(0, (sum, l) => sum + l.qty);

  DateTime get pickupEnd => pickupSlot.endOn(pickupDate);

  bool get cancellableNow =>
      !status.isTerminal &&
      (status == OrderStatus.placed || status == OrderStatus.pickedUp);

  Order copyWith({
    OrderStatus? status,
    Map<OrderStatus, DateTime>? reachedAt,
  }) => Order(
    number: number,
    userId: userId,
    service: service,
    lines: lines,
    notes: notes,
    placedAt: placedAt,
    pickupDate: pickupDate,
    pickupSlot: pickupSlot,
    deliveryDate: deliveryDate,
    deliverySlot: deliverySlot,
    address: address,
    contactPhone: contactPhone,
    subtotalUgx: subtotalUgx,
    deliveryFeeUgx: deliveryFeeUgx,
    discountUgx: discountUgx,
    totalUgx: totalUgx,
    appliedPromo: appliedPromo,
    payment: payment,
    status: status ?? this.status,
    reachedAt: reachedAt ?? this.reachedAt,
    riderName: riderName,
    riderPhone: riderPhone,
  );

  /// Same order with the live-derived status substituted.
  Order copyWithStatus(OrderStatus live) => copyWith(status: live);

  factory Order.fromJson(Map<String, dynamic> json) => Order(
    number: json['number'] as int,
    userId: json['userId'] as String,
    service: ServiceTypeX.fromName(json['service'] as String),
    lines: (json['lines'] as List)
        .map((e) => OrderLine.fromJson(e as Map<String, dynamic>))
        .toList(),
    notes: json['notes'] as String? ?? '',
    placedAt: DateTime.parse(json['placedAt'] as String),
    pickupDate: DateTime.parse(json['pickupDate'] as String),
    pickupSlot: TimeSlot.byId(json['pickupSlotId'] as String)!,
    deliveryDate: DateTime.parse(json['deliveryDate'] as String),
    deliverySlot: TimeSlot.byId(json['deliverySlotId'] as String)!,
    address: Address.fromJson(json['address'] as Map<String, dynamic>),
    contactPhone: json['contactPhone'] as String,
    subtotalUgx: json['subtotalUgx'] as int,
    deliveryFeeUgx: json['deliveryFeeUgx'] as int,
    discountUgx: json['discountUgx'] as int,
    totalUgx: json['totalUgx'] as int,
    appliedPromo: json['appliedPromo'] as String?,
    payment: PaymentMethod.fromName(json['payment'] as String? ?? 'cashOnDelivery'),
    status: OrderStatus.fromName(json['status'] as String),
    reachedAt: (json['reachedAt'] as Map<String, dynamic>? ?? {})
        .map(
          (k, v) => MapEntry(OrderStatus.fromName(k), DateTime.parse(v as String)),
        ),
    riderName: json['riderName'] as String?,
    riderPhone: json['riderPhone'] as String?,
  );

  Map<String, dynamic> toJson() => {
    'number': number,
    'userId': userId,
    'service': service.name,
    'lines': lines.map((l) => l.toJson()).toList(),
    'notes': notes,
    'placedAt': placedAt.toIso8601String(),
    'pickupDate': pickupDate.toIso8601String(),
    'pickupSlotId': pickupSlot.id,
    'deliveryDate': deliveryDate.toIso8601String(),
    'deliverySlotId': deliverySlot.id,
    'address': address.toJson(),
    'contactPhone': contactPhone,
    'subtotalUgx': subtotalUgx,
    'deliveryFeeUgx': deliveryFeeUgx,
    'discountUgx': discountUgx,
    'totalUgx': totalUgx,
    'appliedPromo': appliedPromo,
    'payment': payment.name,
    'status': status.name,
    'reachedAt': reachedAt.map((k, v) => MapEntry(k.name, v.toIso8601String())),
    'riderName': riderName,
    'riderPhone': riderPhone,
  };
}
