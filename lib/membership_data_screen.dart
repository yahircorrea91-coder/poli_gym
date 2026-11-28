import 'package:flutter/material.dart';
import 'package:flutter_application_1/home_screen.dart';
import 'package:flutter_application_1/mensajes_service.dart';
import 'package:flutter_application_1/user_messages_screen.dart';
import 'package:flutter_application_1/widgets/footer_contacto.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Guardar en: lib/membership_data_screen.dart
// Debe coincidir con "v_hoy + 15" de la función SQL asignar_membresia
const int _diasPorPeriodo = 15;

class MembershipDataScreen extends StatefulWidget {
  final String nombre;
  final String peso;
  final String estatura;
  final String correo;
  final String? planSeleccionado;

  const MembershipDataScreen({
    super.key,
    required this.nombre,
    required this.peso,
    required this.estatura,
    required this.correo,
    this.planSeleccionado,
  });

  @override
  State<MembershipDataScreen> createState() => _MembershipDataScreenState();
}

class _MembershipDataScreenState extends State<MembershipDataScreen> {
  bool _cargando = true;
  bool _guardando = false;
  String? _idSocio;
  Map<String, dynamic>? _membresiaActiva;

  String get _plan => widget.planSeleccionado ?? 'Plan Básico';

  // ¿Ya tiene activo justamente el plan que eligió?
  bool get _yaTieneEstePlan =>
      _membresiaActiva != null && _membresiaActiva!['plan'] == _plan;

  @override
  void initState() {
    super.initState();
    _cargarDatos();
  }

  String _formatearFecha(DateTime fecha) {
    final dia = fecha.day.toString().padLeft(2, '0');
    final mes = fecha.month.toString().padLeft(2, '0');
    return '$dia/$mes/${fecha.year}';
  }

  void _mostrarMensaje(String texto) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(texto)));
  }

  Future<void> _cargarDatos() async {
    final supabase = Supabase.instance.client;
    final user = supabase.auth.currentUser;
    if (user == null) return;

    try {
      final perfil = await supabase
          .from('usuario')
          .select('id')
          .eq('auth_id', user.id)
          .maybeSingle();

      Map<String, dynamic>? activa;
      if (perfil != null) {
        activa = await supabase
            .from('membresias')
            .select()
            .eq('usuario_id', perfil['id'])
            .eq('estado', 'activa')
            .order('created_at', ascending: false)
            .limit(1)
            .maybeSingle();
      }

      if (!mounted) return;
      setState(() {
        _idSocio = perfil?['id']?.toString();
        _membresiaActiva = activa;
        _cargando = false;
      });
    } catch (e) {
      debugPrint('Error al cargar datos de membresía: $e');
      if (!mounted) return;
      setState(() => _cargando = false);
      _mostrarMensaje('No se pudieron cargar tus datos. Revisa tu conexión');
    }
  }

  Future<void> _agregarMembresia() async {
    if (_guardando || _yaTieneEstePlan) return;
    setState(() => _guardando = true);

    try {
      await Supabase.instance.client
          .rpc('asignar_membresia', params: {'p_plan': _plan});

      // El mensaje no debe romper la asignación si falla
      try {
        await MensajesService.agregarMensaje(
          titulo: '${widget.nombre} , ${_idSocio ?? ''}',
          subtitulo: 'Membresia: $_plan',
          cuerpo: '¡Ya Formas Parte De PoliGYM!',
        );
      } catch (e) {
        debugPrint('Error al guardar mensaje: $e');
      }

      await _cargarDatos();
      if (!mounted) return;
      _mostrarMensaje(
        'Membresía agregada. Revisa tus mensajes arriba a la izquierda.',
      );
    } on PostgrestException catch (e) {
      debugPrint('Error rpc asignar_membresia: ${e.message}');
      if (!mounted) return;
      // P0001 = errores que lanzamos nosotros con "raise exception"
      _mostrarMensaje(
        e.code == 'P0001'
            ? e.message
            : 'No se pudo agregar la membresía. Intenta de nuevo',
      );
    } catch (e) {
      debugPrint('Error: $e');
      if (!mounted) return;
      _mostrarMensaje('Error de conexión. Revisa tu internet');
    } finally {
      if (mounted) setState(() => _guardando = false);
    }
  }

  Widget _fila(String texto) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Text(
        texto,
        textAlign: TextAlign.center,
        style: const TextStyle(
          color: Colors.black,
          fontWeight: FontWeight.w800,
          fontSize: 14,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Si ya tiene el plan, mostramos sus fechas reales; si no, una vista previa
    final hoy = DateTime.now();
    final fechaPago = _yaTieneEstePlan
        ? DateTime.parse(_membresiaActiva!['fecha_pago'] as String)
        : hoy;
    final fechaVenc = _yaTieneEstePlan
        ? DateTime.parse(_membresiaActiva!['fecha_vencimiento'] as String)
        : hoy.add(const Duration(days: _diasPorPeriodo));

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
                  ElevatedButton.icon(
                    onPressed: () {
                      Navigator.pushAndRemoveUntil(
                        context,
                        MaterialPageRoute(
                            builder: (context) => const HomeScreen()),
                        (route) => false,
                      );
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
                      style:
                          TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: _cargando
                  ? const Center(
                      child:
                          CircularProgressIndicator(color: Color(0xFFFF6600)),
                    )
                  : SingleChildScrollView(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 28, vertical: 20),
                      child: Column(
                        children: [
                          const Text(
                            'Datos De Membresía',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 24),
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.fromLTRB(20, 28, 20, 8),
                            decoration: BoxDecoration(
                              color: const Color(0xFFE5B80B),
                              borderRadius: BorderRadius.circular(28),
                            ),
                            child: Column(
                              children: [
                                _fila('Nombre: ${widget.nombre}'),
                                _fila('Plan: $_plan'),
                                _fila('Peso: ${widget.peso} kg'),
                                _fila('Estatura: ${widget.estatura} cm'),
                                _fila(
                                    'Fecha De Pago: ${_formatearFecha(fechaPago)}'),
                                _fila(
                                    'Fecha De Vencimiento: ${_formatearFecha(fechaVenc)}'),
                                _fila('ID Asignado: ${_idSocio ?? '—'}'),
                                const SizedBox(height: 8),
                                ElevatedButton(
                                  onPressed: (_guardando || _yaTieneEstePlan)
                                      ? null
                                      : _agregarMembresia,
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: const Color(0xFFFF4500),
                                    foregroundColor: Colors.black,
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 22,
                                      vertical: 12,
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(6),
                                    ),
                                  ),
                                  child: _guardando
                                      ? const SizedBox(
                                          height: 20,
                                          width: 20,
                                          child: CircularProgressIndicator(
                                            strokeWidth: 2,
                                            color: Colors.black,
                                          ),
                                        )
                                      : Text(
                                          _yaTieneEstePlan
                                              ? 'Membresía activa'
                                              : 'Agregar Membresía',
                                          style: const TextStyle(
                                            fontWeight: FontWeight.w900,
                                            fontSize: 14,
                                          ),
                                        ),
                                ),
                                const SizedBox(height: 20),
                              ],
                            ),
                          ),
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
}
