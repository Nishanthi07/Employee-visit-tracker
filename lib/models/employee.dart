class Visit {
  final int? id;
  final String name;
  final String phone;
  final String visitDate;
  final double latitude;
  final double longitude;
  final String status;
  final String remark;

  Visit({
    this.id,
    required this.name,
    required this.phone,
    required this.visitDate,
    required this.latitude,
    required this.longitude,
    required this.status,
    required this.remark,
  });

  factory Visit.fromJson(Map<String, dynamic> json) {
    return Visit(
      id: json['id'] is int
          ? json['id']
          : int.tryParse(json['id'].toString()),
      name: json['name']?.toString() ?? '',
      phone: json['phone']?.toString() ?? '',
      visitDate: json['visit_date']?.toString() ?? '',
      latitude: double.tryParse(
        json['latitude'].toString(),
      ) ??
          0.0,
      longitude: double.tryParse(
        json['longitude'].toString(),
      ) ??
          0.0,
      status: json['status']?.toString() ?? 'Pending',
      remark: json['remark']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'phone': phone,
      'visit_date': visitDate,
      'latitude': latitude,
      'longitude': longitude,
      'status': status,
      'remark': remark,
    };
  }
}