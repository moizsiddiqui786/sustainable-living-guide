import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class CarbonFootprintScreen extends StatefulWidget {
  const CarbonFootprintScreen({super.key});

  @override
  State<CarbonFootprintScreen> createState() => _CarbonFootprintScreenState();
}

class _CarbonFootprintScreenState extends State<CarbonFootprintScreen> {
  final transportController = TextEditingController();
  final energyController = TextEditingController();
  final foodController = TextEditingController();

  double transportCO2 = 0;
  double energyCO2 = 0;
  double foodCO2 = 0;
  double totalFootprint = 0;

  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  String get userId => _auth.currentUser!.uid;

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  void _loadUserData() async {
    final doc = await _firestore.collection('carbon_footprints').doc(userId).get();
    if (doc.exists) {
      final data = doc.data()!;
      setState(() {
        transportCO2 = (data['transportCO2'] ?? 0).toDouble();
        energyCO2 = (data['energyCO2'] ?? 0).toDouble();
        foodCO2 = (data['foodCO2'] ?? 0).toDouble();
        totalFootprint = (data['totalFootprint'] ?? 0).toDouble();

        transportController.text = (data['transport'] ?? '').toString();
        energyController.text = (data['energy'] ?? '').toString();
        foodController.text = (data['food'] ?? '').toString();
      });
    }
  }

  void _calculateFootprint() {
    final transport = double.tryParse(transportController.text) ?? 0;
    final energy = double.tryParse(energyController.text) ?? 0;
    final food = double.tryParse(foodController.text) ?? 0;

    setState(() {
      transportCO2 = transport * 0.12;
      energyCO2 = energy * 0.85;
      foodCO2 = food * 2.5;
      totalFootprint = transportCO2 + energyCO2 + foodCO2;
    });

    // Calculate progress percentage (0.0 - 1.0)
    final carbonProgress = (1 - (totalFootprint / 50)).clamp(0.0, 1.0);

    // Save to Firestore including carbonProgress
    _firestore.collection('carbon_footprints').doc(userId).set({
      'transport': transport,
      'energy': energy,
      'food': food,
      'transportCO2': transportCO2,
      'energyCO2': energyCO2,
      'foodCO2': foodCO2,
      'totalFootprint': totalFootprint,
      'carbonProgress': carbonProgress, // new field added here
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  @override
  void dispose() {
    transportController.dispose();
    energyController.dispose();
    foodController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFEFFAE6),
      appBar: AppBar(
        title: const Text("🌍 Carbon Footprint Tracker"),
        backgroundColor: Colors.green.shade700,
        centerTitle: true,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Card(
              color: Colors.green.shade50,
              elevation: 3,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              child: ListTile(
                leading: const Icon(Icons.eco, color: Colors.green, size: 36),
                title: const Text("Today's CO₂", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                subtitle: Text(
                  "${totalFootprint.toStringAsFixed(2)} kg",
                  style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.black87),
                ),
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              "🔥 Enter Your Daily Data",
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.redAccent,
              ),
            ),
            const SizedBox(height: 10),
            _buildInputField("Distance traveled by car", "km", transportController, Icons.directions_car),
            _buildInputField("Electricity used", "kWh", energyController, Icons.flash_on),
            _buildInputField("Meals with meat consumed", "meals", foodController, Icons.restaurant),
            const SizedBox(height: 20),
            Center(
              child: ElevatedButton.icon(
                onPressed: _calculateFootprint,
                icon: const Icon(Icons.calculate),
                label: const Text("Calculate Footprint"),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green.shade700,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 30),
            if (totalFootprint > 0)
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "📊 Your CO₂ Footprint Breakdown",
                    style: TextStyle(
                        fontSize: 18, fontWeight: FontWeight.bold, color: Colors.green),
                  ),
                  const SizedBox(height: 12),
                  _buildPieChart(),
                ],
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildInputField(
      String label, String unit, TextEditingController controller, IconData icon) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6.0),
      child: TextField(
        controller: controller,
        keyboardType: TextInputType.number,
        decoration: InputDecoration(
          prefixIcon: Icon(icon, color: Colors.green.shade700),
          labelText: "$label ($unit)",
          filled: true,
          fillColor: Colors.green.shade50,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none,
          ),
        ),
      ),
    );
  }

  Widget _buildPieChart() {
    final sections = [
      PieChartSectionData(
        color: Colors.green,
        value: transportCO2,
        title: 'Transport',
        radius: 50,
        titleStyle: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12),
      ),
      PieChartSectionData(
        color: Colors.orange,
        value: energyCO2,
        title: 'Energy',
        radius: 50,
        titleStyle: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12),
      ),
      PieChartSectionData(
        color: Colors.redAccent,
        value: foodCO2,
        title: 'Food',
        radius: 50,
        titleStyle: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12),
      ),
    ];

    return Container(
      height: 250,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.shade300,
            blurRadius: 6,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: PieChart(
        PieChartData(
          sections: sections,
          centerSpaceRadius: 40,
          sectionsSpace: 2,
        ),
      ),
    );
  }
}
