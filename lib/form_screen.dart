import 'package:flutter/material.dart';
import 'package:flutter_application_1/membership_data_screen.dart';
import 'package:flutter_application_1/widgets/footer_contacto.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Guardar en: lib/form_screen.dart
class FormScreen extends StatefulWidget {
  final String? planSeleccionado;

  const FormScreen({super.key, this.planSeleccionado});

  @override
  State<FormScreen> createState() => _FormScreenState();
}

class _FormScreenState extends State<FormScreen> {
  final _nombreController = TextEditingController();
  final _pesoController = TextEditingController();
  final _correoController = TextEditingController();
  final _estaturaController = TextEditingController();
  bool _cargando = false;

  @override
  void initState() {
    super.initState();
    _correoController.text =
        Supabase.instance.client.auth.currentUser?.email ?? '';
    _cargarPerfil();
  }

  @override
  void dispose() {
    _nombreController.dispose();
    _pesoController.dispose();
    _correoController.dispose();
    _estaturaController.dispose();
    super.dispose();
  }

  // Rellena los campos con lo que el usuario ya tiene guardado
  Future<void> _cargarPerfil() async {
    final supabase = Supabase.instance.client;
    final user = supabase.auth.currentUser;
    if (user == null) return;

    try {
      final perfil = await supabase
          .from('usuario')
          .select()
          .eq('auth_id', user.id)
          .maybeSingle();

      if (!mounted || perfil == null) return;
      setState(() {
        _nombreController.text = perfil['nombre']?.toString() ?? '';
        _pesoController.text = perfil['peso']?.toString() ?? '';
        _estaturaController.text = perfil['estatura']?.toString() ?? '';
      });
    } catch (e) {
      debugPrint('Error al cargar perfil: $e');
    }
  }

  void _mostrarMensaje(String texto) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(texto)));
  }

  Future<void> _continuar() async {
    if (_cargando) return;

    final nombre = _nombreController.text.trim();
    final correo = _correoController.text.trim();
    final pesoTxt = _pesoController.text.trim().replaceAll(',', '.');
    final estaturaTxt = _estaturaController.text.trim().replaceAll(',', '.');
    final peso = double.tryParse(pesoTxt);
    final estatura = double.tryParse(estaturaTxt);

    if (nombre.length < 3) {
      _mostrarMensaje('Escribe tu nombre completo');
      return;
    }
    if (peso == null || peso < 20 || peso > 300) {
      _mostrarMensaje('Escribe un peso válido en kg (entre 20 y 300)');
      return;
    }
    if (estatura == null || estatura < 100 || estatura > 250) {
      _mostrarMensaje('Escribe una estatura válida en cm (entre 100 y 250)');
      return;
    }

    setState(() => _cargando = true);

    try {
      final supabase = Supabase.instance.client;
      final user = supabase.auth.currentUser;

      if (user != null) {
        await supabase.from('usuario').update({
          'nombre': nombre,
          'peso': peso,
          'estatura': estatura,
        }).eq('auth_id', user.id);
      }

      if (!mounted) return;
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => MembershipDataScreen(
            nombre: nombre,
            peso: pesoTxt,
            estatura: estaturaTxt,
            correo: correo,
            planSeleccionado: widget.planSeleccionado,
          ),
        ),
      );
    } on PostgrestException catch (e) {
      debugPrint('Error al guardar datos: ${e.message}');
      if (!mounted) return;
      _mostrarMensaje('No se pudieron guardar tus datos. Intenta de nuevo');
    } catch (e) {
      debugPrint('Error: $e');
      if (!mounted) return;
      _mostrarMensaje('Error de conexión. Revisa tu internet');
    } finally {
      if (mounted) setState(() => _cargando = false);
    }
  }

  Widget _campo({
    required String etiqueta,
    required TextEditingController controller,
    required String hint,
    required IconData icono,
    TextInputType? teclado,
    bool soloLectura = false,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          etiqueta,
          style: const TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.bold,
            color: Colors.black87,
          ),
        ),
        const SizedBox(height: 4),
        TextField(
          controller: controller,
          keyboardType: teclado,
          readOnly: soloLectura,
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: const TextStyle(fontSize: 12, color: Colors.black54),
            prefixIcon: Icon(icono, size: 16, color: Colors.black54),
            filled: true,
            fillColor: soloLectura
                ? const Color(0xFFC4C4C4)
                : const Color(0xFFD9D9D9),
            contentPadding: const EdgeInsets.symmetric(vertical: 0),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(4),
              borderSide: const BorderSide(color: Colors.black45),
            ),
          ),
        ),
        const SizedBox(height: 16),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    const decimal = TextInputType.numberWithOptions(decimal: true);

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
                      Container(
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          color: Colors.purple,
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: const Icon(Icons.fitness_center,
                            color: Colors.white, size: 20),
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
                    onPressed: () => Navigator.pop(context),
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
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24.0),
                child: Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: const Color(0xFFB5B5B5),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.black45, width: 1),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _campo(
                        etiqueta: 'NOMBRE COMPLETO',
                        controller: _nombreController,
                        hint: 'Ej. Juan Pérez López',
                        icono: Icons.person_outline,
                      ),
                      _campo(
                        etiqueta: 'PESO (KG)',
                        controller: _pesoController,
                        hint: '(kg)',
                        icono: Icons.fitness_center_outlined,
                        teclado: decimal,
                      ),
                      _campo(
                        etiqueta: 'CORREO ELECTRONICO',
                        controller: _correoController,
                        hint: 'Ejemplo@gmail.com',
                        icono: Icons.email_outlined,
                        teclado: TextInputType.emailAddress,
                        soloLectura: true,
                      ),
                      _campo(
                        etiqueta: 'ESTATURA',
                        controller: _estaturaController,
                        hint: '(cm)',
                        icono: Icons.height,
                        teclado: decimal,
                      ),
                      const SizedBox(height: 14),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: _cargando ? null : _continuar,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFFFFCC00),
                            foregroundColor: Colors.black,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(4),
                            ),
                            padding: const EdgeInsets.symmetric(vertical: 12),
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
                                  'Ver Planes',
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16,
                                  ),
                                ),
                        ),
                      ),
                    ],
                  ),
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
