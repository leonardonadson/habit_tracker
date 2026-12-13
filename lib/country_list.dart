import 'dart:convert';

import 'package:http/http.dart' as http;

class Country {
  const Country(this.name, this.code, this.capital);

  final String name;
  final String code;
  final String capital;
}

const localCountries = [
  Country('África do Sul', 'ZA', 'Pretória'),
  Country('Alemanha', 'DE', 'Berlim'),
  Country('Austrália', 'AU', 'Camberra'),
  Country('Brasil', 'BR', 'Brasília'),
  Country('Canadá', 'CA', 'Ottawa'),
  Country('China', 'CN', 'Pequim'),
  Country('Estados Unidos', 'US', 'Washington, D.C.'),
  Country('França', 'FR', 'Paris'),
  Country('Índia', 'IN', 'Nova Délhi'),
  Country('Japão', 'JP', 'Tóquio'),
  Country('Reino Unido', 'GB', 'Londres'),
];

Future<List<Country>> fetchCountries() async {
  final client = http.Client();
  try {
    final url = Uri.https('api.worldbank.org', '/v2/country', {
      'format': 'json',
      'per_page': '400',
    });
    final response = await client.get(url).timeout(const Duration(seconds: 8));
    if (response.statusCode != 200) {
      throw http.ClientException('HTTP ${response.statusCode}', url);
    }

    final body = jsonDecode(utf8.decode(response.bodyBytes));
    if (body case [_, final List<dynamic> entries]) {
      return _parseCountries(entries);
    }
    throw const FormatException('Resposta de países inválida.');
  } finally {
    client.close();
  }
}

List<Country> _parseCountries(List<dynamic> entries) {
  final isoCode = RegExp(r'^[A-Z]{2}$');
  final localized = {
    for (final country in localCountries) country.code: country,
  };
  final result = <String, Country>{};

  // A resposta reúne países e regiões agregadas. Só países entram na seleção.
  for (final entry in entries) {
    if (entry
        case {
          'name': final String name,
          'iso2Code': final String code,
          'region': {'id': final String region},
          'capitalCity': final String capital,
        }
        when region != 'NA' &&
            isoCode.hasMatch(code) &&
            name.trim().isNotEmpty) {
      final translation = localized[code];
      result[code] = Country(
        translation?.name ?? name.trim(),
        code,
        capital.trim().isEmpty ? '' : translation?.capital ?? capital.trim(),
      );
    }
  }

  if (result.isEmpty) throw const FormatException('Lista de países vazia.');
  return result.values.toList()..sort(
    (first, second) =>
        countrySearchKey(first.name).compareTo(countrySearchKey(second.name)),
  );
}

final _accents = {
  RegExp('[áàâãä]'): 'a',
  RegExp('[éèêë]'): 'e',
  RegExp('[íìîï]'): 'i',
  RegExp('[óòôõö]'): 'o',
  RegExp('[úùûü]'): 'u',
  RegExp('ç'): 'c',
  RegExp('ñ'): 'n',
};

String countrySearchKey(String value) {
  return _accents.entries.fold(value.trim().toLowerCase(), (text, accent) {
    return text.replaceAll(accent.key, accent.value);
  });
}
