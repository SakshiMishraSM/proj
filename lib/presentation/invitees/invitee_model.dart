class Invitee {
  final int id;
  final String name;
  final String phone;
  final String address;
  final String? gift;
  final String add_note;

  Invitee({
    required this.id,
    required this.name,
    required this.phone,
    required this.address,
    required this.gift,
    this.add_note = '',
  });

  factory Invitee.fromJson(Map<String, dynamic> json) {
    return Invitee(
      id: json['id'],
      name: json['name'],
      phone: json['phone'],
      address: json['address'],
      gift: json['gift'].toString(),
      add_note: json['add_note'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (id != 0) 'id': id,
      'name': name,
      'phone': phone,
      'address': address,
      'gift': gift,
      'add_note': add_note,
    };
  }

  Invitee copyWith({
    int? id,
    String? name,
    String? phone,
    String? address,
    String? gift,
    String? add_note,
  }) {
    return Invitee(
      id: id ?? this.id,
      name: name ?? this.name,
      phone: phone ?? this.phone,
      address: address ?? this.address,
      gift: gift ?? this.gift,
      add_note: add_note ?? this.add_note,
    );
  }
}