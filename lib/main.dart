import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'app_router.dart';
import 'home_screen.dart';
import 'login.dart';


Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Supabase.initialize(
    url: 'https://lvrdunrfzfumpmnwdany.supabase.co',
    publishableKey:
        'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6Imx2cmR1bnJmemZ1bXBtbndkYW55Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3OTI2Mzg1NTksImV4cCI6MjEwODIxNDU1OX0.28mO506dA2_I0vg5JHZo8FfUb-90TwkYTPTOR_-xPHY',
  );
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
      home: const AuthGate(),
      routes: AppRouter.routes,
    );
  }
}

/// Decide la pantalla inicial según la sesión guardada en el teléfono.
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

    // Sin sesión: pantalla de inicio normal
    if (session == null) {
      AdminSession.cerrarSesion();
      _ir(const HomeScreen());
      return;
    }

    // Con sesión: consultamos el rol en la base de datos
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
      _irRuta('/membresias'); // sin internet, entra como usuario normal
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
    // Pantalla de carga mientras se decide el destino
    return const Scaffold(
      body: Center(
        child: CircularProgressIndicator(color: Color(0xFFFF6600)),
      ),
    );
  }
}
