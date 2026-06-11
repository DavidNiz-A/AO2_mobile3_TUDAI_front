class Contact {
  final String? id;
  final int? usuarioId;
  final String nombre;
  final String apellido;
  final String email;
  final String telefono;
  final DateTime? fechaNacimiento;
  final String? genero;
  final String? avatarUrl;
  final String direccion;

  const Contact({
    this.id,
    this.usuarioId,
    required this.nombre,
    required this.apellido,
    required this.email,
    required this.telefono,
    required this.direccion,
    this.fechaNacimiento,
    this.genero,
    this.avatarUrl,
  });

  Map<String, dynamic> toJson({bool includeId = true}) {
    final data = <String, dynamic>{
      'nombre': nombre,
      'apellido': apellido,
      'email': email,
      'telefono': telefono,
      'domicilio': direccion,
    };
    if (includeId && id != null) {
      data['id'] = id;
    }
    if (usuarioId != null) {
      data['usuarioId'] = usuarioId;
    }
    if (fechaNacimiento != null) {
      data['fechaNacimiento'] = fechaNacimiento!.toIso8601String();
    }
    if (genero != null && genero!.isNotEmpty) {
      data['genero'] = genero;
    }
    if (avatarUrl != null && avatarUrl!.isNotEmpty) {
      data['avatarUrl'] = avatarUrl;
    }
    return data;
  }

  Map<String, dynamic> toMap() => toJson();

  factory Contact.fromMap(Map<String, dynamic> map) => Contact.fromJson(map);

  factory Contact.fromJson(Map<String, dynamic> json) => Contact(
    id: _pickString(json, const ['id', 'contactoId', 'contactId', 'Id']),
    usuarioId: _pickInt(json, const ['usuarioId', 'usuario_id', 'userId', 'UserId']),
    nombre: _pickString(json, const ['nombre', 'Nombre']),
    apellido: _pickString(json, const ['apellido', 'Apellido']),
    email: _pickString(json, const ['email', 'Email']),
    telefono: _pickString(json, const ['telefono', 'Telefono', 'teléfono', 'Teléfono']),
    direccion: _pickString(json, const ['domicilio', 'Domicilio', 'direccion', 'Direccion', 'Dirección']),
    fechaNacimiento: _pickDateTime(json, const ['fechaNacimiento', 'fecha_nacimiento', 'FechaNacimiento']),
    genero: _pickOptionalString(json, const ['genero', 'género', 'Genero']),
    avatarUrl: _pickOptionalString(json, const ['avatarUrl', 'AvatarUrl']),
  );

  static String _pickString(Map<String, dynamic> json, List<String> keys) {
    for (final key in keys) {
      final value = json[key];
      if (value != null) {
        return value.toString();
      }
    }
    return '';
  }

  static String? _pickOptionalString(Map<String, dynamic> json, List<String> keys) {
    for (final key in keys) {
      final value = json[key];
      if (value != null) {
        final text = value.toString();
        if (text.isNotEmpty) {
          return text;
        }
      }
    }
    return null;
  }

  static int? _pickInt(Map<String, dynamic> json, List<String> keys) {
    for (final key in keys) {
      final value = json[key];
      if (value == null) {
        continue;
      }
      if (value is int) {
        return value;
      }
      return int.tryParse(value.toString());
    }
    return null;
  }

  static DateTime? _pickDateTime(Map<String, dynamic> json, List<String> keys) {
    for (final key in keys) {
      final value = json[key];
      if (value == null) continue;
      if (value is DateTime) return value;
      return DateTime.tryParse(value.toString());
    }
    return null;
  }
}
