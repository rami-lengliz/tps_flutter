class User {
  int id;
  String email;
  String? password;

  User(this.id, this.email, {this.password});

  factory User.fromMap(Map<String, dynamic> map) => User(
        map["id"] ?? 0,
        map["email"] ?? "",
        password: map["password"],
      );

  Map<String, dynamic> toMap() => {
        "id": id,
        "email": email,
        "password": password,
      };

  @override
  String toString() {
    return 'User(id: $id, email: $email)';
  }
}