/// Model untuk data pengguna aplikasi
class UserModel {
  final String id;
  final String name;
  final String email;
  final String avatarUrl;
  final String phoneNumber;

  UserModel({
    required this.id,
    required this.name,
    required this.email,
    required this.avatarUrl,
    this.phoneNumber = '',
  });

  /// Data pengguna default untuk demo
  factory UserModel.defaultUser() {
    return UserModel(
      id: 'user_001',
      name: 'Rizky Pratama',
      email: 'rizky.p@example.com',
      avatarUrl:
          'https://lh3.googleusercontent.com/aida-public/AB6AXuDxWKaw_1uH1j2dbjTXdT4Yzmx37ebZR-JJEhAGT8f7advmZyRm9CgdAwjpI9LUJCtjvkh6P3kblx03QbhgP6kSsBfeDIYTv-BabADgPkQpIAvH7FnnL4Ws3YG52m3IovQr6EOjYOU3T9jcEdWoZoe9bZFTBP98iw255pgHHsOCSXazhnfBFo5Xmtck3ok8MA05Eb-98ILUw9jFZ2mCo5KU9iUF27S1rrru_MCQOiW281RHyDfCmxBJ3e547dRShLNaNEMuFgeYUvO_',
      phoneNumber: '+62 812 3456 7890',
    );
  }

  /// Copy dengan modifikasi
  UserModel copyWith({
    String? id,
    String? name,
    String? email,
    String? avatarUrl,
    String? phoneNumber,
  }) {
    return UserModel(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      phoneNumber: phoneNumber ?? this.phoneNumber,
    );
  }
}
