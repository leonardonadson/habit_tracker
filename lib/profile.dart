class Profile {
  const Profile({
    required this.name,
    required this.username,
    required this.age,
    required this.country,
  });

  final String name;
  final String username;
  final int age;
  final String country;

  String get firstName => name.split(RegExp(r'\s+')).first;
}
