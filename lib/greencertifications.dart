import 'package:flutter/material.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class GreenCertificationsScreen extends StatefulWidget {
  const GreenCertificationsScreen({super.key});

  @override
  State<GreenCertificationsScreen> createState() =>
      _GreenCertificationsScreenState();
}

class _GreenCertificationsScreenState
    extends State<GreenCertificationsScreen> {
  final nameController = TextEditingController();
  bool showCertificate = false;
  String userName = "";
  bool canGenerate = false;

  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  @override
  void initState() {
    super.initState();
    _checkUserProgress();
  }

  Future<void> _checkUserProgress() async {
    final userId = _auth.currentUser?.uid;
    if (userId == null) return;

    final doc =
        await _firestore.collection("user_progress").doc(userId).get();
    if (doc.exists) {
      final overallProgress = (doc.data()?['overallProgress'] ?? 0).toDouble();
      if (overallProgress >= 0.7) {
        setState(() {
          canGenerate = true;
        });
      } else {
        setState(() {
          canGenerate = false;
        });
      }
    }
  }

  void _generateCertificate() {
    if (!canGenerate) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text(
                "You need at least 70% overall progress to generate a certificate.")),
      );
      return;
    }

    if (nameController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please enter your name.")),
      );
      return;
    }

    setState(() {
      userName = nameController.text.trim();
      showCertificate = true;
    });
  }

  Future<void> _downloadCertificate() async {
    final pdf = pw.Document();

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        build: (pw.Context context) {
          return pw.Container(
            decoration: pw.BoxDecoration(
              border: pw.Border.all(color: PdfColors.green900, width: 8),
            ),
            padding: const pw.EdgeInsets.all(32),
            child: pw.Column(
              mainAxisAlignment: pw.MainAxisAlignment.center,
              crossAxisAlignment: pw.CrossAxisAlignment.center,
              children: [
                pw.SizedBox(height: 20),
                pw.Icon(
                  pw.IconData(0xe332),
                  size: 60,
                  color: PdfColors.green600,
                ),
                pw.SizedBox(height: 20),
                pw.Text(
                  'Certificate of Environmental Excellence',
                  textAlign: pw.TextAlign.center,
                  style: pw.TextStyle(
                    fontSize: 26,
                    fontWeight: pw.FontWeight.bold,
                    color: PdfColors.green900,
                  ),
                ),
                pw.SizedBox(height: 25),
                pw.Text(
                  'This certificate is proudly presented to',
                  textAlign: pw.TextAlign.center,
                  style: pw.TextStyle(
                    fontSize: 16,
                    color: PdfColors.black,
                  ),
                ),
                pw.SizedBox(height: 12),
                pw.Text(
                  userName,
                  textAlign: pw.TextAlign.center,
                  style: pw.TextStyle(
                    fontSize: 32,
                    fontWeight: pw.FontWeight.bold,
                    color: PdfColors.black,
                  ),
                ),
                pw.SizedBox(height: 12),
                pw.Text(
                  'for outstanding contribution towards promoting sustainability\nand eco-friendly practices.',
                  textAlign: pw.TextAlign.center,
                  style: pw.TextStyle(
                    fontSize: 14,
                    color: PdfColors.grey800,
                  ),
                ),
                pw.SizedBox(height: 40),
                pw.Text(
                  '🌿 Green Champion Award 🌿',
                  style: pw.TextStyle(
                    fontSize: 16,
                    fontWeight: pw.FontWeight.bold,
                    color: PdfColors.green700,
                  ),
                ),
                pw.Spacer(),
                pw.SizedBox(height: 40),
                pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  children: [
                    pw.Column(
                      children: [
                        pw.Container(
                            width: 120, height: 1, color: PdfColors.grey600),
                        pw.SizedBox(height: 4),
                        pw.Text('Authorized Signature',
                            style: const pw.TextStyle(fontSize: 12)),
                      ],
                    ),
                    pw.Text(
                      'Date: ${DateTime.now().day}-${DateTime.now().month}-${DateTime.now().year}',
                      style: const pw.TextStyle(fontSize: 12, color: PdfColors.grey700),
                    ),
                  ],
                ),
                pw.SizedBox(height: 10),
                pw.Text(
                  'Green Earth Organization',
                  style: pw.TextStyle(
                      fontSize: 14,
                      fontWeight: pw.FontWeight.bold,
                      color: PdfColors.green900),
                ),
              ],
            ),
          );
        },
      ),
    );

    await Printing.layoutPdf(
      onLayout: (PdfPageFormat format) async => pdf.save(),
      name: "Green_Certificate_${userName.replaceAll(' ', '_')}.pdf",
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFEFFAE6),
      appBar: AppBar(
        title: const Text("🏆 Green Certificate Generator"),
        backgroundColor: Colors.green.shade700,
        centerTitle: true,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            const Text(
              "Enter your name to generate a personalized Green Certificate",
              style: TextStyle(
                fontSize: 16,
                color: Colors.green,
                fontWeight: FontWeight.w600,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),

            TextField(
              controller: nameController,
              decoration: InputDecoration(
                prefixIcon: Icon(Icons.person, color: Colors.green.shade700),
                labelText: "Your Name",
                filled: true,
                fillColor: Colors.green.shade50,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
              ),
            ),

            const SizedBox(height: 20),

            ElevatedButton.icon(
              onPressed: _generateCertificate,
              icon: const Icon(Icons.emoji_events),
              label: const Text("Generate Certificate"),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green.shade700,
                foregroundColor: Colors.white,
                padding:
                    const EdgeInsets.symmetric(horizontal: 40, vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),

            const SizedBox(height: 40),

            if (showCertificate) _buildCertificateCard(),
          ],
        ),
      ),
    );
  }

  Widget _buildCertificateCard() {
    return Card(
      color: Colors.white,
      elevation: 8,
      shape: RoundedRectangleBorder(
        side: const BorderSide(color: Colors.green, width: 3),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          children: [
            const Icon(Icons.eco, size: 60, color: Colors.green),
            const SizedBox(height: 10),
            const Text(
              "Certificate of Environmental Excellence",
              textAlign: TextAlign.center,
              style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: Colors.green),
            ),
            const SizedBox(height: 20),
            const Text(
              "This certificate is proudly presented to",
              style: TextStyle(fontSize: 16, color: Colors.black54),
            ),
            const SizedBox(height: 10),
            Text(
              userName,
              style: const TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.bold,
                color: Colors.black,
              ),
            ),
            const SizedBox(height: 10),
            const Text(
              "for promoting sustainability and eco-friendly practices\nas a true Green Champion 🌿",
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 16, color: Colors.black54),
            ),
            const SizedBox(height: 30),
            const Divider(thickness: 1, color: Colors.grey),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Column(
                  children: [
                    Text(
                      "___________________",
                      style: TextStyle(color: Colors.black54),
                    ),
                    Text("Authorized Signature",
                        style: TextStyle(fontSize: 12, color: Colors.black54)),
                  ],
                ),
                Text(
                  "Date: ${DateTime.now().day}-${DateTime.now().month}-${DateTime.now().year}",
                  style: const TextStyle(fontSize: 12, color: Colors.grey),
                ),
              ],
            ),
            const SizedBox(height: 10),
            const Text(
              "Green Earth Organization",
              style: TextStyle(
                color: Colors.green,
                fontWeight: FontWeight.bold,
                fontSize: 14,
              ),
            ),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: _downloadCertificate,
              icon: const Icon(Icons.picture_as_pdf),
              label: const Text("Download PDF"),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green.shade700,
                foregroundColor: Colors.white,
                padding:
                    const EdgeInsets.symmetric(horizontal: 30, vertical: 14),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
