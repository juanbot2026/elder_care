class Elder {
  final int id;
  final String name;
  final String? photoUrl;
  final int age;
  final String? condition;
  final String? notes;
  final DateTime? birthDate;
  final String? bloodType;
  final List<EmergencyContact> emergencyContacts;

  Elder({
    required this.id,
    required this.name,
    this.photoUrl,
    required this.age,
    this.condition,
    this.notes,
    this.birthDate,
    this.bloodType,
    this.emergencyContacts = const [],
  });

  factory Elder.fromJson(Map<String, dynamic> json) {
    return Elder(
      id: json['id'] ?? 0,
      name: json['name'] ?? '',
      photoUrl: json['photo_url'],
      age: json['age'] ?? 0,
      condition: json['condition'],
      notes: json['notes'],
      birthDate: json['birth_date'] != null 
          ? DateTime.tryParse(json['birth_date']) 
          : null,
      bloodType: json['blood_type'],
      emergencyContacts: json['emergency_contacts'] != null
          ? (json['emergency_contacts'] as List)
              .map((c) => EmergencyContact.fromJson(c))
              .toList()
          : [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'photo_url': photoUrl,
      'age': age,
      'condition': condition,
      'notes': notes,
      'birth_date': birthDate?.toIso8601String(),
      'blood_type': bloodType,
      'emergency_contacts': emergencyContacts.map((c) => c.toJson()).toList(),
    };
  }

  Elder copyWith({
    int? id,
    String? name,
    String? photoUrl,
    int? age,
    String? condition,
    String? notes,
    DateTime? birthDate,
    String? bloodType,
    List<EmergencyContact>? emergencyContacts,
  }) {
    return Elder(
      id: id ?? this.id,
      name: name ?? this.name,
      photoUrl: photoUrl ?? this.photoUrl,
      age: age ?? this.age,
      condition: condition ?? this.condition,
      notes: notes ?? this.notes,
      birthDate: birthDate ?? this.birthDate,
      bloodType: bloodType ?? this.bloodType,
      emergencyContacts: emergencyContacts ?? this.emergencyContacts,
    );
  }
}

class EmergencyContact {
  final int id;
  final String name;
  final String phone;
  final String? relationship;

  EmergencyContact({
    required this.id,
    required this.name,
    required this.phone,
    this.relationship,
  });

  factory EmergencyContact.fromJson(Map<String, dynamic> json) {
    return EmergencyContact(
      id: json['id'] ?? 0,
      name: json['name'] ?? '',
      phone: json['phone'] ?? '',
      relationship: json['relationship'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'phone': phone,
      'relationship': relationship,
    };
  }
}
