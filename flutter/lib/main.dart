import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'firebase_options.dart'; // Lo genera flutterfire configure
import 'incident_model.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  await FirebaseAuth.instance.signInAnonymously();
  runApp(const PulsoTiendaApp());
}

class PulsoTiendaApp extends StatelessWidget {
  const PulsoTiendaApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Pulso Tienda',
      theme: ThemeData(useMaterial3: true, colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF087E91))),
      home: const IncidentHome(),
    );
  }
}

class IncidentHome extends StatefulWidget {
  const IncidentHome({super.key});
  @override
  State<IncidentHome> createState() => _IncidentHomeState();
}

class _IncidentHomeState extends State<IncidentHome> {
  String filter = 'Todos';
  String search = '';

  CollectionReference<Map<String, dynamic>> get collection => FirebaseFirestore.instance
      .collection('usuarios').doc(FirebaseAuth.instance.currentUser!.uid).collection('incidencias');

  Future<void> showEditor({Incident? original}) async {
    await showModalBottomSheet<void>(
      context: context, isScrollControlled: true, showDragHandle: true,
      builder: (context) => IncidentEditor(collection: collection, original: original),
    );
  }

  Future<void> deleteIncident(Incident incident) async {
    final confirmation = await showDialog<bool>(context: context, builder: (context) => AlertDialog(
      title: const Text('Eliminar incidencia'),
      content: Text('¿Quieres eliminar el folio ${incident.id.substring(0, incident.id.length < 7 ? incident.id.length : 7)}?'),
      actions: [TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancelar')),
        FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('Eliminar'))],
    ));
    if (confirmation != true) return;
    try {
      await collection.doc(incident.id).delete();
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Incidencia eliminada.')));
    } on FirebaseException catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: ${e.message ?? e.code}')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Pulso Tienda'), backgroundColor: const Color(0xFFE2F3F5)),
      floatingActionButton: FloatingActionButton.extended(onPressed: () => showEditor(),
        label: const Text('Nueva incidencia'), icon: const Icon(Icons.add)),
      body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: collection.snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) return Center(child: Text('No fue posible consultar incidencias: ${snapshot.error}'));
          if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
          final all = snapshot.data!.docs.map((doc) => Incident.fromMap(doc.id, doc.data())).toList()
            ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
          final filtered = all.where((x) => (filter == 'Todos' || x.estado == filter)
              && ('${x.tienda} ${x.area} ${x.descripcion} ${x.categoria} ${x.responsable}'
                  .toLowerCase().contains(search.toLowerCase()))).toList();
          final pending = all.where((x) => ['Abierto', 'Asignado', 'En atención'].contains(x.estado)).length;
          final validated = all.where((x) => x.estado == 'Validado').length;
          return ListView(padding: const EdgeInsets.fromLTRB(16, 18, 16, 100), children: [
            const Text('Seguimiento operativo', style: TextStyle(fontSize: 23, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            Row(children: [Expanded(child: _Stat('Total', '${all.length}')),
              const SizedBox(width: 9), Expanded(child: _Stat('Pendientes', '$pending')),
              const SizedBox(width: 9), Expanded(child: _Stat('Validados', '$validated'))]),
            const SizedBox(height: 20),
            TextField(decoration: const InputDecoration(border: OutlineInputBorder(), prefixIcon: Icon(Icons.search),
              hintText: 'Buscar incidencias'), onChanged: (v) => setState(() => search = v)),
            const SizedBox(height: 10),
            DropdownButtonFormField<String>(value: filter, decoration: const InputDecoration(border: OutlineInputBorder(), labelText: 'Estado'),
              items: ['Todos', ...Incident.states].map((v) => DropdownMenuItem(value: v, child: Text(v))).toList(),
              onChanged: (v) => setState(() => filter = v ?? 'Todos')),
            const SizedBox(height: 15),
            if (filtered.isEmpty) const Padding(padding: EdgeInsets.all(32), child: Center(child: Text('No hay incidencias para mostrar.'))),
            for (final x in filtered) Card(child: Padding(padding: const EdgeInsets.all(13), child: Column(
              crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                  Text('Folio: ${x.id.substring(0, x.id.length < 7 ? x.id.length : 7).toUpperCase()}',
                    style: const TextStyle(color: Color(0xFF087E91), fontWeight: FontWeight.bold)),
                  Chip(label: Text(x.estado)),
                ]),
                Text('${x.categoria} · ${x.prioridad}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                const SizedBox(height: 7), Text(x.descripcion),
                const SizedBox(height: 8), Text('${x.tienda} / ${x.area}', style: const TextStyle(color: Colors.blueGrey)),
                Text('Responsable: ${x.responsable.isEmpty ? 'Sin asignar' : x.responsable}',
                  style: const TextStyle(color: Colors.blueGrey)),
                Row(children: [TextButton.icon(onPressed: () => showEditor(original: x),
                    icon: const Icon(Icons.edit_outlined), label: const Text('Editar')),
                  TextButton.icon(onPressed: () => deleteIncident(x),
                    icon: const Icon(Icons.delete_outline), label: const Text('Eliminar'))]),
              ],
            ))),
          ]);
        },
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  final String label;
  final String value;
  const _Stat(this.label, this.value);
  @override
  Widget build(BuildContext context) => Card(child: Padding(
    padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
    child: Column(children: [Text(label, style: const TextStyle(fontSize: 11)),
      const SizedBox(height: 5), Text(value, style: const TextStyle(fontSize: 27, fontWeight: FontWeight.w800))]),
  ));
}

