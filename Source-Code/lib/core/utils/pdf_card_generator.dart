import 'dart:convert';
import 'dart:typed_data';

import '../../models/pickup_plan_state.dart';

/// Pure-Dart PDF 1.4 generator for printable Fridge & Backpack Emergency Cards.
///
/// Masks sensitive phone numbers and never exposes secret code words or
/// private medical details in public exports.
abstract final class PdfCardGenerator {
  static String maskPhone(String phone) {
    final digits = phone.replaceAll(RegExp(r'[^0-9]'), '');
    if (digits.length < 4) return '***-****';
    final last4 = digits.substring(digits.length - 4);
    return '***-***-$last4';
  }

  static Uint8List generateEmergencyCardPdf(PickupPlanState state) {
    final child = state.children.isNotEmpty ? state.children.first : null;
    final primaryContact = state.contacts.isNotEmpty ? state.contacts.first : null;
    final backupContact = state.contacts.length > 1 ? state.contacts[1] : null;
    final site = state.primarySite;

    final lines = <String>[
      'PICKUPSAFE - FRIDGE & BACKPACK EMERGENCY CARD',
      '------------------------------------------------------------',
      'Child: ${child?.name ?? 'Add child profile'} (${child?.ageOrGrade ?? 'N/A'})',
      'School: ${child?.schoolOrGroup ?? 'Not set'} | Gate: ${child?.roomOrGate ?? 'Primary Gate'}',
      'Dismissal: ${child?.dismissalTime ?? '3:15 PM'}',
      '',
      'RALLY ZONE: ${site != null ? '${site.name} (${site.type.label})' : 'Primary Gate'}',
      'Landmark: ${site?.address ?? 'School Main Entrance'}',
      'Instructions: ${site?.directions ?? 'Bring Photo ID and check in with staff.'}',
      '',
      'AUTHORIZED PICKUP ADULTS (Masked for Public Safety)',
      if (primaryContact != null)
        'Primary: ${primaryContact.name} (${primaryContact.relationship}) - ${maskPhone(primaryContact.phone)}'
      else
        'Primary: Not assigned',
      if (backupContact != null)
        'Backup: ${backupContact.name} (${backupContact.relationship}) - ${maskPhone(backupContact.phone)}'
      else
        'Backup: Not assigned',
      '',
      'NOTE: Secret code words are kept private in-app and omitted here.',
      'Verification Badge ID: PS-${(child?.id ?? 'CARD').toUpperCase()}',
    ];

    final contentBuf = StringBuffer()
      ..writeln('BT')
      ..writeln('/F1 12 Tf')
      ..writeln('54 740 Td')
      ..writeln('18 TL');

    for (var i = 0; i < lines.length; i++) {
      final escaped = _escapePdfText(lines[i]);
      if (i == 0) {
        contentBuf.writeln('($escaped) Tj');
      } else {
        contentBuf.writeln('T* ($escaped) Tj');
      }
    }
    contentBuf.writeln('ET');
    final streamText = contentBuf.toString();

    final objects = <String>[
      '1 0 obj\n<< /Type /Catalog /Pages 2 0 R >>\nendobj\n',
      '2 0 obj\n<< /Type /Pages /Kids [3 0 R] /Count 1 >>\nendobj\n',
      '3 0 obj\n<< /Type /Page /Parent 2 0 R /MediaBox [0 0 612 792] /Contents 4 0 R /Resources << /Font << /F1 5 0 R >> >> >>\nendobj\n',
      '4 0 obj\n<< /Length ${utf8.encode(streamText).length} >>\nstream\n$streamText\nendstream\nendobj\n',
      '5 0 obj\n<< /Type /Font /Subtype /Type1 /BaseFont /Helvetica >>\nendobj\n',
    ];

    final pdf = StringBuffer('%PDF-1.4\n');
    final offsets = <int>[0];
    for (final obj in objects) {
      offsets.add(utf8.encode(pdf.toString()).length);
      pdf.write(obj);
    }

    final xrefStart = utf8.encode(pdf.toString()).length;
    pdf.writeln('xref');
    pdf.writeln('0 ${objects.length + 1}');
    pdf.writeln('0000000000 65535 f ');
    for (var i = 1; i < offsets.length; i++) {
      pdf.writeln('${offsets[i].toString().padLeft(10, '0')} 00000 n ');
    }
    pdf.writeln('trailer');
    pdf.writeln('<< /Size ${objects.length + 1} /Root 1 0 R >>');
    pdf.writeln('startxref');
    pdf.writeln('$xrefStart');
    pdf.write('%%EOF');

    return Uint8List.fromList(utf8.encode(pdf.toString()));
  }

  static String _escapePdfText(String input) {
    final asciiOnly = input.replaceAll(RegExp(r'[^\x20-\x7E]'), '-');
    return asciiOnly
        .replaceAll(r'\', r'\\')
        .replaceAll('(', r'\(')
        .replaceAll(')', r'\)');
  }
}
