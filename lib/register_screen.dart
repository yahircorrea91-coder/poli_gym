import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_application_1/login.dart';
import 'package:flutter_application_1/mensajes_service.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Guardar en: lib/register_screen.dart
String generarIdOchoDigitos() {
  final random = Random.secure();
  final numero = 10000000 + random.nextInt(90000000);
  return numero.toString(); // Siempre 8 dígitos, ej: "48291037"
}

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _nombreController = TextEditingController();
  final _correoController = TextEditingController();
  final _contrasenaController = TextEditingController();
  bool _cargando = false;
  bool _verContra = false;

  @override
  void dispose() {
    _nombreController.dispose();
    _correoController.dispose();
    _contrasenaController.dispose();
    super.dispose();
  }

  void _mostrarMensaje(String texto) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(texto)));
  }

  Future<void> _registrarUsuario() async {
    if (_cargando) return;

    final nombre = _nombreController.text.trim();
    final correo = _correoController.text.trim().toLowerCase();
    final contrasena = _contrasenaController.text; // sin trim

    if (nombre.isEmpty || correo.isEmpty || contrasena.isEmpty) {
      _mostrarMensaje('Por favor completa todos los campos');
      return;
    }

    final correoValido = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(correo);
    if (!correoValido) {
      _mostrarMensaje('Ese correo no se ve bien');
      return;
    }

    if (contrasena.length < 6) {
      _mostrarMensaje('La contraseña debe tener mínimo 6 caracteres');
      return;
    }

    setState(() => _cargando = true);
    final supabase = Supabase.instance.client;

    try {
      // 1. Crear el usuario en Supabase Auth (contraseña cifrada)
      final res = await supabase.auth.signUp(
        email: correo,
        password: contrasena,
        data: {'nombre': nombre},
      );

      final user = res.user;
      if (user == null || res.session == null) {
        throw Exception(
          'Sin sesión tras signUp. ¿Está activada la confirmación de correo?',
        );
      }

      // 2. Crear el perfil con ID de socio único de 8 dígitos
      String idGenerado = '';
      bool insertado = false;

      for (int intento = 0; intento < 5; intento++) {
        idGenerado = generarIdOchoDigitos();
        try {
          await supabase.from('usuario').insert({
            'id': int.parse(idGenerado),
            'auth_id': user.id,
            'nombre': nombre,
            'correo': correo,
            // ya no se guarda la contraseña aquí
          });
          insertado = true;
          break;
        } on PostgrestException catch (e) {
          // 23505 = valor repetido. Solo reintentamos si fue el ID (pkey);
          // si fue el correo, el error se muestra y no se reintenta.
          if (e.code == '23505' && e.message.contains('pkey')) {
            continue; // ID repetido, reintenta
          }
          rethrow;
        }
      }

      if (!insertado) {
        throw Exception('No se pudo asignar un ID único de 8 dígitos.');
      }

      // 3. Mensaje de bienvenida: no debe romper el registro si falla
      try {
        await MensajesService.enviarBienvenidaPrimeraVez(
          nombre: nombre,
          idUsuario: idGenerado,
        );
      } catch (e) {
        debugPrint('Error al enviar bienvenida: $e');
      }

      if (!mounted) return;
      _mostrarMensaje('¡Socio registrado! Tu ID es $idGenerado');

      // signUp ya dejó la sesión abierta, así que vamos directo a membresías
      Navigator.pushReplacementNamed(context, '/membresias');
    } on AuthException catch (e) {
      if (!mounted) return;
      final msg = e.message.toLowerCase();
      if (msg.contains('already registered')) {
        _mostrarMensaje('Ese correo ya está registrado');
      } else if (msg.contains('password')) {
        _mostrarMensaje('La contraseña no cumple los requisitos');
      } else {
        _mostrarMensaje('No se pudo crear la cuenta. Intenta de nuevo');
      }
      debugPrint('AuthException registro: ${e.message}');
    } catch (e) {
      if (!mounted) return;
      _mostrarMensaje(
          'Error al registrar. Revisa tu conexión e intenta de nuevo');
      debugPrint('Error registro: $e');
    } finally {
      if (mounted) setState(() => _cargando = false);
    }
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
      backgroundColor: const Color(0xFF212121),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text(
          "POLI GYM",
          style: TextStyle(
            color: Color.fromARGB(255, 255, 160, 2),
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                "TRANSFORMA TU CUERPO HOY",
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 30),
              TextField(
                controller: _nombreController,
                style: const TextStyle(color: Colors.white),
                decoration: InputDecoration(
                  labelText: 'NOMBRE DE USUARIO',
                  labelStyle: const TextStyle(color: Colors.grey),
                  filled: true,
                  fillColor: Colors.black26,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              TextField(
                controller: _correoController,
                keyboardType: TextInputType.emailAddress,
                style: const TextStyle(color: Colors.white),
                decoration: InputDecoration(
                  labelText: 'CORREO ELECTRÓNICO',
                  labelStyle: const TextStyle(color: Colors.grey),
                  filled: true,
                  fillColor: Colors.black26,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              TextField(
                controller: _contrasenaController,
                obscureText: !_verContra,
                style: const TextStyle(color: Colors.white),
                decoration: InputDecoration(
                  labelText: 'CONTRASEÑA',
                  labelStyle: const TextStyle(color: Colors.grey),
                  filled: true,
                  fillColor: Colors.black26,
                  suffixIcon: IconButton(
                    icon: Icon(
                      _verContra
                          ? Icons.visibility_outlined
                          : Icons.visibility_off_outlined,
                      color: Colors.grey,
                    ),
                    onPressed: () => setState(() => _verContra = !_verContra),
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
              const SizedBox(height: 30),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _cargando ? null : _registrarUsuario,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFFFC107),
                    foregroundColor: Colors.black,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                  child: _cargando
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.black,
                          ),
                        )
                      : const Text(
                          "Registrarme",
                          style: TextStyle(
                              fontWeight: FontWeight.bold, fontSize: 16),
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
