class Profile {
  const Profile({
    required this.name,
    required this.username,
    required this.age,
    required this.country,
    this.isDemo = false,
  });

  final String name;
  final String username;
  final int age;
  final String country;
  final bool isDemo;

  String get firstName => name.split(RegExp(r'\s+')).first;
}
