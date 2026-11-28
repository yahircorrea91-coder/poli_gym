import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class MensajeItem {
  final int id;
  final String titulo;
  final String subtitulo;
  final String cuerpo;
  final bool leido;
  final DateTime fecha;

  const MensajeItem({
    required this.id,
    required this.titulo,
    required this.subtitulo,
    required this.cuerpo,
    required this.leido,
    required this.fecha,
  });

  factory MensajeItem.fromMap(Map<String, dynamic> m) => MensajeItem(
        id: m['id'] as int,
        titulo: m['titulo'] as String,
        subtitulo: m['subtitulo'] as String,
        cuerpo: m['cuerpo'] as String,
        leido: m['leido'] as bool,
        fecha: DateTime.parse(m['created_at'] as String).toLocal(),
      );
}

/// Guardar en: lib/mensajes_service.dart
class MensajesService {
  MensajesService._();

  static SupabaseClient get _db => Supabase.instance.client;

  // ID de socio del usuario que tiene la sesión abierta
  static Future<int?> _miUsuarioId() async {
    final user = _db.auth.currentUser;
    if (user == null) return null;
    final perfil = await _db
        .from('usuario')
        .select('id')
        .eq('auth_id', user.id)
        .maybeSingle();
    return perfil?['id'] as int?;
  }

  // RLS hace que cada usuario solo reciba sus propios mensajes
  static Future<List<MensajeItem>> obtenerMensajes() async {
    final datos = await _db
        .from('mensajes')
        .select()
        .order('created_at', ascending: false);
    return datos.map<MensajeItem>(MensajeItem.fromMap).toList();
  }

  static Future<void> agregarMensaje({
    required String titulo,
    required String subtitulo,
    required String cuerpo,
  }) async {
    final usuarioId = await _miUsuarioId();
    if (usuarioId == null) {
      debugPrint('agregarMensaje: no hay usuario con sesión');
      return;
    }
    await _db.from('mensajes').insert({
      'usuario_id': usuarioId,
      'titulo': titulo,
      'subtitulo': subtitulo,
      'cuerpo': cuerpo,
    });
  }

  // Se llama solo desde el registro
  static Future<void> enviarBienvenidaPrimeraVez({
    required String nombre,
    required String idUsuario,
  }) {
    return agregarMensaje(
      titulo: '$nombre , $idUsuario',
      subtitulo: '¡Bienvenido a POLIGYM!',
      cuerpo: 'Tu cuenta se creó correctamente. ¡Bienvenido!',
    );
  }

  static Future<void> eliminarMensaje(int id) async {
    await _db.from('mensajes').delete().eq('id', id);
  }

  static Future<void> marcarLeido(int id) async {
    await _db.from('mensajes').update({'leido': true}).eq('id', id);
  }

  static Future<void> marcarTodosLeidos() async {
    await _db.from('mensajes').update({'leido': true}).eq('leido', false);
  }
}
