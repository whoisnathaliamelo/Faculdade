import 'package:flutter/material.dart';

void main() => runApp(MaterialApp(home: Calculadora()));

class Calculadora extends StatefulWidget {
  @override
  _CalculadoraState createState() => _CalculadoraState();
}

class _CalculadoraState extends State<Calculadora> {
  
  TextEditingController controller1 = TextEditingController();
  TextEditingController controller2 = TextEditingController();
  String resultado = "Resultado: ";

  
  void calcular(String operacao) {
    double n1 = double.tryParse(controller1.text) ?? 0;
    double n2 = double.tryParse(controller2.text) ?? 0;
    double res = 0;

    setState(() {
      if (operacao == '+') res = n1 + n2;
      else if (operacao == '-') res = n1 - n2;
      else if (operacao == '*') res = n1 * n2;
      else if (operacao == '/') {
        res = n2 != 0 ? n1 / n2 : 0; 
      }
      resultado = "Resultado: $res";
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Minha Calculadora"),
        backgroundColor: Colors.blueAccent,
      ),
      body: Padding(
        padding: EdgeInsets.all(20),
        child: Column(
          children: [
            
            TextField(
              controller: controller1,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(labelText: "Número 1"),
            ),
            
            TextField(
              controller: controller2,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(labelText: "Número 2"),
            ),
            SizedBox(height: 20),
            
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                ElevatedButton(onPressed: () => calcular('+'), child: Text("+")),
                ElevatedButton(onPressed: () => calcular('-'), child: Text("-")),
                ElevatedButton(onPressed: () => calcular('*'), child: Text("x")),
                ElevatedButton(onPressed: () => calcular('/'), child: Text("/")),
              ],
            ),
            SizedBox(height: 30),
            Text(resultado, style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    );
  }
}