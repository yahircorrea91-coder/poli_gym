class UsuarioRegistrado {
  final String id;
  String nombre;
  String correo;
  bool tieneMembresia;
  String? membresia;
  String? peso;
  String? estatura;
  String? fechaPago;
  String? fechaVencimiento;
  String estado;

  UsuarioRegistrado({
    required this.id,
    required this.nombre,
    this.correo = '',
    this.tieneMembresia = false,
    this.membresia,
    this.peso,
    this.estatura,
    this.fechaPago,
    this.fechaVencimiento,
    this.estado = 'Sin membresía',
  });
}

class UsuariosService {
  UsuariosService._();

  static final List<UsuarioRegistrado> usuarios = [];

  static void registrarUsuarioInicial({
    required String id,
    required String nombre,
    String correo = '',
  }) {
    final existe = usuarios.any((u) => u.id == id);
    if (!existe) {
      usuarios.insert(
        0,
        UsuarioRegistrado(
          id: id,
          nombre: nombre,
          correo: correo,
          tieneMembresia: false,
          estado: 'Sin membresía',
        ),
      );
    }
  }

  static void asignarMembresiaAUsuario({
    required String id,
    required String nombre,
    String correo = '',
    required String membresia,
    required String peso,
    required String estatura,
    required String fechaPago,
    required String fechaVencimiento,
  }) {
    final indice = usuarios.indexWhere((u) => u.id == id);
    final actualizado = UsuarioRegistrado(
      id: id,
      nombre: nombre,
      correo: correo,
      tieneMembresia: true,
      membresia: membresia,
      peso: peso,
      estatura: estatura,
      fechaPago: fechaPago,
      fechaVencimiento: fechaVencimiento,
      estado: 'Activo',
    );

    if (indice != -1) {
      usuarios[indice] = actualizado;
    } else {
      usuarios.insert(0, actualizado);
    }
  }

  static void eliminarUsuario(String id) {
    usuarios.removeWhere((u) => u.id == id);
  }
}