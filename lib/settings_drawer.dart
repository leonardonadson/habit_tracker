import 'package:material_ui/material_ui.dart';

import 'profile.dart';

class SettingsDrawer extends StatelessWidget {
  const SettingsDrawer({
    super.key,
    required this.profile,
    required this.openHabits,
    required this.openProfile,
    required this.openReports,
    required this.openNotifications,
    required this.signOut,
  });

  final Profile profile;
  final VoidCallback openHabits;
  final VoidCallback openProfile;
  final VoidCallback openReports;
  final VoidCallback openNotifications;
  final VoidCallback signOut;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final entries = [
      (Icons.tune_rounded, 'Configurar hábitos', openHabits),
      (Icons.person_outline_rounded, 'Informações pessoais', openProfile),
      (Icons.bar_chart_rounded, 'Relatórios', openReports),
      (Icons.notifications_none_rounded, 'Notificações', openNotifications),
    ];

    void open(VoidCallback action) {
      Scaffold.of(context).closeDrawer();
      action();
    }

    return Drawer(
      semanticLabel: 'Menu de configurações',
      child: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Menu', style: theme.textTheme.titleLarge),
                IconButton(
                  tooltip: 'Fechar menu',
                  onPressed: () => Scaffold.of(context).closeDrawer(),
                  icon: const Icon(Icons.close_rounded),
                ),
              ],
            ),
            Container(
              margin: const EdgeInsets.only(top: 8, bottom: 18),
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: colors.primaryContainer,
                borderRadius: BorderRadius.circular(18),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    Icons.account_circle_outlined,
                    color: colors.onPrimaryContainer,
                    size: 32,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Olá, ${profile.firstName}!',
                    style: theme.textTheme.headlineSmall?.copyWith(
                      color: colors.onPrimaryContainer,
                    ),
                  ),
                  Text(
                    '@${profile.username}',
                    style: TextStyle(color: colors.onPrimaryContainer),
                  ),
                ],
              ),
            ),
            for (final (icon, title, action) in entries)
              ListTile(
                leading: Icon(icon, color: colors.primary),
                title: Text(title),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: () => open(action),
              ),
            const Divider(height: 24),
            ListTile(
              leading: Icon(Icons.logout_rounded, color: colors.error),
              title: Text(
                'Sair da conta',
                style: TextStyle(color: colors.error),
              ),
              onTap: () => open(signOut),
            ),
          ],
        ),
      ),
    );
  }
}
