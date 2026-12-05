import 'dart:typed_data';

import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import 'session_report_request.dart';
import 'radio_channel.dart';

class SessionReportPdfRenderer {
  static const _pageMargin = 28.0;

  static Future<Uint8List> build({
    required List<ReportEntry> entries,
    required String control,
    required String opening,
    required String closing,
    required Uint8List logoBytes,
    Map<String, Uint8List> mapImages = const {},
  }) async {
    final document = pw.Document();
    final grouped = <String, List<ReportEntry>>{};
    for (final entry in entries) {
      grouped.putIfAbsent(entry.channelKey, () => []).add(entry);
    }

    final sections = <({String mode, String key, List<ReportEntry> entries})>[
      for (final mode in const ['repeater', 'simplex'])
        if (entries.any((entry) => entry.frequency == mode))
          for (final group in grouped.entries.where(
            (g) => g.value.first.frequency == mode,
          ))
            (mode: mode, key: group.key, entries: group.value)
        else
          (mode: mode, key: mode, entries: const <ReportEntry>[]),
    ];

    document.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(_pageMargin),
        header: (context) => context.pageNumber == 1
            ? pw.SizedBox()
            : pw.Padding(
                padding: const pw.EdgeInsets.only(bottom: 10),
                child: pw.Row(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Expanded(
                      child: pw.Text(
                        'Relatório Técnico - Rede de Radiocomunicação Resiliente R3',
                        style: pw.TextStyle(
                          color: PdfColors.grey600,
                          fontSize: 8,
                        ),
                      ),
                    ),
                    pw.SizedBox(width: 12),
                    pw.Text(
                      'USRA R3',
                      style: pw.TextStyle(
                        color: PdfColors.grey600,
                        fontSize: 8,
                      ),
                    ),
                  ],
                ),
              ),
        footer: (context) => pw.Align(
          alignment: pw.Alignment.center,
          child: pw.Text(
            'Página ${context.pageNumber} de ${context.pagesCount}',
            style: const pw.TextStyle(fontSize: 8, color: PdfColors.grey600),
          ),
        ),
        build: (_) => [
          pw.Center(
            child: pw.Image(
              pw.MemoryImage(logoBytes),
              width: 141.5,
              height: 141.5,
              fit: pw.BoxFit.contain,
            ),
          ),
          pw.SizedBox(height: 4),
          pw.Center(
            child: pw.Column(
              children: [
                pw.Text(
                  'Relatório Técnico',
                  style: pw.TextStyle(
                    fontSize: 21,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
                pw.Text(
                  'Rede de Radiocomunicação Resiliente R3',
                  style: pw.TextStyle(
                    fontSize: 13,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          pw.SizedBox(height: 14),
          pw.Container(
            width: double.infinity,
            padding: const pw.EdgeInsets.all(12),
            decoration: pw.BoxDecoration(
              color: PdfColors.orange50,
              border: pw.Border.all(color: PdfColors.orange700, width: 1),
              borderRadius: pw.BorderRadius.circular(5),
            ),
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                _labelValue('Controle', control),
                _labelValue('Abertura', opening),
                _labelValue('Encerramento', closing),
              ],
            ),
          ),
          pw.SizedBox(height: 16),
          pw.Divider(),
          for (final section in sections)
            ..._frequencySection(
              section.mode,
              section.entries,
              entries
                  .where((entry) => entry.channelKey != section.key)
                  .toList(),
              mapImages[section.key] ??
                  (sections.where((s) => s.mode == section.mode).length == 1
                      ? mapImages[section.mode]
                      : null),
            ),
        ],
      ),
    );
    return document.save();
  }

  static pw.Widget _labelValue(String label, String value) => pw.Padding(
    padding: const pw.EdgeInsets.only(bottom: 3),
    child: pw.RichText(
      text: pw.TextSpan(
        children: [
          pw.TextSpan(
            text: '$label: ',
            style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
          ),
          pw.TextSpan(text: value),
        ],
      ),
    ),
  );

  static List<pw.Widget> _frequencySection(
    String frequency,
    List<ReportEntry> entries,
    List<ReportEntry> otherFrequencyEntries,
    Uint8List? mapImage,
  ) {
    final first = entries.isEmpty ? null : entries.first;
    final repeated = frequency == 'repeater';
    final rx = channelFrequencyMhz(frequency, first?.frequencyMhz);
    final callsign = channelRepeaterCallsign(
      frequency,
      rx,
      first?.repeaterCallsign,
    );
    final tx = channelRepeaterTxMhz(frequency, rx, first?.repeaterTxMhz);
    final qrg = [
      ?callsign,
      if (repeated) 'RX ${formatMhz(rx)} MHz' else '${formatMhz(rx)} MHz',
      if (tx != null) 'TX ${formatMhz(tx)} MHz',
    ].join(' · ');
    final sectionName = repeated ? 'Repetidora' : 'Simplex';

    return [
      if (repeated) ...[pw.SizedBox(height: 8), pw.Divider()],
      pw.SizedBox(height: 14),
      pw.Row(
        crossAxisAlignment: pw.CrossAxisAlignment.center,
        children: [
          pw.Text(
            sectionName,
            style: pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold),
          ),
          pw.Padding(
            padding: const pw.EdgeInsets.symmetric(horizontal: 5),
            child: pw.Container(width: 12, height: 1.4, color: PdfColors.black),
          ),
          pw.Expanded(
            child: pw.Text(
              qrg,
              style: pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold),
            ),
          ),
        ],
      ),
      if (entries.isEmpty)
        pw.Padding(
          padding: const pw.EdgeInsets.only(top: 4),
          child: pw.Text(
            'Sem contato realizado',
            style: pw.TextStyle(
              color: PdfColors.grey700,
              fontStyle: pw.FontStyle.italic,
            ),
          ),
        ),
      if (entries.isNotEmpty && mapImage != null) ...[
        pw.SizedBox(height: 6),
        _mapImage(mapImage),
      ],
      if (entries.isNotEmpty) ...[
        pw.SizedBox(height: 8),
        pw.Header(level: 3, text: 'Estações visíveis na $sectionName'),
        _stationsTable(entries),
      ],
      _hiddenStationsTable(
        otherFrequencyEntries,
        sectionName,
        entries.map((entry) => entry.callsign).toSet(),
      ),
    ];
  }

