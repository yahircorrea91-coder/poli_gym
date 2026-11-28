import 'package:flutter/material.dart';
import 'package:flutter_application_1/form_screen.dart';
import 'package:flutter_application_1/home_screen.dart';
import 'package:flutter_application_1/login.dart';
import 'package:flutter_application_1/membership_screen.dart';
import 'package:flutter_application_1/register_screen.dart';
import 'package:flutter_application_1/user_messages_screen.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Guardar en: lib/app_router.dart
class AppRouter {
  // Rutas que el admin no debe usar
  static const Set<String> _rutasSoloUsuario = {
    '/registro',
    '/membresias',
    '/formulario',
    '/mensajes',
  };

  // Rutas que exigen sesión iniciada
  static const Set<String> _rutasConSesion = {
    '/membresias',
    '/formulario',
    '/mensajes',
  };

  static final Map<String, WidgetBuilder> routes = {
    '/inicio': (context) => const HomeScreen(),
    '/login': (context) => const LoginScreen(),
    '/registro': (context) => const RegisterScreen(),
    '/membresias': (context) => const MembershipScreen(),
    // El plan se manda como argumento:
    // AppRouter.irA(context, '/formulario', arguments: 'Plan Premium')
    '/formulario': (context) => FormScreen(
          planSeleccionado:
              ModalRoute.of(context)?.settings.arguments as String?,
        ),
    '/mensajes': (context) => const UserMessagesScreen(),
    '/admin': (context) => const AdminHomeScreen(),
    '/admin/mensajes': (context) => const AdminMessagesScreen(),
  };

  static void irA(BuildContext context, String rutaName, {Object? arguments}) {
    if (AdminSession.esAdmin && _rutasSoloUsuario.contains(rutaName)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Acceso restringido para ADMIN: solo puedes usar vistas administrativas.',
          ),
        ),
      );
      Navigator.pushNamedAndRemoveUntil(context, '/admin', (route) => false);
      return;
    }

    final haySesion = Supabase.instance.client.auth.currentSession != null;
    if (!haySesion && _rutasConSesion.contains(rutaName)) {
      Navigator.pushNamedAndRemoveUntil(context, '/login', (route) => false);
      return;
    }

    Navigator.pushNamed(context, rutaName, arguments: arguments);
  }
}
