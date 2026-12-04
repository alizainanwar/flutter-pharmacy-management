/// A shop that receives stock from the central store.
class Shop {
  final String id;
  final String name;
  final String address;
  final String phone;

  const Shop({
    required this.id,
    required this.name,
    this.address = '',
    this.phone = '',
  });

  factory Shop.fromMap(Map<String, dynamic> map) {
    return Shop(
      id: map['id']?.toString() ?? '',
      name: map['name'] as String? ?? '',
      // Table column is `address`; accept `location` too.
      address: map['address'] as String? ?? map['location'] as String? ?? '',
      phone: map['phone'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'address': address,
      'phone': phone,
    };
  }
}
