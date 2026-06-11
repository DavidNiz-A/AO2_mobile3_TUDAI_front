import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'app_theme.dart';
import 'providers/auth_provider.dart';
import 'providers/contacts_provider.dart';
import 'services/api_client.dart';
import 'services/auth_service.dart';
import 'services/contacts_service.dart';
import 'services/token_storage.dart';
import 'screens/login_screen.dart';
import 'screens/contacts_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final tokenStorage = TokenStorage();
  final apiClient = ApiClient(tokenStorage: tokenStorage);
  final authService = AuthService(apiClient: apiClient);
  final contactsService = ContactsService(apiClient: apiClient);
  final authProvider = AuthProvider(
    authService: authService,
    tokenStorage: tokenStorage,
  );

  await authProvider.restoreSession();

  runApp(
    MyApp(
      authProvider: authProvider,
      contactsService: contactsService,
    ),
  );
}

class MyApp extends StatelessWidget {
  final AuthProvider authProvider;
  final ContactsService contactsService;

  const MyApp({
    super.key,
    required this.authProvider,
    required this.contactsService,
  });

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: authProvider),
        ChangeNotifierProvider(
          create: (_) => ContactsProvider(contactsService: contactsService),
        ),
      ],
      child: MaterialApp(
        title: 'Mi Agenda',
        theme: AppTheme.theme,
        debugShowCheckedModeBanner: false,
        home: Builder(
          builder: (context) {
            final auth = context.watch<AuthProvider>();
            return auth.isAuth ? const ContactsScreen() : const LoginScreen();
          },
        ),
      ),
    );
  }
}
