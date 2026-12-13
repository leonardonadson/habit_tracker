import 'package:material_ui/material_ui.dart';

import 'country_list.dart';

class CountryPicker extends StatefulWidget {
  const CountryPicker({super.key});

  @override
  State<CountryPicker> createState() => _CountryPickerState();
}

class _CountryPickerState extends State<CountryPicker> {
  List<Country> _countries = const [];
  bool _loading = true;
  bool _usingLocal = false;
  String _query = '';

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final countries = await fetchCountries();
      if (!mounted) return;
      setState(() {
        _countries = countries;
        _usingLocal = false;
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _countries = localCountries;
        _usingLocal = true;
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final matches = _countries.where((country) {
      return countrySearchKey(
        '${country.name} ${country.code} ${country.capital}',
      ).contains(_query);
    }).toList();
    final theme = Theme.of(context);

    return Dialog(
      child: SizedBox(
        width: 460,
        height: 520,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Semantics(
                      header: true,
                      child: Text(
                        'Escolher país',
                        style: theme.textTheme.titleLarge,
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: 'Fechar lista de países',
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              TextField(
                decoration: const InputDecoration(
                  labelText: 'Buscar por país, sigla ou capital',
                  prefixIcon: Icon(Icons.search),
                ),
                onChanged: (value) =>
                    setState(() => _query = countrySearchKey(value)),
              ),
              const SizedBox(height: 10),
              if (_loading)
                const Expanded(
                  child: Center(
                    child: CircularProgressIndicator(
                      semanticsLabel: 'Carregando países',
                    ),
                  ),
                )
              else ...[
                Semantics(
                  container: true,
                  liveRegion: true,
                  child: Text(
                    _usingLocal
                        ? 'Banco Mundial indisponível. Exibindo a lista local.'
                        : 'Fonte: Banco Mundial',
                  ),
                ),
                if (_usingLocal)
                  Align(
                    alignment: Alignment.centerLeft,
                    child: TextButton(
                      onPressed: () {
                        setState(() => _loading = true);
                        _load();
                      },
                      child: const Text('Tentar novamente'),
                    ),
                  ),
                Expanded(
                  child: matches.isEmpty
                      ? const Center(child: Text('Nenhum país encontrado.'))
                      : ListView.builder(
                          itemCount: matches.length,
                          itemBuilder: (context, index) {
                            final country = matches[index];
                            return ListTile(
                              title: Text(country.name),
                              subtitle: Text(
                                country.capital.isEmpty
                                    ? country.code
                                    : '${country.code} · ${country.capital}',
                              ),
                              onTap: () =>
                                  Navigator.of(context).pop(country.name),
                            );
                          },
                        ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
