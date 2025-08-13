import 'package:flutter/material.dart';
import 'package:tflite_flutter/tflite_flutter.dart';
import 'dart:typed_data';

void main() => runApp(MyApp());

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flutter TFLite Demo',
      theme: ThemeData(
        primarySwatch: Colors.blue,
      ),
      home: MyHomePage(),
    );
  }
}

class MyHomePage extends StatefulWidget {
  @override
  _MyHomePageState createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  final TextEditingController _controller = TextEditingController();
  double? _inputValue;
  double? _predictedValue;

  Interpreter? _interpreter;

  @override
  void initState() {
    super.initState();
    loadModel();
  }

  Future<void> loadModel() async {
    try {
      print("Attempting to load model...");
      _interpreter = await Interpreter.fromAsset('assets/salary_predictor.tflite');
      print("Model loaded successfully");
    } catch (e) {
      print("Error loading model: $e");
    }
  }

  Future<void> predict() async {
    try {
      if (_interpreter == null) {
        print("Interpreter not initialized");
        return;
      }

      if (_inputValue == null) {
        print("Invalid input value");
        return;
      }

      // Convert input to float32 list
      var input = Float32List.fromList([_inputValue!]);

      // Prepare output buffer with shape [1, 1]
      var output = List.filled(1, 0.0).map((e) => List.filled(1, 0.0)).toList();

      // Run inference
      _interpreter!.run(input, output);

      // Set the predicted value
      setState(() {
        _predictedValue = output[0][0]; // Access the predicted value
      });

      print("Predicted Value: $_predictedValue");
    } catch (e) {
      print("Error during prediction: $e");
    }
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Flutter TFLite Demo'),
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              TextField(
                controller: _controller,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  border: OutlineInputBorder(),
                  labelText: 'Enter Input Value',
                ),
                onChanged: (value) {
                  setState(() {
                    _inputValue = double.tryParse(value);
                  });
                },
              ),
              SizedBox(height: 20),
              ElevatedButton(
                onPressed: () {
                  predict();
                },
                child: Text('Predict'),
              ),
              SizedBox(height: 20),
              _predictedValue == null
                  ? Text('Predicting...')
                  : Text('Predicted Value: $_predictedValue'),
            ],
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    _interpreter?.close();
    super.dispose();
  }
}
