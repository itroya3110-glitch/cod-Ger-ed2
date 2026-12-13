import 'dart:typed_data';

import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

/// Servicio para generar informes clínicos en PDF y tickets térmicos de 58 mm.
class PdfReportService {
  const PdfReportService();

  /// Genera un informe clínico completo en formato A4.
  Future<Uint8List> buildClinicalReportPdf({
    required String clinicName,
    required String folio,
    required String patientName,
    required String tutorName,
    required String diagnosis,
    required String totalFormatted,
    required String vetLicense,
  }) async {
    final doc = pw.Document();
    doc.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        build: (context) => pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Text(clinicName, style: pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold)),
            pw.Text('Folio: $folio'),
            pw.Divider(),
            pw.Text('Paciente: $patientName'),
            pw.Text('Tutor: $tutorName'),
            pw.SizedBox(height: 12),
            pw.Text('Diagnóstico: $diagnosis'),
            pw.Text('Total cotización: $totalFormatted'),
            pw.Spacer(),
            pw.Text('Firma Veterinario · Licencia: $vetLicense'),
          ],
        ),
      ),
    );
    return doc.save();
  }

  /// Genera un ticket térmico de 58 mm de ancho.
  Future<Uint8List> buildThermalTicket58mm({
    required String clinicName,
    required String folio,
    required String patientName,
    required String totalFormatted,
  }) async {
    final doc = pw.Document();
    const format58mm = PdfPageFormat(58 * PdfPageFormat.mm, 120 * PdfPageFormat.mm, marginAll: 4 * PdfPageFormat.mm);
    doc.addPage(
      pw.Page(
        pageFormat: format58mm,
        build: (context) => pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Text(clinicName, style: pw.TextStyle(fontSize: 10, fontWeight: pw.FontWeight.bold)),
            pw.Text('Folio: $folio', style: const pw.TextStyle(fontSize: 8)),
            pw.Divider(),
            pw.Text('Paciente: $patientName', style: const pw.TextStyle(fontSize: 8)),
            pw.Text('Total: $totalFormatted', style: pw.TextStyle(fontSize: 9, fontWeight: pw.FontWeight.bold)),
          ],
        ),
      ),
    );
    return doc.save();
  }
}
