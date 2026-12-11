import 'package:flutter_test/flutter_test.dart';
import '../lib/incident_model.dart';

void main() {
  test('valida campos de una incidencia correcta', () {
    expect(Incident.check(tienda:'Tienda Centro',area:'Piso de venta',categoria:'Equipo',
      descripcion:'Falla en el equipo de refrigeración',prioridad:'Alta',responsable:'',estado:'Abierto'), isNull);
  });
  test('rechaza descripción muy corta', () {
    expect(Incident.check(tienda:'Tienda Centro',area:'Piso de venta',categoria:'Equipo',
      descripcion:'Falla',prioridad:'Alta',responsable:'',estado:'Abierto'), isNotNull);
  });
  test('contiene los cinco estados de Etapa 2', () => expect(Incident.states.length, 5));
}
