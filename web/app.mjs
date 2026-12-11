import {settings} from './firebase-config.js';
import {STATES, PRIORITIES, validateIncident, makeIncident, updateIncident, escapeHtml} from './incident-model.mjs';

const $ = (selector) => document.querySelector(selector);
const form = $('#incident-form');
const list = $('#incident-list');
const appStatus = $('#app-status');
const modal = $('#modal');
const statTotal = $('#count-total');
const statOpen = $('#count-open');
const statDone = $('#count-done');
let store;
let editing = null;
let records = [];

function setStatus(message, kind='success') { appStatus.textContent = message; appStatus.className = `notice ${kind}`; }
function formRecord() { return Object.fromEntries(new FormData(form).entries()); }
function idGen() { return (crypto.randomUUID ? crypto.randomUUID() : `pt-${Date.now()}-${Math.random()}`); }

function localAdapter() {
  const KEY = 'pulso-tienda-etapa3-v1';
  const read = () => JSON.parse(localStorage.getItem(KEY) || '[]');
  const write = rows => localStorage.setItem(KEY, JSON.stringify(rows));
  return {
    async list() { return read().sort((a,b)=> b.createdAt.localeCompare(a.createdAt)); },
    async create(raw) { const row = makeIncident(raw, idGen()); write([row,...read()]); return row.id; },
    async update(id, raw) { const rows=read(); const i=rows.findIndex(x=>x.id===id); if(i===-1) throw Error('Incidencia no encontrada.'); rows[i]=updateIncident(rows[i],raw); write(rows); },
    async remove(id) { write(read().filter(x=>x.id !== id)); },
  };
}

async function firebaseAdapter() {
  const config = settings.firebase;
  if (Object.values(config).some(x=> String(x).includes('REEMPLAZAR'))) throw Error('Completa firebase-config.js antes de activar la nube.');
  const base = 'https://www.gstatic.com/firebasejs/13.4.0/';
  const [{initializeApp}, auth, firestore] = await Promise.all([
    import(base+'firebase-app.js'), import(base+'firebase-auth.js'), import(base+'firebase-firestore.js'),
  ]);
  const app = initializeApp(config);
  const identity = auth.getAuth(app);
  const user = (await auth.signInAnonymously(identity)).user;
  const db = firestore.getFirestore(app);
  const coll = firestore.collection(db, 'usuarios', user.uid, 'incidencias');
  return {
    async list(){ const snap=await firestore.getDocs(coll); return snap.docs.map(d=>({id:d.id,...d.data()})).sort((a,b)=>String(b.createdAt).localeCompare(String(a.createdAt))); },
    async create(raw){ const now=new Date().toISOString(); const doc=await firestore.addDoc(coll,{...validateIncident(raw),createdAt:now, updatedAt:now}); return doc.id; },
    async update(id,raw){ await firestore.updateDoc(firestore.doc(coll,id), {...validateIncident(raw),updatedAt:new Date().toISOString()}); },
    async remove(id){ await firestore.deleteDoc(firestore.doc(coll,id)); },
  };
}

const labelStyle = {'Abierto':'state-open','Asignado':'state-assigned','En atención':'state-progress','Atendido':'state-attended','Validado':'state-validated'};
function render() {
  const search = $('#search').value.trim().toLowerCase();
  const filter = $('#filter').value;
  const shown = records.filter(r => (!filter || r.estado===filter) && [r.tienda,r.area,r.descripcion,r.categoria,r.responsable].some(x=>String(x).toLowerCase().includes(search)));
  statTotal.textContent=records.length;
  statOpen.textContent=records.filter(x=> ['Abierto','Asignado','En atención'].includes(x.estado)).length;
  statDone.textContent=records.filter(x=>x.estado==='Validado').length;
  if (shown.length===0) {list.innerHTML='<div class="empty">No hay incidencias para mostrar. Crea una para comenzar.</div>'; return;}
  list.innerHTML=shown.map(row=>`<article class="item"><div class="item-top"><span class="folio">#${escapeHtml(row.id.slice(0,7).toUpperCase())}</span><span class="pill ${labelStyle[row.estado]}">${escapeHtml(row.estado)}</span></div>
  <h3>${escapeHtml(row.categoria)} <small>· ${escapeHtml(row.prioridad)}</small></h3>
  <p>${escapeHtml(row.descripcion)}</p><div class="meta">${escapeHtml(row.tienda)} · ${escapeHtml(row.area)} · Responsable: ${escapeHtml(row.responsable||'Sin asignar')}</div>
  <div class="actions"><button class="small" data-edit="${escapeHtml(row.id)}">Editar y dar seguimiento</button><button class="small danger" data-remove="${escapeHtml(row.id)}">Eliminar</button></div></article>`).join('');
}
async function refresh(){records=await store.list(); render();}
function openForm(id=null){
  editing=id; form.reset();
  $('#modal-title').textContent=id?'Editar incidencia':'Registrar incidencia';
  $('#estado').value='Abierto';$('#prioridad').value='Media';
  if(id){const row=records.find(x=>x.id===id); if(!row)return; for(const field of ['tienda','area','categoria','descripcion','prioridad','responsable','estado']) form.elements[field].value=row[field];}
  modal.hidden=false;$('#tienda').focus();
}
function closeForm(){modal.hidden=true;editing=null;}
$('#new').addEventListener('click',()=>openForm());
$('#close').addEventListener('click',closeForm);
$('#cancel').addEventListener('click',closeForm);
modal.addEventListener('click',e=>{if(e.target===modal) closeForm();});
$('#search').addEventListener('input',render);
$('#filter').addEventListener('change',render);
list.addEventListener('click', async e=>{
 const edit=e.target.closest('[data-edit]');const remove=e.target.closest('[data-remove]');
 if(edit) return openForm(edit.dataset.edit);
 if(remove && confirm('¿Eliminar esta incidencia? La acción no puede deshacerse.')) {
  try {await store.remove(remove.dataset.remove); await refresh(); setStatus('Incidencia eliminada correctamente.');}catch(err){setStatus(err.message,'error');}
 }
});
form.addEventListener('submit', async e=>{
 e.preventDefault();
 try {const raw=validateIncident(formRecord()); if(editing){await store.update(editing,raw);setStatus('Cambios guardados correctamente.');}else{await store.create(raw);setStatus('Incidencia registrada correctamente.');}
  closeForm();await refresh();}catch(err){setStatus(err.message,'error');}
});
(async()=>{
 try {store = settings.mode==='firebase'?await firebaseAdapter():localAdapter(); await refresh();
  setStatus(settings.mode==='firebase'?'Firebase conectado. Sesión anónima activa.':'Modo local activo: CRUD funcional sin conexión a la nube. Para Firebase, configura firebase-config.js.');
 }catch(err){setStatus(`No se pudo iniciar: ${err.message}`,'error');}
})();
