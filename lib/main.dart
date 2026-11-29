import 'dart:async';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'app_router.dart';
import 'home_screen.dart';
import 'login.dart';

const String _supabaseUrl = 'https://lvrdunrfzfumpmnwdany.supabase.co';
const String _supabaseKey =
    'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6Imx2cmR1bnJmemZ1bXBtbndkYW55Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3OTI2Mzg1NTksImV4cCI6MjEwODIxNDU1OX0.28mO506dA2_I0vg5JHZo8FfUb-90TwkYTPTOR_-xPHY';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'POLI GYM',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.orange),
        scaffoldBackgroundColor: const Color(0xFF707070),
      ),
      home: const Arranque(),
      routes: AppRouter.routes,
    );
  }
}

class Arranque extends StatefulWidget {
  const Arranque({super.key});

  @override
  State<Arranque> createState() => _ArranqueState();
}

class _ArranqueState extends State<Arranque> {
  Future<Supabase>? _initFuture;
  bool _listo = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _iniciar();
  }

  Future<void> _iniciar() async {
    try {
      _initFuture ??= Supabase.initialize(
        url: _supabaseUrl,
        publishableKey: _supabaseKey,
      );
      await _initFuture!.timeout(const Duration(seconds: 20));
      if (!mounted) return;
      setState(() => _listo = true);
    } on TimeoutException {
      if (!mounted) return;
      setState(() {
        _error = 'La app tardó demasiado en iniciar.\n'
            'Revisa tu conexión a internet e intenta de nuevo.';
      });
    } catch (e) {
      _initFuture = null;
      debugPrint('Error al iniciar Supabase: $e');
      if (!mounted) return;
      setState(() => _error = 'No se pudo iniciar la app.\n\nDetalle: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_listo) return const AuthGate();

    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: _error == null
              ? const CircularProgressIndicator(color: Color(0xFFFF6600))
              : Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.error_outline,
                        color: Colors.white, size: 48),
                    const SizedBox(height: 16),
                    Text(
                      _error!,
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: Colors.white, fontSize: 14),
                    ),
                    const SizedBox(height: 20),
                    ElevatedButton(
                      onPressed: () {
                        setState(() => _error = null);
                        _iniciar();
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFFFCC00),
                        foregroundColor: Colors.black,
                      ),
                      child: const Text('Reintentar'),
                    ),
                  ],
                ),
        ),
      ),
    );
  }
}

class AuthGate extends StatefulWidget {
  const AuthGate({super.key});

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  @override
  void initState() {
    super.initState();
    // Se espera al primer dibujo para poder navegar sin errores
    WidgetsBinding.instance.addPostFrameCallback((_) => _decidirDestino());
  }

  Future<void> _decidirDestino() async {
    final supabase = Supabase.instance.client;
    final session = supabase.auth.currentSession;

    
    if (session == null) {
      AdminSession.cerrarSesion();
      _ir(const HomeScreen());
      return;
    }

    try {
      final perfil = await supabase
          .from('usuario')
          .select('rol')
          .eq('auth_id', session.user.id)
          .maybeSingle();

      if (perfil != null && perfil['rol'] == 'admin') {
        AdminSession.iniciarAdmin(session.user.email ?? '');
        _ir(const AdminHomeScreen());
      } else {
        AdminSession.cerrarSesion();
        _irRuta('/membresias');
      }
    } catch (e) {
      debugPrint('Error al leer el perfil: $e');
      _irRuta('/membresias');
    }
  }

  void _ir(Widget pantalla) {
    if (!mounted) return;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => pantalla),
    );
  }

  void _irRuta(String ruta) {
    if (!mounted) return;
    Navigator.pushReplacementNamed(context, ruta);
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(
        child: CircularProgressIndicator(color: Color(0xFFFF6600)),
      ),
    );
  }
}
