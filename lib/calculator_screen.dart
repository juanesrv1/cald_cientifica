import 'package:flutter/material.dart';
import 'dart:math';
import 'package:math_expressions/math_expressions.dart';

class CalculatorScreen extends StatefulWidget {
  const CalculatorScreen({super.key});

  @override
  State<CalculatorScreen> createState() => _CalculatorScreenState();
}

class _CalculatorScreenState extends State<CalculatorScreen> {
  String display = "0";
  bool isScientific = true;
  bool isRad = true;
  List<String> history = [];
  bool justEvaluated = false;
  double memory = 0;

  double _toRadians(double deg) => deg * pi / 180;

  double factorial(int n) {
    if (n < 0) return double.nan;
    if (n <= 1) return 1;
    return n * factorial(n - 1);
  }

  double sinhCustom(double x) => (exp(x) - exp(-x)) / 2;
  double coshCustom(double x) => (exp(x) + exp(-x)) / 2;
  double tanhCustom(double x) => sinhCustom(x) / coshCustom(x);

  void evaluateExpression() {
    try {
      String expression = display
          .replaceAll("×", "*")
          .replaceAll("÷", "/")
          .replaceAll("π", pi.toString())
          .replaceAll("e", e.toString());

      if (!isRad) {
        expression = expression
            .replaceAllMapped(
              RegExp(r'sin\((.*?)\)'),
              (m) => 'sin((${m[1]})*pi/180)',
            )
            .replaceAllMapped(
              RegExp(r'cos\((.*?)\)'),
              (m) => 'cos((${m[1]})*pi/180)',
            )
            .replaceAllMapped(
              RegExp(r'tan\((.*?)\)'),
              (m) => 'tan((${m[1]})*pi/180)',
            );
      }

      GrammarParser parser = GrammarParser();
      Expression exp = parser.parse(expression);
      ContextModel cm = ContextModel();

      double result = exp.evaluate(EvaluationType.REAL, cm);

      history.insert(0, "$display = $result");

      setState(() {
        display = result.toString();
        justEvaluated = true;
      });
    } catch (e) {
      setState(() {
        display = "Error";
      });
    }
  }

  void calculate(String value) {
    setState(() {
      double num = double.tryParse(display) ?? 0;

      if (justEvaluated) {
        if (RegExp(r'^[0-9.]$').hasMatch(value)) {
          display = value;
          justEvaluated = false;
          return;
        } else {
          justEvaluated = false;
        }
      }

      switch (value) {
        case "DEL":
          if (display.isNotEmpty && display != "0") {
            display = display.substring(0, display.length - 1);
            if (display.isEmpty) {
              display = "0";
            }
          }
          return;

        case "=":
          evaluateExpression();
          return;

        case "C":
          display = "0";
          return;

        case "mc":
          memory = 0;
          return;

        case "m+":
          memory += num;
          return;

        case "m-":
          memory -= num;
          return;

        case "mr":
          display = memory.toString();
          return;

        case "x²":
          display = pow(num, 2).toString();
          return;

        case "x³":
          display = pow(num, 3).toString();
          return;

        case "1/x":
          display = (1 / num).toString();
          return;

        case "√":
          display = sqrt(num).toString();
          return;

        case "³√":
          display = pow(num, 1 / 3).toString();
          return;

        case "ln":
          display = log(num).toString();
          return;

        case "log₁₀":
          display = (log(num) / ln10).toString();
          return;

        case "x!":
          display = factorial(num.toInt()).toString();
          return;

        case "sin":
          display = sin(isRad ? num : _toRadians(num)).toString();
          return;

        case "cos":
          display = cos(isRad ? num : _toRadians(num)).toString();
          return;

        case "tan":
          display = tan(isRad ? num : _toRadians(num)).toString();
          return;

        case "sinh":
          display = sinhCustom(num).toString();
          return;

        case "cosh":
          display = coshCustom(num).toString();
          return;

        case "tanh":
          display = tanhCustom(num).toString();
          return;

        case "π":
          display = pi.toString();
          return;

        case "e":
          display = e.toString();
          return;

        case "Rad":
          isRad = !isRad;
          return;

        case "+/-":
          display = display.startsWith("-")
              ? display.substring(1)
              : "-$display";
          return;
      }

      if (display == "0") {
        display = value;
      } else {
        display += value;
      }
    });
  }