class IncidentEditor extends StatefulWidget {
  final CollectionReference<Map<String, dynamic>> collection;
  final Incident? original;
  const IncidentEditor({super.key, required this.collection, this.original});
  @override
  State<IncidentEditor> createState() => _IncidentEditorState();
}

class _IncidentEditorState extends State<IncidentEditor> {
  final key = GlobalKey<FormState>();
  late final tienda = TextEditingController(text: widget.original?.tienda ?? '');
  late final area = TextEditingController(text: widget.original?.area ?? '');
  late final categoria = TextEditingController(text: widget.original?.categoria ?? '');
  late final descripcion = TextEditingController(text: widget.original?.descripcion ?? '');
  late final responsable = TextEditingController(text: widget.original?.responsable ?? '');
  late String prioridad = widget.original?.prioridad ?? 'Media';
  late String estado = widget.original?.estado ?? 'Abierto';
  bool saving = false;

  @override
  void dispose() {
    tienda.dispose(); area.dispose(); categoria.dispose(); descripcion.dispose(); responsable.dispose();
    super.dispose();
  }

  Future<void> save() async {
    if (!key.currentState!.validate() || saving) return;
    final error = Incident.check(tienda: tienda.text, area: area.text, categoria: categoria.text,
      descripcion: descripcion.text, prioridad: prioridad, responsable: responsable.text, estado: estado);
    if (error != null) { ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(error))); return; }
    setState(() => saving = true);
    final values = Incident.fields(tienda: tienda.text, area: area.text, categoria: categoria.text,
      descripcion: descripcion.text, prioridad: prioridad, responsable: responsable.text, estado: estado);
    final now = DateTime.now().toUtc().toIso8601String();
    try {
      if (widget.original == null) {
        await widget.collection.add({...values, 'createdAt': now, 'updatedAt': now});
      } else {
        await widget.collection.doc(widget.original!.id).update({...values, 'updatedAt': now});
      }
      if (mounted) Navigator.pop(context);
    } on FirebaseException catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.message ?? e.code)));
    } finally { if (mounted) setState(() => saving = false); }
  }

  Widget textInput(TextEditingController controller, String label, {int min=2, int max=80, int lines=1}) =>
      Padding(padding: const EdgeInsets.only(bottom: 12), child: TextFormField(
        controller: controller, maxLines: lines, maxLength: max,
        decoration: InputDecoration(labelText: label, border: const OutlineInputBorder(), counterText: ''),
        validator: (text) => (text ?? '').trim().length < min ? 'Ingresa al menos $min caracteres.' : null,
      ));

  @override
  Widget build(BuildContext context) => SafeArea(child: Padding(
    padding: EdgeInsets.fromLTRB(20, 12, 20, MediaQuery.viewInsetsOf(context).bottom + 14),
    child: SingleChildScrollView(child: Form(key: key, child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch, mainAxisSize: MainAxisSize.min, children: [
        Text(widget.original == null ? 'Nueva incidencia' : 'Editar incidencia', style: Theme.of(context).textTheme.headlineSmall),
        const SizedBox(height: 18),
        textInput(tienda, 'Tienda'), textInput(area, 'Área'), textInput(categoria, 'Categoría', max: 60),
        textInput(descripcion, 'Descripción', min: 10, max: 500, lines: 3),
        textInput(responsable, 'Responsable', min: 0),
        DropdownButtonFormField<String>(value: prioridad, decoration: const InputDecoration(labelText: 'Prioridad'),
          items: Incident.priorities.map((v)=>DropdownMenuItem(value:v,child:Text(v))).toList(),
          onChanged: (v)=>setState(()=>prioridad=v ?? prioridad)),
        DropdownButtonFormField<String>(value: estado, decoration: const InputDecoration(labelText: 'Estado'),
          items: Incident.states.map((v)=>DropdownMenuItem(value:v,child:Text(v))).toList(),
          onChanged: (v)=>setState(()=>estado=v ?? estado)),
        const SizedBox(height: 16),
        FilledButton(onPressed: saving ? null : save,
          child: Text(saving ? 'Guardando…' : 'Guardar incidencia')),
      ],
    ))),
  ));
}
