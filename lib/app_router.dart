import 'package:flutter/material.dart';
import 'package:flutter_application_1/form_screen.dart';
import 'package:flutter_application_1/home_screen.dart';
import 'package:flutter_application_1/login.dart';
import 'package:flutter_application_1/membership_screen.dart';
import 'package:flutter_application_1/register_screen.dart';

class AppRouter {
  static const Set<String> _rutasSoloUsuario = {
    '/registro',
    '/membresias',
    '/formulario',
  };

  static Map<String, WidgetBuilder> get routes => {
        '/inicio': (context) => const HomeScreen(),
        '/login': (context) => const LoginScreen(),
        '/registro': (context) => const RegisterScreen(),
        '/membresias': (context) => const MembershipScreen(),
        '/formulario': (context) => const FormScreen(),
        '/admin': (context) => const AdminHomeScreen(),
        '/admin/mensajes': (context) => const AdminMessagesScreen(),
      };

  static void irA(BuildContext context, String rutaName, {Object? arguments}) {
    if (AdminSession.esAdmin && _rutasSoloUsuario.contains(rutaName)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Acceso restringido para ADMIN: solo puedes usar vistas administrativas.'),
        ),
      );
      Navigator.pushNamedAndRemoveUntil(context, '/admin', (route) => false);
      return;
    }

    Navigator.pushNamed(context, rutaName, arguments: arguments);
  }
}