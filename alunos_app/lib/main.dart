// Importações necessárias para o app funcionar
import 'package:flutter/material.dart';                  // Interface visual (botões, telas, etc.)
import 'package:shared_preferences/shared_preferences.dart'; // Salvar dados no dispositivo
import 'dart:convert';                                   // Converter objetos para/de JSON (texto)

// ─── PONTO DE ENTRADA DO APP ───────────────────────────────────────────────
void main() {
  // Inicia o app Flutter e abre a tela ListaPage como tela principal
  runApp(
    MaterialApp(
      debugShowCheckedModeBanner: false, // Remove a faixa vermelha de "debug"
      home: ListaPage(),
    ),
  );
}

// ─── MODELO DE DADOS ───────────────────────────────────────────────────────
// Representa um aluno com seus dados
class Aluno {
  String nome;
  String matricula;
  String curso;
  String semestre;
  String email;

  // Construtor: cria um Aluno passando todos os campos
  Aluno(this.nome, this.matricula, this.curso, this.semestre, this.email);

  // Converte o Aluno para um Map (dicionário), usado para salvar como JSON
  Map<String, dynamic> toJson() {
    return {
      'nome': nome,
      'matricula': matricula,
      'curso': curso,
      'semestre': semestre,
      'email': email,
    };
  }

  // Cria um Aluno a partir de um Map (dicionário), usado ao ler o JSON salvo
  factory Aluno.fromJson(Map m) {
    return Aluno(
      m['nome'],
      m['matricula'],
      m['curso'],
      m['semestre'],
      m['email'],
    );
  }
}

// ─── FUNÇÕES DE PERSISTÊNCIA ───────────────────────────────────────────────

// Salva a lista de alunos no dispositivo (converte para JSON e guarda)
Future<void> salvar(List<Aluno> alunos) async {
  // Pega o objeto que acessa o armazenamento local
  final prefs = await SharedPreferences.getInstance();

  // Converte cada aluno para Map, depois para texto JSON
  final listaComoJson = alunos.map((aluno) => aluno.toJson()).toList();
  final textoJson = jsonEncode(listaComoJson);

  // Salva o texto JSON com a chave 'alunos'
  prefs.setString('alunos', textoJson);
}

// Carrega a lista de alunos do dispositivo (lê o JSON e converte de volta)
Future<List<Aluno>> carregar() async {
  // Pega o objeto que acessa o armazenamento local
  final prefs = await SharedPreferences.getInstance();

  // Tenta ler o texto JSON salvo com a chave 'alunos'
  final textoJson = prefs.getString('alunos');

  // Se não encontrou nada salvo, retorna lista vazia
  if (textoJson == null) {
    return [];
  }

  // Converte o texto JSON de volta para lista de Alunos
  final listaDeMapas = jsonDecode(textoJson) as List;
  return listaDeMapas.map((mapa) => Aluno.fromJson(mapa)).toList();
}

// ─── TELA PRINCIPAL (lista de alunos) ─────────────────────────────────────
class ListaPage extends StatefulWidget {
  @override
  State<ListaPage> createState() => _ListaState();
}

class _ListaState extends State<ListaPage> {
  // Lista de alunos que aparece na tela
  List<Aluno> alunos = [];

  @override
  void initState() {
    super.initState();
    // Ao abrir o app, carrega os alunos salvos e atualiza a tela
    carregar().then((listaCarregada) {
      setState(() {
        alunos = listaCarregada;
      });
    });
  }

  // Abre a tela de formulário para criar ou editar um aluno
  // 'a' = aluno existente (null se for novo), 'i' = índice na lista
  void abrirFormulario({Aluno? a, int? i}) async {
    // Navega para FormPage e espera o resultado (aluno salvo ou null)
    final alunoRetornado = await Navigator.push<Aluno>(
      context,
      MaterialPageRoute(builder: (_) => FormPage(a)),
    );

    // Se o usuário salvou (não cancelou), atualiza a lista e salva no dispositivo
    if (alunoRetornado != null) {
      setState(() {
        if (i != null) {
          alunos[i] = alunoRetornado; // Edição: substitui o aluno existente
        } else {
          alunos.add(alunoRetornado); // Criação: adiciona novo aluno
        }
      });
      salvar(alunos); // Persiste a lista atualizada
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // Barra superior com o título
      appBar: AppBar(
        title: Text('Alunos'),
      ),

      // Lista de alunos cadastrados
      body: ListView.builder(
        itemCount: alunos.length,
        itemBuilder: (ctx, i) {
          return ListTile(
            title: Text(alunos[i].nome),
            subtitle: Text('${alunos[i].curso} • ${alunos[i].semestre}º semestre'),

            // Toque no item: abre formulário para editar
            onTap: () => abrirFormulario(a: alunos[i], i: i),

            // Botão de lixeira para deletar o aluno
            trailing: IconButton(
              icon: Icon(Icons.delete, color: Colors.red),
              onPressed: () {
                setState(() {
                  alunos.removeAt(i); // Remove da lista em memória
                });
                salvar(alunos); // Salva a lista sem o aluno deletado
              },
            ),
          );
        },
      ),

      // Botão "+" no canto inferior direito para adicionar novo aluno
      floatingActionButton: FloatingActionButton(
        onPressed: () => abrirFormulario(),
        child: Icon(Icons.add),
      ),
    );
  }
}

// ─── TELA DE FORMULÁRIO (criar / editar aluno) ────────────────────────────
class FormPage extends StatefulWidget {
  final Aluno? aluno; // null = novo aluno, preenchido = editar existente

  FormPage(this.aluno);

  @override
  State<FormPage> createState() => _FormState();
}

class _FormState extends State<FormPage> {
  // Rótulos dos campos do formulário
  final List<String> labels = ['Nome', 'Matrícula', 'Curso', 'Semestre', 'E-mail'];

  // Controladores de texto para cada campo (permitem ler e pré-preencher)
  late List<TextEditingController> controladores;

  @override
  void initState() {
    super.initState();
    final a = widget.aluno;

    // Se for edição, pré-preenche os campos com os dados do aluno
    // Se for criação, deixa os campos vazios
    controladores = [
      TextEditingController(text: a?.nome ?? ''),
      TextEditingController(text: a?.matricula ?? ''),
      TextEditingController(text: a?.curso ?? ''),
      TextEditingController(text: a?.semestre ?? ''),
      TextEditingController(text: a?.email ?? ''),
    ];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // Título muda conforme é criação ou edição
      appBar: AppBar(
        title: Text(widget.aluno != null ? 'Editar Aluno' : 'Novo Aluno'),
      ),

      body: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          children: [
            // Gera os 5 campos de texto dinamicamente
            ...List.generate(5, (i) {
              return Padding(
                padding: EdgeInsets.only(bottom: 12),
                child: TextField(
                  controller: controladores[i],
                  decoration: InputDecoration(
                    labelText: labels[i],
                    border: OutlineInputBorder(),
                  ),
                ),
              );
            }),

            // Botão Salvar: cria o Aluno com os dados digitados e volta para a tela anterior
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  final novoAluno = Aluno(
                    controladores[0].text, // nome
                    controladores[1].text, // matrícula
                    controladores[2].text, // curso
                    controladores[3].text, // semestre
                    controladores[4].text, // email
                  );
                  Navigator.pop(context, novoAluno); // Retorna o aluno para ListaPage
                },
                child: Text('Salvar'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
