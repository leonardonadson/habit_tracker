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

  factory Profile.fromJson(Map<String, dynamic> values) => Profile(
    name: values['name'] as String,
    username: values['username'] as String,
    age: values['age'] as int,
    country: values['country'] as String,
    isDemo: values['isDemo'] as bool? ?? false,
  );

  Map<String, Object> toJson() => {
    'name': name,
    'username': username,
    'age': age,
    'country': country,
    'isDemo': isDemo,
  };
}

String? validateProfileAge(String? value) {
  final age = int.tryParse(value?.trim() ?? '');
  return age == null || age < 1 || age > 120
      ? 'Informe uma idade de 1 a 120.'
      : null;
}
