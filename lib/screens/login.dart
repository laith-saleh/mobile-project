import '../data/notebook_data.dart';
import 'courses.dart';
import '../appearance.dart';
import 'package:material_ui/material_ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../widgets/notebook_widgets.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  Future<void> startGuest() async {
    final name = await showDialog<String>(
        context: context, builder: (_) => const GuestDialog());
    if (mounted && name != null) {
      final data = NotebookData.guest(name);
      Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute<void>(builder: (_) => CoursesScreen(guest: data)),
          (_) => false);
    }
  }

  final form = GlobalKey<FormState>();
  bool hidden = true;
  bool register = false;
  String email = '', password = '', name = '';
  String? notice;
  Future<void> submit() async {
    if (!form.currentState!.validate()) return;
    form.currentState!.save();
    final auth = Supabase.instance.client.auth;
    await runRequest(context, () async {
      if (register) {
        final result = await auth.signUp(
            email: email, password: password, data: {'full_name': name});
        if (mounted && result.session == null) {
          setState(() {
            register = false;
            notice = 'Check your email to confirm your account, then sign in.';
          });
        }
      } else {
        await auth.signInWithPassword(email: email, password: password);
      }
    });
  }

  @override
  Widget build(BuildContext context) => Scaffold(
      appBar: AppBar(
          actions: const [ThemeMenu()],
          title: const Text('My Courses Notebook')),
      body: Center(
          child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 420),
                  child: Form(
                      key: form,
                      child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Icon(Icons.menu_book_rounded,
                                size: 54,
                                color: Theme.of(context).colorScheme.primary),
                            const SizedBox(height: 12),
                            Text(
                                register
                                    ? 'Create your account'
                                    : 'Welcome back',
                                textAlign: TextAlign.center,
                                style: Theme.of(context)
                                    .textTheme
                                    .headlineSmall
                                    ?.copyWith(fontWeight: FontWeight.bold)),
                            const SizedBox(height: 20),
                            if (notice != null) Text(notice!),
                            if (register)
                              TextFormField(
                                  key: const ValueKey('name'),
                                  textInputAction: TextInputAction.next,
                                  decoration: const InputDecoration(
                                      labelText: 'Full name'),
                                  validator: requiredText,
                                  onSaved: (v) => name = v!.trim()),
                            const SizedBox(height: 14),
                            TextFormField(
                                key: const ValueKey('email'),
                                textInputAction: register
                                    ? TextInputAction.next
                                    : TextInputAction.done,
                                onFieldSubmitted:
                                    register ? null : (_) => submit(),
                                decoration: const InputDecoration(
                                    prefixIcon: Icon(Icons.mail_outline),
                                    labelText: 'Email'),
                                keyboardType: TextInputType.emailAddress,
                                validator: (v) =>
                                    RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$')
                                            .hasMatch(v!.trim())
                                        ? null
                                        : 'Enter a valid email',
                                onSaved: (v) => email = v!.trim()),
                            const SizedBox(height: 14),
                            TextFormField(
                                key: const ValueKey('password'),
                                textInputAction: TextInputAction.done,
                                onFieldSubmitted: (_) => submit(),
                                decoration: InputDecoration(
                                    labelText: 'Password',
                                    prefixIcon: const Icon(Icons.lock_outline),
                                    suffixIcon: IconButton(
                                        tooltip: hidden
                                            ? 'Show password'
                                            : 'Hide password',
                                        icon: Icon(hidden
                                            ? Icons.visibility_outlined
                                            : Icons.visibility_off_outlined),
                                        onPressed: () =>
                                            setState(() => hidden = !hidden))),
                                obscureText: hidden,
                                validator: (v) => v!.length < 6
                                    ? 'Use at least 6 characters'
                                    : null,
                                onSaved: (v) => password = v!),
                            const SizedBox(height: 20),
                            ElevatedButton(
                                onPressed: submit,
                                child: Text(
                                    register ? 'Create account' : 'Log in')),
                            TextButton(
                                onPressed: () => setState(() {
                                      hidden = true;
                                      register = !register;
                                      notice = null;
                                    }),
                                child: Text(register
                                    ? 'Already registered? Log in'
                                    : 'Create an account')),
                            if (!register)
                              OutlinedButton.icon(
                                  onPressed: startGuest,
                                  icon: const Icon(Icons.person_outline),
                                  label: const Text('Continue as guest'))
                          ]))))));
}

class GuestDialog extends StatefulWidget {
  const GuestDialog({super.key});
  @override
  State<GuestDialog> createState() => _GuestDialogState();
}

class _GuestDialogState extends State<GuestDialog> {
  final form = GlobalKey<FormState>();
  String name = '';
  void enter() {
    if (form.currentState!.validate()) Navigator.pop(context, name.trim());
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
          scrollable: true,
          title: const Text('Continue as guest'),
          content: Form(
              key: form,
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                const Text(
                    'Guest notebooks are temporary. Your courses, notes and images disappear when you log out or restart the app.'),
                const SizedBox(height: 16),
                TextFormField(
                    autofocus: true,
                    decoration: const InputDecoration(labelText: 'Guest name'),
                    textCapitalization: TextCapitalization.words,
                    textInputAction: TextInputAction.done,
                    onChanged: (v) => name = v,
                    validator: requiredText,
                    onFieldSubmitted: (_) => enter()),
              ])),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Cancel')),
            FilledButton(onPressed: enter, child: const Text('Start session'))
          ]);
}
