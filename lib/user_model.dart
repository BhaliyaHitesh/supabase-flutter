class UserModel {
  final String id;
  final String userName;
  final String mobile;
  final String password;

  UserModel({
    required this.id,
    required this.userName,
    required this.mobile,
    required this.password,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'].toString(),
      userName: json['user_name'].toString(),
      mobile: json['mobile_number'].toString(),
      password: json['password'].toString(),
    );
  }
}