  static pw.Widget _mapImage(Uint8List bytes) {
    final image = pw.MemoryImage(bytes);
    final width = PdfPageFormat.a4.width - 2 * _pageMargin;
    // PDF points define the printed size; preserve the source pixels for detail.
    return pw.Image(
      image,
      width: width,
      height: width * image.height! / image.width!,
      fit: pw.BoxFit.contain,
    );
  }

  static const _stationHeaders = [
    'Indicativo',
    'Operador',
    'Via',
    'Data e Hora',
    'Grid/Localização',
    'Tipo Estação',
    'Potência',
    'Energia',
    'Tráfego',
    'Mensagem',
  ];

  static final _stationColumnWidths = <int, pw.TableColumnWidth>{
    0: const pw.FractionColumnWidth(0.10),
    1: const pw.FractionColumnWidth(0.12),
    2: const pw.FractionColumnWidth(0.07),
    3: const pw.FractionColumnWidth(0.15),
    4: const pw.FractionColumnWidth(0.18),
    5: const pw.FractionColumnWidth(0.10),
    6: const pw.FractionColumnWidth(0.07),
    7: const pw.FractionColumnWidth(0.07),
    8: const pw.FractionColumnWidth(0.07),
    9: const pw.FractionColumnWidth(0.07),
  };

  static pw.Widget _stationsTable(List<ReportEntry> entries) =>
      pw.TableHelper.fromTextArray(
        headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 7),
        cellStyle: const pw.TextStyle(fontSize: 7),
        headerDecoration: const pw.BoxDecoration(color: PdfColors.orange100),
        cellPadding: const pw.EdgeInsets.all(3),
        columnWidths: _stationColumnWidths,
        headers: _stationHeaders,
        data: entries.map(_stationRow).toList(),
      );

  static pw.Widget _hiddenStationsTable(
    List<ReportEntry> otherFrequencyEntries,
    String sectionName,
    Set<String> visibleCallsigns,
  ) {
    final hidden = otherFrequencyEntries
        .where((entry) => !visibleCallsigns.contains(entry.callsign))
        .toList();
    if (hidden.isEmpty) return pw.SizedBox();

    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.stretch,
      children: [
        pw.SizedBox(height: 10),
        pw.Header(
          level: 3,
          text: 'Estações ocultas para o controle na $sectionName',
        ),
        _stationsTable(hidden),
      ],
    );
  }

  static List<String> _stationRow(ReportEntry entry) => [
    entry.callsign.toUpperCase(),
    entry.operatorName,
    entry.via.toUpperCase(),
    _date(entry.createdAt),
    entry.location.toUpperCase(),
    _station(entry.stationType),
    '${entry.powerWatts} W',
    _energy(entry.energy),
    entry.traffic == 'C' ? 'Sim' : 'Não',
    entry.traffic == 'C' ? entry.trafficMessage.trim() : '',
  ];

  static String _date(DateTime value) {
    final local = value.toUtc().subtract(const Duration(hours: 3));
    String two(int value) => value.toString().padLeft(2, '0');
    return '${two(local.day)}/${two(local.month)}/${local.year} '
        '${two(local.hour)}:${two(local.minute)}:${two(local.second)} GMT-3';
  }

  static String _station(String value) => switch (value) {
    'P' => 'Portátil',
    'M' => 'Móvel',
    'F' => 'Fixa',
    _ => value,
  };

  static String _energy(String value) => switch (value) {
    'B' => 'Bateria',
    'G' => 'Gerador',
    'AC' => 'Rede elétrica',
    _ => value,
  };
}
