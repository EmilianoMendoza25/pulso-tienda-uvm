from pathlib import Path
root=Path(__file__).resolve().parents[1]
rules=(root/'firestore.rules').read_text(encoding='utf-8')
code=(root/'web/app.mjs').read_text(encoding='utf-8')
checks={
 'Reglas no conceden acceso global a cualquiera': 'allow read, write: if true' not in rules and 'allow read, write: if request.auth != null;' not in rules,
 'Ruta de datos segmentada por UID': 'match /usuarios/{userId}/incidencias/{incidenciaId}' in rules,
 'Autenticacion requerida y UID verificado': 'request.auth.uid == userId' in rules,
 'Validacion de campos y longitudes': 'hasOnly' in rules and '.size()' in rules,
 'Interfaz convierte entradas en texto seguro': 'escapeHtml' in code,
 'No contiene token de cuenta de servicio': 'private_key' not in code and 'BEGIN PRIVATE KEY' not in code,
}
for k,v in checks.items(): print(('APROBADO' if v else 'REVISAR')+' | '+k)
print(f'Resultado: {sum(checks.values())}/{len(checks)} revisiones estáticas de configuración.')
if not all(checks.values()): raise SystemExit(1)
