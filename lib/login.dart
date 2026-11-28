import 'package:flutter/material.dart';
import 'package:flutter_application_1/admin_screens.dart';
import 'package:flutter_application_1/home_screen.dart';
import 'package:flutter_application_1/register_screen.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
export 'package:flutter_application_1/admin_screens.dart';

class AdminSession {
  static bool esAdmin = false;
  static String? correoActual;

  static void iniciarAdmin(String correo) {
    esAdmin = true;
    correoActual = correo;
  }

  static void cerrarSesion() {
    esAdmin = false;
    correoActual = null;
  }
}

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final TextEditingController _correoController = TextEditingController();
  final TextEditingController _contraController = TextEditingController();
  bool _verContra = false;
  bool _cargando = false;

  @override
  void dispose() {
    _correoController.dispose();
    _contraController.dispose();
    super.dispose();
  }

  void _mostrarMensaje(String texto) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(texto)));
  }

  Future<void> _iniciarSesion() async {
    if (_cargando) return;

    final correo = _correoController.text.trim().toLowerCase();
    final contra = _contraController.text; // sin trim

    if (correo.isEmpty || contra.isEmpty) {
      _mostrarMensaje('Llena correo y contraseña');
      return;
    }

    final correoValido = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(correo);
    if (!correoValido) {
      _mostrarMensaje('Ese correo no se ve bien');
      return;
    }

    if (contra.length < 6) {
      _mostrarMensaje('La contraseña debe tener mínimo 6 caracteres');
      return;
    }

    setState(() => _cargando = true);

    try {
      final supabase = Supabase.instance.client;

      // Supabase valida correo y contraseña (cifrada) y crea la sesión
      final res =
          await supabase.auth.signInWithPassword(email: correo, password: contra);
      final user = res.user;
      if (user == null) {
        throw Exception('signInWithPassword no devolvió usuario');
      }

      // Leemos el perfil para conocer nombre y rol
      final usuario = await supabase
          .from('usuario')
          .select()
          .eq('auth_id', user.id)
          .maybeSingle();

      if (!mounted) return;

      if (usuario == null) {
        // La cuenta existe en Auth pero no tiene perfil en la tabla usuario
        await supabase.auth.signOut();
        AdminSession.cerrarSesion();
        if (!mounted) return;
        _mostrarMensaje(
          'Tu cuenta no tiene perfil. Contacta al gimnasio',
        );
        return;
      }

      if (usuario['rol'] == 'admin') {
        AdminSession.iniciarAdmin(correo);
        _mostrarMensaje('Bienvenido ADMIN');
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (context) => const AdminHomeScreen()),
          (route) => false,
        );
      } else {
        AdminSession.cerrarSesion();
        _mostrarMensaje('Bienvenido ${usuario['nombre'] ?? ''}');
        Navigator.pushReplacementNamed(context, '/membresias');
      }
    } on AuthException catch (e) {
      if (!mounted) return;
      final msg = e.message.toLowerCase();
      if (msg.contains('invalid login credentials')) {
        _mostrarMensaje('Correo o contraseña incorrectos');
      } else if (msg.contains('email not confirmed')) {
        _mostrarMensaje('Debes confirmar tu correo antes de entrar');
      } else {
        _mostrarMensaje('No se pudo iniciar sesión. Intenta de nuevo');
      }
      debugPrint('AuthException login: ${e.message}');
    } catch (e) {
      if (!mounted) return;
      _mostrarMensaje('Error de conexión. Revisa tu internet');
      debugPrint('Error login: $e'); // el detalle va a la consola, no al usuario
    } finally {
      if (mounted) setState(() => _cargando = false);
    }
  }

  void _irAInicio() {
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (context) => const HomeScreen()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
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
                  ElevatedButton.icon(
                    onPressed: _irAInicio,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: Colors.black,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                      ),
                    ),
                    icon: const Icon(Icons.home, size: 16, color: Colors.black),
                    label: const Text('INICIO',
                        style: TextStyle(fontWeight: FontWeight.bold)),
                  ),
                ],
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  children: [
                    const SizedBox(height: 20),
                    const Text(
                      'Inicio de sesion',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 30),
                    Container(
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        color: const Color(0xFFB5B5B5),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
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
                            controller: _correoController,
                            keyboardType: TextInputType.emailAddress,
                            decoration: InputDecoration(
                              hintText: 'Ejemplo@gmail.com',
                              hintStyle: const TextStyle(
                                  fontSize: 12, color: Colors.black54),
                              prefixIcon: const Icon(Icons.email_outlined,
                                  size: 16, color: Colors.black54),
                              filled: true,
                              fillColor: const Color(0xFFD9D9D9),
                              contentPadding:
                                  const EdgeInsets.symmetric(vertical: 0),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(4),
                                borderSide:
                                    const BorderSide(color: Colors.black45),
                              ),
                            ),
                          ),
                          const SizedBox(height: 20),
                          const Text(
                            'CONTRASEÑA',
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                              color: Colors.black87,
                            ),
                          ),
                          const SizedBox(height: 4),
                          TextField(
                            controller: _contraController,
                            obscureText: !_verContra,
                            decoration: InputDecoration(
                              hintText: '••••••••',
                              hintStyle: const TextStyle(
                                  fontSize: 12, color: Colors.black54),
                              prefixIcon: const Icon(Icons.lock_outline,
                                  size: 16, color: Colors.black54),
                              suffixIcon: IconButton(
                                icon: Icon(
                                  _verContra
                                      ? Icons.visibility_outlined
                                      : Icons.visibility_off_outlined,
                                  size: 16,
                                  color: Colors.black54,
                                ),
                                onPressed: () {
                                  setState(() {
                                    _verContra = !_verContra;
                                  });
                                },
                              ),
                              filled: true,
                              fillColor: const Color(0xFFD9D9D9),
                              contentPadding:
                                  const EdgeInsets.symmetric(vertical: 0),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(4),
                                borderSide:
                                    const BorderSide(color: Colors.black45),
                              ),
                            ),
                          ),
                          const SizedBox(height: 30),
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton(
                              onPressed: _cargando ? null : _iniciarSesion,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFFFFCC00),
                                foregroundColor: Colors.black,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                padding:
                                    const EdgeInsets.symmetric(vertical: 12),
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
                                      'Entrar',
                                      style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 16,
                                      ),
                                    ),
                            ),
                          ),
                          const SizedBox(height: 12),
                          Center(
                            child: TextButton(
                              onPressed: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) =>
                                        const RegisterScreen(),
                                  ),
                                );
                              },
                              child: const Text(
                                '¿No tienes cuenta? Regístrate aquí',
                                style: TextStyle(
                                  color: Colors.black87,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 12,
                                  decoration: TextDecoration.underline,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}