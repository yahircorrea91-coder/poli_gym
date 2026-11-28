import 'package:flutter/material.dart';
import 'package:flutter_application_1/form_screen.dart';
import 'package:flutter_application_1/home_screen.dart';
import 'package:flutter_application_1/login.dart';
import 'package:flutter_application_1/user_messages_screen.dart';
import 'package:flutter_application_1/widgets/footer_contacto.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Guardar en: lib/membership_screen.dart
class _Plan {
  final String nombre;
  final int precio;
  final String beneficios;

  const _Plan({
    required this.nombre,
    required this.precio,
    required this.beneficios,
  });
}

const List<_Plan> _planes = [
  _Plan(
    nombre: 'Plan Básico',
    precio: 120,
    beneficios:
        'Acceso limitado a equipo\n\n¡Primera Quincena, totalmente gratis!',
  ),
  _Plan(
    nombre: 'Plan Premium',
    precio: 250,
    beneficios:
        'Acceso total al Gimnasio, y al equipo\n\n¡Primera Quincena, totalmente gratis!',
  ),
  _Plan(
    nombre: 'Plan V.I.P.',
    precio: 380,
    beneficios:
        'Acceso total a todos los servicios del Gimnasio\ny un boleto para participar en rifas quincenales\n\n¡Primera Quincena, a solo \$120!',
  ),
];

class MembershipScreen extends StatelessWidget {
  const MembershipScreen({super.key});

  void _irAFormulario(BuildContext context, String planSeleccionado) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => FormScreen(planSeleccionado: planSeleccionado),
      ),
    );
  }

  // Antes hacía Navigator.pop, y como esta pantalla es la única de la pila
  // (se llega con pushReplacementNamed) la app quedaba en negro.
  void _irAInicio(BuildContext context) {
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (context) => const HomeScreen()),
      (route) => false,
    );
  }

  Future<void> _cerrarSesion(BuildContext context) async {
    await Supabase.instance.client.auth.signOut();
    AdminSession.cerrarSesion();
    if (!context.mounted) return;
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (context) => const HomeScreen()),
      (route) => false,
    );
  }

  void _redirigir(BuildContext context, Widget pantalla) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (context.mounted) {
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (context) => pantalla),
          (route) => false,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    // Admin: va a su panel
    if (AdminSession.esAdmin) {
      _redirigir(context, const AdminHomeScreen());
      return const Scaffold(body: SizedBox.shrink());
    }

    // Sin sesión: va al login
    if (Supabase.instance.client.auth.currentSession == null) {
      _redirigir(context, const LoginScreen());
      return const Scaffold(body: SizedBox.shrink());
    }

    return Scaffold(
      backgroundColor: const Color(0xFF707070),
      body: SafeArea(
        child: Column(
          children: [
            Container(
              color: Colors.black,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Tooltip(
                        message: 'Mensajes',
                        child: InkWell(
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) =>
                                    const UserMessagesScreen(),
                              ),
                            );
                          },
                          borderRadius: BorderRadius.circular(4),
                          child: Container(
                            padding: const EdgeInsets.all(4),
                            decoration: BoxDecoration(
                              color: Colors.purple,
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: const Icon(
                              Icons.mark_email_unread_outlined,
                              color: Colors.white,
                              size: 20,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      const Text(
                        'POLI GYM',
                        style: TextStyle(
                          color: Color(0xFFFF6600),
                          fontWeight: FontWeight.bold,
                          fontSize: 18,
                        ),
                      ),
                    ],
                  ),
                  Row(
                    children: [
                      ElevatedButton.icon(
                        onPressed: () => _irAInicio(context),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.white,
                          foregroundColor: Colors.black,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(20),
                          ),
                        ),
                        icon: const Icon(Icons.home,
                            size: 16, color: Colors.black),
                        label: const Text(
                          'INICIO',
                          style: TextStyle(
                              fontWeight: FontWeight.bold, fontSize: 12),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Tooltip(
                        message: 'Cerrar sesión',
                        child: IconButton(
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(),
                          onPressed: () => _cerrarSesion(context),
                          icon: const Icon(Icons.logout,
                              color: Colors.white, size: 22),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  children: [
                    const SizedBox(height: 10),
                    const Text(
                      'Membresías',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 20),
                    for (final plan in _planes) ...[
                      _buildMembershipCard(context, plan),
                      const SizedBox(height: 20),
                    ],
                  ],
                ),
              ),
            ),
            const FooterContacto(),
          ],
        ),
      ),
    );
  }

  Widget _buildMembershipCard(BuildContext context, _Plan plan) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: const Color(0xFFB5B5B5),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: Colors.black45, width: 1),
      ),
      child: Stack(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 40, 16, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Text(
                  'A Solo \$${plan.precio}, A La Quincena',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.black,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 10),
                Text(
                  plan.beneficios,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: Colors.black87,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 20),
                Row(
                  children: [
                    const Expanded(
                      child: Text(
                        '*Los pagos se realizan en la sucursal*',
                        style: TextStyle(
                          fontSize: 10,
                          fontStyle: FontStyle.italic,
                          color: Colors.black54,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    ElevatedButton(
                      onPressed: () => _irAFormulario(context, plan.nombre),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFFFCC00),
                        foregroundColor: Colors.black,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 8,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(4),
                        ),
                        elevation: 2,
                      ),
                      child: const Text(
                        '¡Únete Ya!',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Positioned(
            top: 0,
            left: 0,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: const Color(0xFFD9D9D9),
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(6),
                  bottomRight: Radius.circular(8),
                ),
                border: Border.all(color: Colors.black45, width: 0.5),
              ),
              child: Text(
                plan.nombre,
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  color: Colors.black,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
