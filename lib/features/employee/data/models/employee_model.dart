class EmployeeModel {
  final int? id;
  final String firstName;
  final String lastName;
  final String email;
  final String avatar;

  EmployeeModel({
    this.id,
    required this.firstName,
    required this.lastName,
    required this.email,
    required this.avatar,
  });

  String get fullName => '$firstName $lastName';

  factory EmployeeModel.fromJson(Map<String, dynamic> json) {
    return EmployeeModel(
      id: json['id'],
      firstName: json['first_name'] ?? '',
      lastName: json['last_name'] ?? '',
      email: json['email'] ?? '',
      avatar: json['avatar'] ?? '',
    );
  }

  /// For newly added employees (POST response only returns name/job/id)
  factory EmployeeModel.fromCreateJson(Map<String, dynamic> json) {
    return EmployeeModel(
      id: int.tryParse(json['id']?.toString() ?? ''),
      firstName: json['name'] ?? '',
      lastName: '',
      email: '',
      avatar: '',
    );
  }

  Map<String, dynamic> toJson() => {
    'name': fullName,
    'job': email, // used for create endpoint
  };
}