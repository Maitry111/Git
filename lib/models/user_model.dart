class UserModel {
  final String name;
  final String email;
  final double? monthlyBudget;

  const UserModel({
    required this.name,
    required this.email,
    this.monthlyBudget,
  });

  UserModel copyWith({
    String? name,
    String? email,
    double? monthlyBudget,
  }) {
    return UserModel(
      name: name ?? this.name,
      email: email ?? this.email,
      monthlyBudget: monthlyBudget ?? this.monthlyBudget,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'email': email,
      'monthlyBudget': monthlyBudget,
    };
  }

  factory UserModel.fromMap(Map<String, dynamic> map) {
    return UserModel(
      name: (map['name'] as String?) ?? 'User',
      email: (map['email'] as String?) ?? '',
      monthlyBudget: (map['monthlyBudget'] as num?)?.toDouble(),
    );
  }
}