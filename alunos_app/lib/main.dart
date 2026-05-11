import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

void main() =>
    runApp(MaterialApp(debugShowCheckedModeBanner: false, home: ListaPage()));

class Aluno {
  String nome, matricula, curso, semestre, email;
  Aluno(this.nome, this.matricula, this.curso, this.semestre, this.email);

  Map<String, dynamic> toJson() => {
    'nome': nome,
    'matricula': matricula,
    'curso': curso,
    'semestre': semestre,
    'email': email,
  };

  factory Aluno.fromJson(Map m) =>
      Aluno(m['nome'], m['matricula'], m['curso'], m['semestre'], m['email']);
}

Future<void> salvar(List<Aluno> alunos) async {
  final prefs = await SharedPreferences.getInstance();
  prefs.setString('alunos', jsonEncode(alunos.map((a) => a.toJson()).toList()));
}

Future<List<Aluno>> carregar() async {
  final prefs = await SharedPreferences.getInstance();
  final texto = prefs.getString('alunos');
  if (texto == null) return [];
  return (jsonDecode(texto) as List).map((m) => Aluno.fromJson(m)).toList();
}

class ListaPage extends StatefulWidget {
  @override
  State<ListaPage> createState() => _ListaState();
}

class _ListaState extends State<ListaPage> {
  List<Aluno> alunos = [];

  @override
  void initState() {
    super.initState();
    carregar().then((lista) => setState(() => alunos = lista));
  }

  void abrirFormulario({Aluno? a, int? i}) async {
    final retorno = await Navigator.push<Aluno>(
      context,
      MaterialPageRoute(builder: (_) => FormPage(a)),
    );
    if (retorno != null) {
      setState(() => i != null ? alunos[i] = retorno : alunos.add(retorno));
      salvar(alunos);
    }
  }

  void deletar(int i) => setState(() {
    alunos.removeAt(i);
    salvar(alunos);
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Alunos')),
      body: ListView.builder(
        itemCount: alunos.length,
        itemBuilder: (ctx, i) => ListTile(
          title: Text(alunos[i].nome),
          subtitle: Text(
            '${alunos[i].curso} • ${alunos[i].semestre}º semestre',
          ),
          onTap: () => abrirFormulario(a: alunos[i], i: i),
          trailing: IconButton(
            icon: Icon(Icons.delete, color: Colors.red),
            onPressed: () => deletar(i),
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => abrirFormulario(),
        child: Icon(Icons.add),
      ),
    );
  }
}

class FormPage extends StatefulWidget {
  final Aluno? aluno;
  FormPage(this.aluno);
  @override
  State<FormPage> createState() => _FormState();
}

class _FormState extends State<FormPage> {
  final labels = ['Nome', 'Matrícula', 'Curso', 'Semestre', 'E-mail'];
  late List<TextEditingController> ctrl;

  @override
  void initState() {
    super.initState();
    final a = widget.aluno;
    ctrl = [
      a?.nome,
      a?.matricula,
      a?.curso,
      a?.semestre,
      a?.email,
    ].map((v) => TextEditingController(text: v ?? '')).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.aluno != null ? 'Editar Aluno' : 'Novo Aluno'),
      ),
      body: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          children: [
            ...List.generate(
              5,
              (i) => Padding(
                padding: EdgeInsets.only(bottom: 12),
                child: TextField(
                  controller: ctrl[i],
                  decoration: InputDecoration(
                    labelText: labels[i],
                    border: OutlineInputBorder(),
                  ),
                ),
              ),
            ),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => Navigator.pop(
                  context,
                  Aluno(
                    ctrl[0].text,
                    ctrl[1].text,
                    ctrl[2].text,
                    ctrl[3].text,
                    ctrl[4].text,
                  ),
                ),
                child: Text('Salvar'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
