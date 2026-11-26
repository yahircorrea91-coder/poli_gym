import 'package:flutter/material.dart';

class FormScreen extends StatelessWidget {
  final String? planSeleccionado;

  const FormScreen({super.key, this.planSeleccionado});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF707070), // Fondo gris oscuro característico
      body: SafeArea(
        child: Column(
          children: [
            // Barra superior (Header)
            Container(
              color: Colors.black,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          color: Colors.purple,
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: const Icon(Icons.fitness_center, color: Colors.white, size: 20),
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
                    label: const Text('INICIO', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                  ),
                ],
              ),
            ),

            // Contenido principal (Formulario)
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24.0),
                child: Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: const Color(0xFFB5B5B5), // Tarjeta gris clara central
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.black45, width: 1),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Campo 1: Nombre de Usuario
                      const Text(
                        'NOMBRE DE USUARIO',
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                          color: Colors.black87,
                        ),
                      ),
                      const SizedBox(height: 4),
                      TextField(
                        decoration: InputDecoration(
                          hintText: 'FULANITO',
                          hintStyle: const TextStyle(fontSize: 12, color: Colors.black54),
                          prefixIcon: const Icon(Icons.person_outline, size: 16, color: Colors.black54),
                          filled: true,
                          fillColor: const Color(0xFFD9D9D9),
                          contentPadding: const EdgeInsets.symmetric(vertical: 0),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(4),
                            borderSide: const BorderSide(color: Colors.black45),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Campo 2: Peso (kg)
                      const Text(
                        'PESO (KG)',
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                          color: Colors.black87,
                        ),
                      ),
                      const SizedBox(height: 4),
                      TextField(
                        keyboardType: TextInputType.number,
                        decoration: InputDecoration(
                          hintText: 'FULANITO', 
                          hintStyle: const TextStyle(fontSize: 12, color: Colors.black54),
                          prefixIcon: const Icon(Icons.fitness_center_outlined, size: 16, color: Colors.black54),
                          filled: true,
                          fillColor: const Color(0xFFD9D9D9),
                          contentPadding: const EdgeInsets.symmetric(vertical: 0),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(4),
                            borderSide: const BorderSide(color: Colors.black45),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),

                      const Text(
                        'CORREO ELECTRONICO',
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                          color: Colors.black87,
                        ),
                      ),
                      const SizedBox(height: 4),
                      TextField(
                        keyboardType: TextInputType.emailAddress,
                        decoration: InputDecoration(
                          hintText: 'Ejemplo@gmail.com',
                          hintStyle: const TextStyle(fontSize: 12, color: Colors.black54),
                          prefixIcon: const Icon(Icons.email_outlined, size: 16, color: Colors.black54),
                          filled: true,
                          fillColor: const Color(0xFFD9D9D9),
                          contentPadding: const EdgeInsets.symmetric(vertical: 0),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(4),
                            borderSide: const BorderSide(color: Colors.black45),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),

                      const Text(
                        'ESTATURA',
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                          color: Colors.black87,
                        ),
                      ),
                      const SizedBox(height: 4),
                      TextField(
                        keyboardType: TextInputType.number,
                        decoration: InputDecoration(
                          hintText: '(cm)',
                          hintStyle: const TextStyle(fontSize: 12, color: Colors.black54),
                          prefixIcon: const Icon(Icons.height, size: 16, color: Colors.black54),
                          filled: true,
                          fillColor: const Color(0xFFD9D9D9),
                          contentPadding: const EdgeInsets.symmetric(vertical: 0),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(4),
                            borderSide: const BorderSide(color: Colors.black45),
                          ),
                        ),
                      ),
                      const SizedBox(height: 30),

                      Center(
                        child: SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            onPressed: () {
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFFFFCC00), 
                              foregroundColor: Colors.black,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(4),
                              ),
                              padding: const EdgeInsets.symmetric(vertical: 12),
                            ),
                            child: const Text(
                              'Ver Planes',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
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
                      Text('Email: ', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 11)),
                      Text('poligym@gmail.com', style: TextStyle(color: Colors.white, fontSize: 11)),
                      SizedBox(width: 15),
                      Icon(Icons.phone, color: Colors.white, size: 14),
                      SizedBox(width: 4),
                      Text('Telefono: ', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 11)),
                      Text('(123) 456-7890', style: TextStyle(color: Colors.white, fontSize: 11)),
                    ],
                  ),
                  SizedBox(height: 6),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.location_on, color: Colors.white, size: 14),
                      SizedBox(width: 4),
                      Text('Ubicación: ', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 11)),
                      Text('Carretera Vergel #001, 35030, Gómez Palacio, Dgo.', style: TextStyle(color: Colors.white, fontSize: 10)),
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
}