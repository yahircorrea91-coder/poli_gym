import 'package:flutter/material.dart';
import 'package:flutter_application_1/home_screen.dart';
import 'package:flutter_application_1/login.dart';
import 'package:flutter_application_1/usuarios_service.dart';
import 'package:flutter_application_1/widgets/footer_contacto.dart';
import 'package:supabase_flutter/supabase_flutter.dart';


String _fmtFecha(DateTime f) {
  final d = f.day.toString().padLeft(2, '0');
  final m = f.month.toString().padLeft(2, '0');
  return '$d/$m/${f.year}';
}

String _fmtFechaHora(DateTime f) {
  final h = f.hour.toString().padLeft(2, '0');
  final mi = f.minute.toString().padLeft(2, '0');
  return '${_fmtFecha(f)} $h:$mi';
}

String _fmtNum(double n) =>
    n == n.truncateToDouble() ? n.toStringAsFixed(0) : n.toStringAsFixed(1);

/// Barra superior compartida por las dos pantallas del admin.
class _AdminHeader extends StatelessWidget {
  final String textoBoton;
  final VoidCallback onBoton;

  const _AdminHeader({required this.textoBoton, required this.onBoton});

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

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.black,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const Text(
            'POLI GYM',
            style: TextStyle(
              color: Color(0xFFFF6600),
              fontWeight: FontWeight.bold,
              fontSize: 18,
            ),
          ),
          Row(
            children: [
              ElevatedButton(
                onPressed: onBoton,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFFFCC00),
                  foregroundColor: Colors.black,
                  visualDensity: VisualDensity.compact,
                ),
                child: Text(
                  textoBoton,
                  style: const TextStyle(
                      fontWeight: FontWeight.bold, fontSize: 12),
                ),
              ),
              const SizedBox(width: 6),
              ElevatedButton(
                onPressed: () {
                  Navigator.pushAndRemoveUntil(
                    context,
                    MaterialPageRoute(builder: (context) => const HomeScreen()),
                    (route) => false,
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: Colors.black,
                  visualDensity: VisualDensity.compact,
                ),
                child: const Text(
                  'INICIO',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
                ),
              ),
              const SizedBox(width: 6),
              Tooltip(
                message: 'Cerrar sesión',
                child: IconButton(
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                  onPressed: () => _cerrarSesion(context),
                  icon:
                      const Icon(Icons.logout, color: Colors.white, size: 22),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// CONTROL DE USUARIOS
// ---------------------------------------------------------------------------

class AdminHomeScreen extends StatefulWidget {
  const AdminHomeScreen({super.key});

  @override
  State<AdminHomeScreen> createState() => _AdminHomeScreenState();
}

class _AdminHomeScreenState extends State<AdminHomeScreen> {
  List<UsuarioRegistrado> _usuarios = [];
  bool _cargando = true;
  bool _error = false;
  String _filtro = '';

  @override
  void initState() {
    super.initState();
    if (AdminSession.esAdmin) _cargar();
  }

  void _mostrarMensaje(String texto) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(texto)));
  }

  Future<void> _cargar() async {
    setState(() {
      _cargando = true;
      _error = false;
    });

    try {
      final lista = await UsuariosService.obtenerUsuarios();
      if (!mounted) return;
      setState(() {
        _usuarios = lista;
        _cargando = false;
      });
    } catch (e) {
      debugPrint('Error al cargar usuarios: $e');
      if (!mounted) return;
      setState(() {
        _cargando = false;
        _error = true;
      });
    }
  }

  Future<void> _eliminar(UsuarioRegistrado u) async {
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Eliminar socio'),
        content: Text(
          '¿Eliminar a ${u.nombre}? Se borrarán su cuenta, sus membresías '
          'y sus mensajes. Esta acción no se puede deshacer.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Eliminar', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
    if (confirmar != true) return;

    try {
      await UsuariosService.eliminarUsuario(u.id);
      if (!mounted) return;
      setState(() => _usuarios.removeWhere((x) => x.id == u.id));
      _mostrarMensaje('Socio eliminado');
    } catch (e) {
      debugPrint('Error al eliminar usuario: $e');
      if (!mounted) return;
      _mostrarMensaje('No se pudo eliminar. Intenta de nuevo');
    }
  }

  List<UsuarioRegistrado> get _filtrados {
    if (_filtro.isEmpty) return _usuarios;
    return _usuarios.where((u) {
      return u.nombre.toLowerCase().contains(_filtro) ||
          u.correo.toLowerCase().contains(_filtro) ||
          u.id.contains(_filtro);
    }).toList();
  }

  Widget _contenido() {
    if (_cargando) {
      return const Center(
        child: CircularProgressIndicator(color: Color(0xFFFF6600)),
      );
    }

    if (_error) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'No se pudieron cargar los usuarios',
              style: TextStyle(color: Colors.white70, fontSize: 15),
            ),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: _cargar,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFFFCC00),
                foregroundColor: Colors.black,
              ),
              child: const Text('Reintentar'),
            ),
          ],
        ),
      );
    }

    final lista = _filtrados;
    if (lista.isEmpty) {
      return Center(
        child: Text(
          _usuarios.isEmpty
              ? 'Aún no hay socios registrados'
              : 'Sin resultados para la búsqueda',
          style: const TextStyle(color: Colors.white70, fontSize: 15),
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _cargar,
      child: ListView.builder(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: lista.length,
        itemBuilder: (context, index) => _tarjeta(lista[index]),
      ),
    );
  }

  Widget _linea(String texto, {bool fuerte = false}) {
    return Padding(
      padding: const EdgeInsets.only(top: 3),
      child: Text(
        texto,
        style: TextStyle(
          color: Colors.black,
          fontSize: 12,
          fontWeight: fuerte ? FontWeight.w900 : FontWeight.w600,
        ),
      ),
    );
  }

  Widget _tarjeta(UsuarioRegistrado u) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFFFCC00),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _linea(u.nombre, fuerte: true),
                _linea(u.correo),
                _linea('ID: ${u.id}'),
                _linea('Plan: ${u.membresia ?? 'Sin membresía'}'),
                _linea('Estado: ${u.estado}', fuerte: true),
                if (u.fechaPago != null)
                  _linea('Pago: ${_fmtFecha(u.fechaPago!)}'),
                if (u.fechaVencimiento != null)
                  _linea('Vence: ${_fmtFecha(u.fechaVencimiento!)}'),
                if (u.peso != null || u.estatura != null)
                  _linea(
                    'Peso: ${u.peso != null ? '${_fmtNum(u.peso!)} kg' : '—'}'
                    '  ·  Estatura: ${u.estatura != null ? '${_fmtNum(u.estatura!)} cm' : '—'}',
                  ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          ElevatedButton(
            onPressed: () => _eliminar(u),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              minimumSize: Size.zero,
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(4),
              ),
            ),
            child: const Text(
              'Eliminar',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (!AdminSession.esAdmin) {
      return const LoginScreen();
    }

    return Scaffold(
      backgroundColor: const Color(0xFF707070),
      body: SafeArea(
        child: Column(
          children: [
            _AdminHeader(
              textoBoton: 'Mensajes',
              onBoton: () {
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const AdminMessagesScreen(),
                  ),
                );
              },
            ),
            const SizedBox(height: 20),
            const Text(
              'Control De Usuarios',
              style: TextStyle(
                color: Colors.white,
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: TextField(
                onChanged: (v) =>
                    setState(() => _filtro = v.trim().toLowerCase()),
                decoration: InputDecoration(
                  hintText: 'Buscar por nombre, correo o ID',
                  hintStyle:
                      const TextStyle(fontSize: 12, color: Colors.black54),
                  prefixIcon: const Icon(Icons.search,
                      size: 18, color: Colors.black54),
                  filled: true,
                  fillColor: const Color(0xFFD9D9D9),
                  contentPadding: const EdgeInsets.symmetric(vertical: 0),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: const BorderSide(color: Colors.black45),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),
            Expanded(child: _contenido()),
            const FooterContacto(),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// PANEL DE MENSAJES (actividad: registros nuevos y membresías elegidas)
// ---------------------------------------------------------------------------

class _Evento {
  final DateTime fecha;
  final String titulo;
  final String detalle;
  final bool esMembresia;

  const _Evento({
    required this.fecha,
    required this.titulo,
    required this.detalle,
    required this.esMembresia,
  });
}

class AdminMessagesScreen extends StatefulWidget {
  const AdminMessagesScreen({super.key});

  @override
  State<AdminMessagesScreen> createState() => _AdminMessagesScreenState();
}

class _AdminMessagesScreenState extends State<AdminMessagesScreen> {
  List<_Evento> _eventos = [];
  bool _cargando = true;
  bool _error = false;

  @override
  void initState() {
    super.initState();
    if (AdminSession.esAdmin) _cargar();
  }

  Future<void> _cargar() async {
    setState(() {
      _cargando = true;
      _error = false;
    });

    try {
      final db = Supabase.instance.client;

      // Las políticas RLS de admin permiten leer todos los socios y membresías
      final usuarios = await db
          .from('usuario')
          .select('id, nombre, correo, created_at')
          .eq('rol', 'usuario')
          .order('created_at', ascending: false)
          .limit(30);

      final membresias = await db
          .from('membresias')
          .select('plan, fecha_vencimiento, created_at, usuario(id, nombre)')
          .order('created_at', ascending: false)
          .limit(30);

      final eventos = <_Evento>[];

      for (final u in usuarios) {
        eventos.add(_Evento(
          fecha: DateTime.parse(u['created_at'] as String).toLocal(),
          titulo: 'Nuevo socio registrado',
          detalle: '${u['nombre']}  ·  ID ${u['id']}\n${u['correo']}',
          esMembresia: false,
        ));
      }

      for (final m in membresias) {
        final socio = m['usuario'] as Map<String, dynamic>?;
        final vence = DateTime.parse(m['fecha_vencimiento'] as String);
        eventos.add(_Evento(
          fecha: DateTime.parse(m['created_at'] as String).toLocal(),
          titulo: 'Membresía elegida: ${m['plan']}',
          detalle: '${socio?['nombre'] ?? 'Socio'}  ·  ID ${socio?['id'] ?? '—'}'
              '\nVence: ${_fmtFecha(vence)}',
          esMembresia: true,
        ));
      }

      eventos.sort((a, b) => b.fecha.compareTo(a.fecha));

      if (!mounted) return;
      setState(() {
        _eventos = eventos;
        _cargando = false;
      });
    } catch (e) {
      debugPrint('Error al cargar actividad: $e');
      if (!mounted) return;
      setState(() {
        _cargando = false;
        _error = true;
      });
    }
  }

  Widget _contenido() {
    if (_cargando) {
      return const Center(
        child: CircularProgressIndicator(color: Color(0xFFFF6600)),
      );
    }

    if (_error) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'No se pudo cargar la actividad',
              style: TextStyle(color: Colors.white70, fontSize: 15),
            ),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: _cargar,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFFFCC00),
                foregroundColor: Colors.black,
              ),
              child: const Text('Reintentar'),
            ),
          ],
        ),
      );
    }

    if (_eventos.isEmpty) {
      return const Center(
        child: Text(
          'No hay actividad reciente',
          style: TextStyle(color: Colors.white70, fontSize: 15),
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _cargar,
      child: ListView.builder(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: _eventos.length,
        itemBuilder: (context, index) => _tarjeta(_eventos[index]),
      ),
    );
  }

  Widget _tarjeta(_Evento e) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFFFCC00),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            e.esMembresia ? Icons.card_membership : Icons.person_add_alt_1,
            color: Colors.black,
            size: 22,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  e.titulo,
                  style: const TextStyle(
                    color: Colors.black,
                    fontWeight: FontWeight.w900,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  e.detalle,
                  style: const TextStyle(
                    color: Colors.black,
                    fontWeight: FontWeight.w600,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  _fmtFechaHora(e.fecha),
                  style: const TextStyle(color: Colors.black54, fontSize: 10),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (!AdminSession.esAdmin) {
      return const LoginScreen();
    }

    return Scaffold(
      backgroundColor: const Color(0xFF707070),
      body: SafeArea(
        child: Column(
          children: [
            _AdminHeader(
              textoBoton: 'Usuarios',
              onBoton: () {
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const AdminHomeScreen(),
                  ),
                );
              },
            ),
            const SizedBox(height: 20),
            const Text(
              'Panel De Mensajes',
              style: TextStyle(
                color: Colors.white,
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            Expanded(child: _contenido()),
            const FooterContacto(),
          ],
        ),
      ),
    );
  }
}
