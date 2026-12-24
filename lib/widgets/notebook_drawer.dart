import '../screens/login.dart';
import 'package:material_ui/material_ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../data/notebook_data.dart';
import '../screens/entries.dart';
import 'notebook_widgets.dart';

Future<void> showProfile(BuildContext context, NotebookData data) async {
  final user = data.isGuest ? null : data.db.auth.currentUser!;
  final logout = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
              title: const Text('Profile'),
              content: Text(user == null
                  ? '${data.guestName} (Guest)\nLogging out will permanently clear this guest notebook.'
                  : '${user.userMetadata?['full_name'] ?? ''}\n${user.email ?? ''}'),
              actions: [
                TextButton(
                    onPressed: () => Navigator.pop(ctx),
                    child: const Text('Close')),
                TextButton(
                    onPressed: () => Navigator.pop(ctx, true),
                    child: const Text('Log out'))
              ]));
  if (!context.mounted || logout != true) return;
  if (data.isGuest) {
    Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute<void>(builder: (_) => const LoginScreen()),
        (_) => false);
  } else {
    await runRequest(
        context, () => data.db.auth.signOut(scope: SignOutScope.local));
  }
}

class NotebookDrawer extends StatelessWidget {
  final NotebookData data;
  final bool? datesOnly;
  const NotebookDrawer(this.data, {super.key, this.datesOnly});
  @override
  Widget build(BuildContext context) {
    final page = Scaffold.of(context);
    void openCollection(bool dates) {
      page.closeDrawer();
      if (datesOnly == dates) return;
      final nav = Navigator.of(page.context);
      final route = MaterialPageRoute<void>(
          builder: (_) => EntriesScreen(
              data: data, datesOnly: dates, bookmarksOnly: !dates));
      if (datesOnly == null) {
        nav.push(route);
      } else {
        nav.pushReplacement(route);
      }
    }

    return Drawer(
      child: ListView(
        children: [
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.menu_book,
                    size: 48, color: Theme.of(context).colorScheme.primary),
                Text(
                  'My Courses Notebook',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                Text('Your personal course notes'),
              ],
            ),
          ),
          ListTile(
            leading: const Icon(Icons.home),
            title: const Text('My Courses'),
            onTap: () {
              page.closeDrawer();
              Navigator.of(page.context).popUntil((r) => r.isFirst);
            },
          ),
          ListTile(
            leading: const Icon(Icons.bookmark),
            title: const Text('Bookmarks'),
            onTap: () {
              openCollection(false);
            },
          ),
          ListTile(
            leading: const Icon(Icons.event),
            title: const Text('Important Dates'),
            onTap: () {
              openCollection(true);
            },
          ),
          ListTile(
              leading: const Icon(Icons.person),
              title: const Text('Profile and logout'),
              onTap: () {
                page.closeDrawer();
                showProfile(page.context, data);
              }),
        ],
      ),
    );
  }
}
