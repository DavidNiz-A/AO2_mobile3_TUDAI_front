import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter/services.dart';
import '../models/contact.dart';
import '../providers/auth_provider.dart';
import '../providers/contacts_provider.dart';

class ContactFormScreen extends StatefulWidget {
  final Contact? contact;
  const ContactFormScreen({super.key, this.contact});

  @override
  State<ContactFormScreen> createState() => _ContactFormScreenState();
}

class _ContactFormScreenState extends State<ContactFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nombreCtrl = TextEditingController();
  final _apellidoCtrl = TextEditingController();
  final _telCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _dirCtrl = TextEditingController();
  final _fechaCtrl = TextEditingController();

  DateTime? _fechaNacimiento;
  String? _genero;

  bool _saving = false;

  @override
  void initState() {
    super.initState();
    // precargar los datos del contacto si estamos editando
    if (widget.contact != null) {
      _nombreCtrl.text = widget.contact!.nombre;
      _apellidoCtrl.text = widget.contact!.apellido;
      _telCtrl.text = widget.contact!.telefono;
      _emailCtrl.text = widget.contact!.email;
      _dirCtrl.text = widget.contact!.direccion;
      _fechaNacimiento = widget.contact!.fechaNacimiento;
      _genero = widget.contact!.genero;
      if (_fechaNacimiento != null) {
        _fechaCtrl.text = _formatDate(_fechaNacimiento!);
      }
    }
  }

  @override
  void dispose() {
    _nombreCtrl.dispose();
    _apellidoCtrl.dispose();
    _telCtrl.dispose();
    _emailCtrl.dispose();
    _dirCtrl.dispose();
    _fechaCtrl.dispose();
    super.dispose();
  }

  String? _req(String? v, String campo) =>
      (v == null || v.trim().isEmpty) ? 'Ingrese $campo' : null;

  String? _validEmail(String? v) {
    if (_req(v, 'el email') != null) return 'Ingrese el email';
    if (!(v!.contains('@') && v.contains('.'))) return 'Email inválido';
    return null;
  }

  String _formatDate(DateTime date) {
    return '${date.year.toString().padLeft(4, '0')}-'
        '${date.month.toString().padLeft(2, '0')}-'
        '${date.day.toString().padLeft(2, '0')}';
  }

  Future<void> _pickDate() async {
    final initialDate = _fechaNacimiento ?? DateTime(1990, 1, 1);
    final picked = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
    );
    if (picked == null) return;
    setState(() {
      _fechaNacimiento = picked;
      _fechaCtrl.text = _formatDate(picked);
    });
  }

  Future<void> _save() async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;

    setState(() => _saving = true);

    final contact = Contact(
      id: widget.contact?.id,
      usuarioId:
          widget.contact?.usuarioId ?? context.read<AuthProvider>().currentUserId,
      nombre: _nombreCtrl.text.trim(),
      apellido: _apellidoCtrl.text.trim(),
      telefono: _telCtrl.text.trim(),
      email: _emailCtrl.text.trim(),
      direccion: _dirCtrl.text.trim(),
      fechaNacimiento: _fechaNacimiento,
      genero: _genero,
    );

    final provider = context.read<ContactsProvider>();

    if (contact.usuarioId == null) {
      if (!mounted) return;
      setState(() => _saving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No se pudo identificar el usuario actual')),
      );
      return;
    }

    // Si existe lo actualiza, si no, lo agrega
    if (widget.contact == null) {
      final ok = await provider.add(contact);
      if (!mounted) return;
      if (!ok) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(provider.errorMessage ?? 'No se pudo guardar')),
        );
        setState(() => _saving = false);
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Contacto agregado')),
      );
    } else {
      final ok = await provider.update(contact);
      if (!mounted) return;
      if (!ok) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(provider.errorMessage ?? 'No se pudo actualizar')),
        );
        setState(() => _saving = false);
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Contacto actualizado')),
      );
    }

    if (!mounted) return;
    setState(() => _saving = false);
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.contact != null;
    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? 'Editar contacto' : 'Nuevo contacto'),
        actions: [
          IconButton(
            onPressed: _saving ? null : _save,
            icon: const Icon(Icons.save),
            tooltip: 'Guardar',
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Form(
            key: _formKey,
            child: Column(
              children: [
                TextFormField(
                  controller: _nombreCtrl,
                  decoration: const InputDecoration(labelText: 'Nombre'),
                  textInputAction: TextInputAction.next,
                  validator: (v) => _req(v, 'el nombre'),
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(
                      RegExp(r"[a-zA-ZáéíóúÁÉÍÓÚñÑ\s'\-]"),
                    ),
                    LengthLimitingTextInputFormatter(30),
                  ],
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _apellidoCtrl,
                  decoration: const InputDecoration(labelText: 'Apellido'),
                  textInputAction: TextInputAction.next,
                  validator: (v) => _req(v, 'el apellido'),
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(
                      RegExp(r"[a-zA-ZáéíóúÁÉÍÓÚñÑ\s'\-]"),
                    ),
                    LengthLimitingTextInputFormatter(30),
                  ],
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _telCtrl,
                  decoration: const InputDecoration(labelText: 'Teléfono'),
                  keyboardType: TextInputType.phone,
                  textInputAction: TextInputAction.next,
                  validator: (v) => _req(v, 'el teléfono'),
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(RegExp(r"[0-9+\s\-]")),
                    LengthLimitingTextInputFormatter(18),
                  ],
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _emailCtrl,
                  decoration: const InputDecoration(labelText: 'Email'),
                  keyboardType: TextInputType.emailAddress,
                  textInputAction: TextInputAction.next,
                  validator: _validEmail,
                  inputFormatters: [
                    FilteringTextInputFormatter.deny(RegExp(r"\s")),
                    LengthLimitingTextInputFormatter(60),
                  ],
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _dirCtrl,
                  decoration: const InputDecoration(labelText: 'Domicilio'),
                  textInputAction: TextInputAction.done,
                  validator: (v) => _req(v, 'el domicilio'),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _fechaCtrl,
                  readOnly: true,
                  decoration: InputDecoration(
                    labelText: 'Fecha de nacimiento',
                    suffixIcon: IconButton(
                      onPressed: _pickDate,
                      icon: const Icon(Icons.calendar_today),
                    ),
                  ),
                  onTap: _pickDate,
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  initialValue: _genero,
                  decoration: const InputDecoration(labelText: 'Género'),
                  items: const [
                    DropdownMenuItem(value: 'Masculino', child: Text('Masculino')),
                    DropdownMenuItem(value: 'Femenino', child: Text('Femenino')),
                    DropdownMenuItem(value: 'Otro', child: Text('Otro')),
                    DropdownMenuItem(value: 'Prefiero no decir', child: Text('Prefiero no decir')),
                  ],
                  onChanged: (value) => setState(() => _genero = value),
                ),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _saving ? null : _save,
                    child: _saving
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : Text(
                            isEditing ? 'Guardar cambios' : 'Guardar contacto',
                          ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
