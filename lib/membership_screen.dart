import 'package:flutter/material.dart';
import 'package:flutter_application_1/form_screen.dart';
import 'package:flutter_application_1/login.dart';
import 'package:flutter_application_1/user_messages_screen.dart';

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

  @override
  Widget build(BuildContext context) {
    if (AdminSession.esAdmin) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (context.mounted) {
          Navigator.pushAndRemoveUntil(
            context,
            MaterialPageRoute(builder: (context) => const AdminHomeScreen()),
            (route) => false,
          );
        }
      });
      return const SizedBox.shrink();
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
                      InkWell(
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const UserMessagesScreen(),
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
                      const SizedBox(width: 8),
                      const Text(
                        'POLI GYM',
                        style: TextStyle(
                          color: Color(0xFFFF6600), // Naranja brillante
                          fontWeight: FontWeight.bold,
                          fontSize: 18,
                        ),
                      ),
                    ],
                  ),
                  ElevatedButton.icon(
                    onPressed: () {
                      Navigator.pop(context);
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: Colors.black,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                      ),
                    ),
                    icon: const Icon(Icons.home, size: 16, color: Colors.black),
                    label: const Text(
                      'INICIO',
                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
                    ),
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
                      'Membresias',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 20),

                    // Tarjeta 1: Plan Básico
                    _buildMembershipCard(
                      context: context,
                      badgeTitle: 'Plan Básico',
                      priceText: 'A Solo \$120, A La Quincena',
                      featuresText:
                          'Acceso limitado a equipo\n\n¡Primera Quincena, totalmente gratis!',
                      footerNote: '*Los pagos se realizan en la sucursal*',
                    ),
                    const SizedBox(height: 20),
                    _buildMembershipCard(
                      context: context,
                      badgeTitle: 'Plan Premium',
                      priceText: 'A Solo \$250, A La Quincena',
                      featuresText:
                          'Acceso total al Gimnasio, y al equipo\n\n¡Primera Quincena, totalmente gratis!',
                      footerNote: '*Los pagos se realizan en la sucursal*',
                    ),
                    const SizedBox(height: 20),
                    _buildMembershipCard(
                      context: context,
                      badgeTitle: 'Plan V.I.P.',
                      priceText: 'A Solo \$380, A La Quincena',
                      featuresText:
                          'Acceso Total a todos los servicios del Gimnasio\ny un boleto a participar a rifas a Quincenales\n¡Primera Quincena, A Solo \$120;',
                      footerNote: '*Los pagos se realizan en la sucursal*',
                    ),
                  ],
                ),
              ),
            ),
            Container(
              padding: const EdgeInsets.all(12.0),
              color: Colors.black.withOpacity(0.8),
              child: const Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.email, color: Colors.white, size: 14),
                      SizedBox(width: 4),
                      Text(
                        'Email: ',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 11,
                        ),
                      ),
                      Text(
                        'poligym@gmail.com',
                        style: TextStyle(color: Colors.white, fontSize: 11),
                      ),
                      SizedBox(width: 15),
                      Icon(Icons.phone, color: Colors.white, size: 14),
                      SizedBox(width: 4),
                      Text(
                        'Telefono: ',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 11,
                        ),
                      ),
                      Text(
                        '(123) 456-7890',
                        style: TextStyle(color: Colors.white, fontSize: 11),
                      ),
                    ],
                  ),
                  SizedBox(height: 6),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.location_on, color: Colors.white, size: 14),
                      SizedBox(width: 4),
                      Text(
                        'Ubicación: ',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 11,
                        ),
                      ),
                      Text(
                        'Carretera Vergel #001, 35030, Gómez Palacio, Dgo.',
                        style: TextStyle(color: Colors.white, fontSize: 10),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMembershipCard({
    required BuildContext context,
    required String badgeTitle,
    required String priceText,
    required String featuresText,
    required String footerNote,
  }) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: const Color(0xFFB5B5B5), // Fondo gris claro de la tarjeta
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
                  priceText,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.black,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 10),
                Text(
                  featuresText,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: Colors.black87,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      footerNote,
                      style: const TextStyle(
                        fontSize: 10,
                        fontStyle: FontStyle.italic,
                        color: Colors.black54,
                      ),
                    ),
                    ElevatedButton(
                      onPressed: () => _irAFormulario(context, badgeTitle),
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
                badgeTitle,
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