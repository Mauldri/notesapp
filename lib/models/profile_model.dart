class ProfileModel {
  final int? profileId;
  final String nama;
  final String hobi;
  final String tanggalLahir;
  final String fotoProfil;
  final String createdAt;
  final String updatedAt;

  ProfileModel({
    this.profileId,
    required this.nama,
    required this.hobi,
    required this.tanggalLahir,
    required this.fotoProfil,
    required this.createdAt,
    required this.updatedAt,
  });

  factory ProfileModel.fromMap(Map<String, dynamic> json) => ProfileModel(
    profileId: json['profileId'],
    nama: json['nama'] ?? '',
    hobi: json['hobi'] ?? '',
    tanggalLahir: json['tanggalLahir'] ?? '',
    fotoProfil: json['fotoProfil'] ?? 'assets/images/default_profile.png',
    createdAt: json['createdAt'] ?? DateTime.now().toIso8601String(),
    updatedAt: json['updatedAt'] ?? DateTime.now().toIso8601String(),
  );

  Map<String, dynamic> toMap() => {
    'profileId': profileId,
    'nama': nama,
    'hobi': hobi,
    'tanggalLahir': tanggalLahir,
    'fotoProfil': fotoProfil,
    'createdAt': createdAt,
    'updatedAt': updatedAt,
  };

  Map<String, dynamic> toMapForInsert() => {
    // profileId is excluded because it's autoincremented
    'nama': nama,
    'hobi': hobi,
    'tanggalLahir': tanggalLahir,
    'fotoProfil': fotoProfil,
    'createdAt': createdAt,
    'updatedAt': updatedAt,
  };


  ProfileModel copyWith({
    int? profileId,
    String? nama,
    String? hobi,
    String? tanggalLahir,
    String? fotoProfil,
    String? createdAt,
    String? updatedAt,
  }) {
    return ProfileModel(
      profileId: profileId ?? this.profileId,
      nama: nama ?? this.nama,
      hobi: hobi ?? this.hobi,
      tanggalLahir: tanggalLahir ?? this.tanggalLahir,
      fotoProfil: fotoProfil ?? this.fotoProfil,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}