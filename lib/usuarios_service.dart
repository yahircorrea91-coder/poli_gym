import 'package:supabase_flutter/supabase_flutter.dart';


class UsuarioRegistrado {
  final String id;
  final String nombre;
  final String correo;
  final String? membresia;
  final double? peso;
  final double? estatura;
  final DateTime? fechaPago;
  final DateTime? fechaVencimiento;
  final String estado; // Activo | Vencida | Sin membresía

  const UsuarioRegistrado({
    required this.id,
    required this.nombre,
    this.correo = '',
    this.membresia,
    this.peso,
    this.estatura,
    this.fechaPago,
    this.fechaVencimiento,
    this.estado = 'Sin membresía',
  });

  bool get tieneMembresia => membresia != null;

  factory UsuarioRegistrado.fromMap(Map<String, dynamic> m) {
    final lista = (m['membresias'] as List?) ?? const [];
    final mem = lista.isNotEmpty ? lista.first as Map<String, dynamic> : null;

    final venc = mem != null
        ? DateTime.parse(mem['fecha_vencimiento'] as String)
        : null;
    final hoy = DateTime.now();
    final hoySinHora = DateTime(hoy.year, hoy.month, hoy.day);

    String estado = 'Sin membresía';
    if (venc != null) {
      estado = venc.isBefore(hoySinHora) ? 'Vencida' : 'Activo';
    }

    return UsuarioRegistrado(
      id: m['id'].toString(),
      nombre: (m['nombre'] ?? '') as String,
      correo: (m['correo'] ?? '') as String,
      membresia: mem?['plan'] as String?,
      peso: (m['peso'] as num?)?.toDouble(),
      estatura: (m['estatura'] as num?)?.toDouble(),
      fechaPago:
          mem != null ? DateTime.parse(mem['fecha_pago'] as String) : null,
      fechaVencimiento: venc,
      estado: estado,
    );
  }
}

/// Guardar en: lib/usuarios_service.dart
class UsuariosService {
  UsuariosService._();

  static SupabaseClient get _db => Supabase.instance.client;

  /// Solo funciona con sesión de admin (lo exigen las políticas RLS).
  static Future<List<UsuarioRegistrado>> obtenerUsuarios() async {
    final datos = await _db
        .from('usuario')
        .select(
          'id, nombre, correo, peso, estatura, rol, '
          'membresias(plan, fecha_pago, fecha_vencimiento, estado)',
        )
        .eq('rol', 'usuario')
        .eq('membresias.estado', 'activa')
        .order('nombre');

    return datos.map<UsuarioRegistrado>(UsuarioRegistrado.fromMap).toList();
  }

  /// Borra la cuenta completa. Solo admin.
  static Future<void> eliminarUsuario(String id) async {
    await _db.rpc('admin_eliminar_usuario', params: {'p_id': int.parse(id)});
  }
}
