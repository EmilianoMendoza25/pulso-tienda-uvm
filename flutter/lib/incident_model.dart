class Incident {
  static const states = <String>['Abierto', 'Asignado', 'En atención', 'Atendido', 'Validado'];
  static const priorities = <String>['Baja', 'Media', 'Alta'];

  final String id;
  final String tienda;
  final String area;
  final String categoria;
  final String descripcion;
  final String prioridad;
  final String responsable;
  final String estado;
  final String createdAt;
  final String updatedAt;

  const Incident({required this.id, required this.tienda, required this.area,
    required this.categoria, required this.descripcion, required this.prioridad,
    required this.responsable, required this.estado, required this.createdAt,
    required this.updatedAt});

  factory Incident.fromMap(String id, Map<String, dynamic> m) => Incident(
    id: id, tienda: m['tienda'] as String? ?? '', area: m['area'] as String? ?? '',
    categoria: m['categoria'] as String? ?? '', descripcion: m['descripcion'] as String? ?? '',
    prioridad: m['prioridad'] as String? ?? 'Media', responsable: m['responsable'] as String? ?? '',
    estado: m['estado'] as String? ?? 'Abierto', createdAt: m['createdAt'] as String? ?? '',
    updatedAt: m['updatedAt'] as String? ?? '');

  static String? check({required String tienda, required String area, required String categoria,
    required String descripcion, required String prioridad, required String responsable,
    required String estado}) {
    if (tienda.trim().length < 2 || tienda.trim().length > 80) return 'Tienda: 2 a 80 caracteres.';
    if (area.trim().length < 2 || area.trim().length > 80) return 'Área: 2 a 80 caracteres.';
    if (categoria.trim().length < 2 || categoria.trim().length > 60) return 'Categoría: 2 a 60 caracteres.';
    if (descripcion.trim().length < 10 || descripcion.trim().length > 500) return 'Descripción: 10 a 500 caracteres.';
    if (responsable.trim().length > 80) return 'Responsable: máximo 80 caracteres.';
    if (!priorities.contains(prioridad) || !states.contains(estado)) return 'Prioridad o estado inválido.';
    return null;
  }

  static Map<String, dynamic> fields({required String tienda, required String area,
    required String categoria, required String descripcion, required String prioridad,
    required String responsable, required String estado}) => {
    'tienda': tienda.trim(), 'area': area.trim(), 'categoria': categoria.trim(),
    'descripcion': descripcion.trim(), 'prioridad': prioridad,
    'responsable': responsable.trim(), 'estado': estado,
  };
}
