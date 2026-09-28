part of '../pages.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key, required this.planner});
  final Planner planner;
  @override
  Widget build(BuildContext context) => AnimatedBuilder(
      animation: planner,
      builder: (context, _) => ListView(children: [
            const PageHeading('Profil & réglages',
                caption: 'Personnalisez votre expérience'),
            SwitchListTile(
                title: const Text('Mode sombre'),
                secondary: const Icon(Icons.dark_mode_outlined),
                value: planner.dark,
                onChanged: planner.setDark),
            SwitchListTile(
                title: const Text('Préférence de rappel'),
                subtitle: const Text('Aucune notification système envoyée'),
                secondary: const Icon(Icons.notifications_none),
                value: planner.reminders,
                onChanged: planner.setReminders),
            ListTile(
                title: const Text('Heure souhaitée'),
                leading: const Icon(Icons.schedule),
                trailing: Text(
                    '${planner.hour.toString().padLeft(2, '0')}:${planner.minute.toString().padLeft(2, '0')}'),
                onTap: () async {
                  final time = await showTimePicker(
                      context: context,
                      initialTime: TimeOfDay(
                          hour: planner.hour, minute: planner.minute));
                  if (time != null) planner.setTime(time.hour, time.minute);
                }),
            ListTile(
                title: const Text('Hygiène alimentaire'),
                leading: const Icon(Icons.health_and_safety_outlined),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute<void>(
                        builder: (_) => const HygienePage()))),
            const Padding(
                padding: EdgeInsets.all(20),
                child: Text(
                    'Application de planification hors ligne. Pas de vente, paiement, livraison ou commandes réelles.'))
          ]));
}

class HygienePage extends StatelessWidget {
  const HygienePage({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
      appBar: AppBar(title: const Text('Hygiène alimentaire')),
      body: ListView(children: [
        const PageHeading('Bien préparer, bien manger',
            caption: 'Cinq clés de l’OMS pour des aliments plus sûrs.'),
        for (var i = 0; i < hygieneKeys.length; i++)
          Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Card(
                  child: ListTile(
                      leading: CircleAvatar(child: Text('${i + 1}')),
                      title: Text(hygieneKeys[i].title),
                      subtitle: Text(hygieneKeys[i].advice)))),
        const Padding(
            padding: EdgeInsets.all(20),
            child: SelectableText(
                'Source : Organisation mondiale de la Santé, Cinq clés pour des aliments plus sûrs.\n$whoReference\nConseils généraux : ils ne garantissent pas à eux seuls la sécurité d’un plat.'))
      ]));
}
