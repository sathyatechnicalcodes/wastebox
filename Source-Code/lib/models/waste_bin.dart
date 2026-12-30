class WasteBin {
  const WasteBin({
    required this.id,
    required this.name,
    required this.location,
    required this.wasteType,
    required this.fillLevel,
    required this.capacityKg,
    required this.lastUpdated,
  });

  final String id;
  final String name;
  final String location;
  final String wasteType;
  final int fillLevel;
  final int capacityKg;
  final DateTime lastUpdated;

  String get status {
    if (fillLevel >= 80) return 'Full';
    if (fillLevel >= 40) return 'Half';
    return 'Empty';
  }

  WasteBin copyWith({
    String? id,
    String? name,
    String? location,
    String? wasteType,
    int? fillLevel,
    int? capacityKg,
    DateTime? lastUpdated,
  }) {
    return WasteBin(
      id: id ?? this.id,
      name: name ?? this.name,
      location: location ?? this.location,
      wasteType: wasteType ?? this.wasteType,
      fillLevel: fillLevel ?? this.fillLevel,
      capacityKg: capacityKg ?? this.capacityKg,
      lastUpdated: lastUpdated ?? this.lastUpdated,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'location': location,
        'wasteType': wasteType,
        'fillLevel': fillLevel,
        'capacityKg': capacityKg,
        'lastUpdated': lastUpdated.toIso8601String(),
      };

  factory WasteBin.fromJson(Map<String, dynamic> json) => WasteBin(
        id: json['id'] as String? ?? '',
        name: json['name'] as String? ?? '',
        location: json['location'] as String? ?? '',
        wasteType: json['wasteType'] as String? ?? 'General',
        fillLevel: (json['fillLevel'] as num?)?.toInt() ?? 0,
        capacityKg: (json['capacityKg'] as num?)?.toInt() ?? 40,
        lastUpdated: DateTime.tryParse(json['lastUpdated'] as String? ?? '') ??
            DateTime.now(),
      );
}

class PickupRequest {
  const PickupRequest({
    required this.id,
    required this.location,
    required this.wasteType,
    required this.status,
    required this.notes,
    required this.requestedAt,
  });

  final String id;
  final String location;
  final String wasteType;
  final String status;
  final String notes;
  final DateTime requestedAt;

  Map<String, dynamic> toJson() => {
        'id': id,
        'location': location,
        'wasteType': wasteType,
        'status': status,
        'notes': notes,
        'requestedAt': requestedAt.toIso8601String(),
      };

  factory PickupRequest.fromJson(Map<String, dynamic> json) => PickupRequest(
        id: json['id'] as String? ?? '',
        location: json['location'] as String? ?? '',
        wasteType: json['wasteType'] as String? ?? 'General',
        status: json['status'] as String? ?? 'pending',
        notes: json['notes'] as String? ?? '',
        requestedAt: DateTime.tryParse(json['requestedAt'] as String? ?? '') ??
            DateTime.now(),
      );
}
