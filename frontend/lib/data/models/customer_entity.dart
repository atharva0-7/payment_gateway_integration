class CustomerEntity {
  final String name;
  final String email;
  final String phone;

  const CustomerEntity({
    required this.name,
    required this.email,
    required this.phone,
  });

  CustomerEntity copyWith({String? name, String? email, String? phone}) {
    return CustomerEntity(
      name: name ?? this.name,
      email: email ?? this.email,
      phone: phone ?? this.phone,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is CustomerEntity &&
        other.name == name &&
        other.email == email &&
        other.phone == phone;
  }

  @override
  int get hashCode => Object.hash(name, email, phone);
}
