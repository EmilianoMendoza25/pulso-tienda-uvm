export const STATES = ['Abierto', 'Asignado', 'En atención', 'Atendido', 'Validado'];
export const PRIORITIES = ['Baja', 'Media', 'Alta'];
const clean = (value) => String(value ?? '').trim();

export function validateIncident(raw) {
  const record = {
    tienda: clean(raw.tienda), area: clean(raw.area), categoria: clean(raw.categoria),
    descripcion: clean(raw.descripcion), prioridad: clean(raw.prioridad),
    responsable: clean(raw.responsable), estado: clean(raw.estado),
  };
  if (record.tienda.length < 2 || record.tienda.length > 80) throw Error('Indica una tienda válida (2 a 80 caracteres).');
  if (record.area.length < 2 || record.area.length > 80) throw Error('Indica un área válida (2 a 80 caracteres).');
  if (record.categoria.length < 2 || record.categoria.length > 60) throw Error('Indica una categoría válida.');
  if (record.descripcion.length < 10 || record.descripcion.length > 500) throw Error('La descripción debe tener entre 10 y 500 caracteres.');
  if (!PRIORITIES.includes(record.prioridad)) throw Error('La prioridad no es válida.');
  if (!STATES.includes(record.estado)) throw Error('El estado no es válido.');
  if (record.responsable.length > 80) throw Error('El responsable es demasiado largo.');
  return record;
}

export function makeIncident(raw, id, now = new Date().toISOString()) {
  return {id, ...validateIncident(raw), createdAt: now, updatedAt: now};
}

export function updateIncident(old, raw, now = new Date().toISOString()) {
  return {...old, ...validateIncident(raw), updatedAt: now};
}

export function escapeHtml(str) {
  return String(str).replace(/[&<>"']/g, c => ({'&':'&amp;','<':'&lt;','>':'&gt;','"':'&quot;',"'":'&#39;'}[c]));
}