  Widget sciButton(String text) {
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.all(6),
        child: ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF2C2C2E),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(25),
            ),
            padding: const EdgeInsets.symmetric(vertical: 18),
          ),
          onPressed: () => calculate(text),
          child: Text(
            text,
            style: const TextStyle(color: Colors.white, fontSize: 15),
          ),
        ),
      ),
    );
  }

  Widget numberButton(String text, {Color? color}) {
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.all(6),
        child: ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: color ?? const Color(0xFF3A3A3C),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
            padding: const EdgeInsets.symmetric(vertical: 22),
          ),
          onPressed: () => calculate(text),
          child: Text(
            text,
            style: const TextStyle(fontSize: 22, color: Colors.white),
          ),
        ),
      ),
    );
  }

  void openHistory() {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF1C1C1E),
      builder: (_) {
        return ListView(
          padding: const EdgeInsets.all(20),
          children: history
              .map(
                (e) => Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Text(e, style: const TextStyle(color: Colors.white)),
                ),
              )
              .toList(),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1C1C1E),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 15),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  IconButton(
                    icon: const Icon(Icons.swap_horiz, color: Colors.white),
                    onPressed: () {
                      setState(() {
                        isScientific = !isScientific;
                      });
                    },
                  ),
                  IconButton(
                    icon: const Icon(Icons.history, color: Colors.white),
                    onPressed: openHistory,
                  ),
                ],
              ),
            ),

            const Spacer(),

            Padding(
              padding: const EdgeInsets.all(20),
              child: Align(
                alignment: Alignment.centerRight,
                child: Text(
                  display,
                  style: const TextStyle(color: Colors.white, fontSize: 48),
                ),
              ),
            ),

            if (isScientific) ...[
              Row(
                children: [
                  sciButton("("),
                  sciButton(")"),
                  sciButton("mc"),
                  sciButton("m+"),
                  sciButton("m-"),
                  sciButton("mr"),
                ],
              ),
              Row(
                children: [
                  sciButton("x²"),
                  sciButton("x³"),
                  sciButton("1/x"),
                  sciButton("√"),
                  sciButton("³√"),
                  sciButton("x!"),
                ],
              ),
              Row(
                children: [
                  sciButton("sin"),
                  sciButton("cos"),
                  sciButton("tan"),
                  sciButton("sinh"),
                  sciButton("cosh"),
                  sciButton("tanh"),
                ],
              ),
              Row(
                children: [
                  sciButton("ln"),
                  sciButton("log₁₀"),
                  sciButton("π"),
                  sciButton("e"),
                  sciButton(isRad ? "Rad" : "Deg"),
                ],
              ),
            ],

            Row(
              children: [
                numberButton("C", color: Colors.grey),
                numberButton("DEL", color: Colors.grey),
                numberButton("%", color: Colors.grey),
                numberButton("÷", color: Colors.orange),
              ],
            ),
            Row(
              children: [
                numberButton("7"),
                numberButton("8"),
                numberButton("9"),
                numberButton("×", color: Colors.orange),
              ],
            ),
            Row(
              children: [
                numberButton("4"),
                numberButton("5"),
                numberButton("6"),
                numberButton("-", color: Colors.orange),
              ],
            ),
            Row(
              children: [
                numberButton("1"),
                numberButton("2"),
                numberButton("3"),
                numberButton("+", color: Colors.orange),
              ],
            ),
            Row(
              children: [
                numberButton("+/-"),
                numberButton("0"),
                numberButton("."),
                numberButton("=", color: Colors.orange),
              ],
            ),
            const SizedBox(height: 15),
          ],
        ),
      ),
    );
  }
}
