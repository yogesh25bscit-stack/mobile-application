// ignore_for_file: prefer_const_constructors

import 'dart:typed_data';

import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

import '../models/breach_case.dart';
import '../models/checklist_item.dart';
import '../models/saved_checklist.dart';
import '../state/app_controller.dart';

/// Generates and opens/downloads a clean Legal Awareness assessment PDF report.
class PdfReportService {
  PdfReportService._();

  static const PdfColor _navy = PdfColor.fromInt(0xFF102A43);
  static const PdfColor _royalBlue = PdfColor.fromInt(0xFF2563EB);
  static const PdfColor _mutedText = PdfColor.fromInt(0xFF486581);
  static const PdfColor _lightBg = PdfColor.fromInt(0xFFF7F9FC);
  static const PdfColor _border = PdfColor.fromInt(0xFFD9E2EC);
  static const PdfColor _green = PdfColor.fromInt(0xFF16A34A);
  static const PdfColor _amber = PdfColor.fromInt(0xFFD97706);
  static const PdfColor _red = PdfColor.fromInt(0xFFDC2626);

  static String _formatDate(DateTime dt) {
    final String y = dt.year.toString();
    final String m = dt.month.toString().padLeft(2, '0');
    final String d = dt.day.toString().padLeft(2, '0');
    final String hh = dt.hour.toString().padLeft(2, '0');
    final String mm = dt.minute.toString().padLeft(2, '0');
    return '$y-$m-$d $hh:$mm';
  }

  static PdfColor _priorityColor(ActionPriority priority) {
    switch (priority) {
      case ActionPriority.high:
        return _red;
      case ActionPriority.medium:
        return _amber;
      case ActionPriority.low:
        return _royalBlue;
    }
  }

  static Future<Uint8List> buildFromController(AppController controller) async {
    final DateTime now = DateTime.now();
    final List<ChecklistItem> missing = controller.missingActions;
    final List<String> recommendedSteps = missing.isEmpty
        ? <String>[
            'Maintain your internal breach register and test backup restoration periodically.',
            'Review staff phishing and access-control awareness every quarter.',
          ]
        : missing
            .take(5)
            .map((ChecklistItem i) => '${i.title}: ${i.suggestedNextStep}')
            .toList();

    final Map<BreachPhase, int> categoryPercents = <BreachPhase, int>{
      for (final BreachPhase phase in BreachPhase.values)
        phase: (controller.phaseReadiness(phase) * 100).round(),
    };

    return _buildDocument(
      reportTitle: 'Data Breach Response Assessment Report',
      assessmentDate: _formatDate(now),
      completionPercent: controller.readinessPercent,
      statusLabel: controller.readinessLabel,
      completedCount: controller.completedCount,
      incompleteCount: controller.notCompletedCount,
      notApplicableCount: controller.notApplicableCount,
      unansweredCount: controller.unansweredCount,
      categoryPercents: categoryPercents,
      followUpTasks: missing
          .map(
            (ChecklistItem i) => _PdfFollowUpRow(
              title: i.title,
              category: i.phase.label,
              priority: i.priority,
              reason: i.priorityReason,
              nextStep: i.suggestedNextStep,
              isDone: false,
            ),
          )
          .toList(),
      recommendedSteps: recommendedSteps,
    );
  }

  static Future<Uint8List> buildFromSaved(SavedChecklist saved) async {
    final Map<BreachPhase, int> categoryPercents = <BreachPhase, int>{};
    for (final BreachPhase phase in BreachPhase.values) {
      final List<SavedFollowUpItem> phaseTasks = saved.items
          .where((SavedFollowUpItem i) => i.phase == phase)
          .toList();
      if (phaseTasks.isEmpty) {
        categoryPercents[phase] = 100;
      } else {
        final int done =
            phaseTasks.where((SavedFollowUpItem i) => i.isDone).length;
        categoryPercents[phase] = ((done / phaseTasks.length) * 100).round();
      }
    }

    final List<String> recommendedSteps = saved.items
        .where((SavedFollowUpItem i) => !i.isDone)
        .take(5)
        .map((SavedFollowUpItem i) => '${i.title}: ${i.suggestedNextStep}')
        .toList();

    return _buildDocument(
      reportTitle: saved.title,
      assessmentDate: _formatDate(saved.updatedAt),
      completionPercent: saved.completionPercent,
      statusLabel: saved.currentStatus,
      completedCount: saved.completedCountAtSave,
      incompleteCount: saved.notCompletedCountAtSave,
      notApplicableCount: saved.notApplicableCountAtSave,
      unansweredCount: 0,
      categoryPercents: categoryPercents,
      followUpTasks: saved.items
          .map(
            (SavedFollowUpItem i) => _PdfFollowUpRow(
              title: i.title,
              category: i.phase.label,
              priority: i.priority,
              reason: i.priorityReason,
              nextStep: i.suggestedNextStep,
              isDone: i.isDone,
            ),
          )
          .toList(),
      recommendedSteps: recommendedSteps.isEmpty
          ? <String>[
              'All saved follow-up tasks are completed. Keep your internal breach register up to date.',
            ]
          : recommendedSteps,
    );
  }

  static Future<void> downloadOrShareController(AppController controller) async {
    final Uint8List bytes = await buildFromController(controller);
    await Printing.layoutPdf(
      name: 'legal_awareness_assessment_report.pdf',
      onLayout: (PdfPageFormat format) async => bytes,
    );
  }

  static Future<void> downloadOrShareSaved(SavedChecklist saved) async {
    final Uint8List bytes = await buildFromSaved(saved);
    final String safeName =
        saved.title.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]+'), '_');
    await Printing.layoutPdf(
      name: '${safeName}_report.pdf',
      onLayout: (PdfPageFormat format) async => bytes,
    );
  }

  static Future<Uint8List> _buildDocument({
    required String reportTitle,
    required String assessmentDate,
    required int completionPercent,
    required String statusLabel,
    required int completedCount,
    required int incompleteCount,
    required int notApplicableCount,
    required int unansweredCount,
    required Map<BreachPhase, int> categoryPercents,
    required List<_PdfFollowUpRow> followUpTasks,
    required List<String> recommendedSteps,
  }) async {
    final pw.Document doc = pw.Document(
      title: 'Legal Awareness - $reportTitle',
      author: 'Breachly Legal Awareness',
    );

    doc.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(32),
        footer: (pw.Context context) {
          return pw.Container(
            padding: const pw.EdgeInsets.only(top: 8),
            decoration: const pw.BoxDecoration(
              border: pw.Border(top: pw.BorderSide(color: _border)),
            ),
            child: pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              children: <pw.Widget>[
                pw.Text(
                  'Legal Awareness (Breachly) | Educational Awareness Report',
                  style: pw.TextStyle(fontSize: 9, color: _mutedText),
                ),
                pw.Text(
                  'Page ${context.pageNumber} of ${context.pagesCount}',
                  style: pw.TextStyle(fontSize: 9, color: _mutedText),
                ),
              ],
            ),
          );
        },
        build: (pw.Context context) => <pw.Widget>[
          // Header banner
          pw.Container(
            padding: const pw.EdgeInsets.all(16),
            decoration: pw.BoxDecoration(
              color: _navy,
              borderRadius: pw.BorderRadius.circular(8),
            ),
            child: pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              crossAxisAlignment: pw.CrossAxisAlignment.center,
              children: <pw.Widget>[
                pw.Expanded(
                  child: pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: <pw.Widget>[
                      pw.Text(
                        'LEGAL AWARENESS | BREACHLY',
                        style: pw.TextStyle(
                          color: PdfColors.lightBlue100,
                          fontSize: 9,
                          fontWeight: pw.FontWeight.bold,
                        ),
                      ),
                      pw.SizedBox(height: 4),
                      pw.Text(
                        reportTitle,
                        style: pw.TextStyle(
                          color: PdfColors.white,
                          fontSize: 16,
                          fontWeight: pw.FontWeight.bold,
                        ),
                      ),
                      pw.SizedBox(height: 4),
                      pw.Text(
                        'Assessment Date: $assessmentDate  |  Status: $statusLabel',
                        style: pw.TextStyle(
                          color: PdfColors.grey200,
                          fontSize: 10,
                        ),
                      ),
                    ],
                  ),
                ),
                pw.Container(
                  padding: const pw.EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 10,
                  ),
                  decoration: pw.BoxDecoration(
                    color: PdfColors.white,
                    borderRadius: pw.BorderRadius.circular(6),
                  ),
                  child: pw.Column(
                    children: <pw.Widget>[
                      pw.Text(
                        '$completionPercent%',
                        style: pw.TextStyle(
                          color: _navy,
                          fontSize: 18,
                          fontWeight: pw.FontWeight.bold,
                        ),
                      ),
                      pw.Text(
                        'Completion',
                        style: const pw.TextStyle(
                          color: _mutedText,
                          fontSize: 8.5,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          pw.SizedBox(height: 12),

          // Educational disclaimer
          pw.Container(
            padding: const pw.EdgeInsets.all(10),
            decoration: pw.BoxDecoration(
              color: _lightBg,
              borderRadius: pw.BorderRadius.circular(6),
              border: pw.Border.all(color: _border),
            ),
            child: pw.Text(
              'Educational Assessment Notice: This completion percentage and priority list are for general data breach awareness only. They are not a legal compliance score or a substitute for qualified legal counsel.',
              style: pw.TextStyle(fontSize: 9.5, color: _mutedText),
            ),
          ),

          pw.SizedBox(height: 16),

          // Summary counts
          pw.Row(
            children: <pw.Widget>[
              _summaryBox('Completed', '$completedCount', _green),
              pw.SizedBox(width: 8),
              _summaryBox('Incomplete', '$incompleteCount', _red),
              pw.SizedBox(width: 8),
              _summaryBox('Not Applicable', '$notApplicableCount', _mutedText),
              if (unansweredCount > 0) ...<pw.Widget>[
                pw.SizedBox(width: 8),
                _summaryBox('Unanswered', '$unansweredCount', _amber),
              ],
            ],
          ),

          pw.SizedBox(height: 18),
          pw.Text(
            'Category-Wise Progress',
            style: pw.TextStyle(
              fontSize: 13,
              fontWeight: pw.FontWeight.bold,
              color: _navy,
            ),
          ),
          pw.SizedBox(height: 8),
          pw.Container(
            padding: const pw.EdgeInsets.all(12),
            decoration: pw.BoxDecoration(
              border: pw.Border.all(color: _border),
              borderRadius: pw.BorderRadius.circular(6),
            ),
            child: pw.Column(
              children: BreachPhase.values.map((BreachPhase phase) {
                final int pct = categoryPercents[phase] ?? 0;
                return pw.Padding(
                  padding: const pw.EdgeInsets.only(bottom: 6),
                  child: pw.Row(
                    mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                    children: <pw.Widget>[
                      pw.Text(
                        phase.fullTitle,
                        style: pw.TextStyle(fontSize: 10, color: _navy),
                      ),
                      pw.Text(
                        '$pct%',
                        style: pw.TextStyle(
                          fontSize: 10,
                          fontWeight: pw.FontWeight.bold,
                          color: _royalBlue,
                        ),
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),
          ),

          pw.SizedBox(height: 18),
          pw.Text(
            'Priority-Wise Follow-Up Tasks (${followUpTasks.length})',
            style: pw.TextStyle(
              fontSize: 13,
              fontWeight: pw.FontWeight.bold,
              color: _navy,
            ),
          ),
          pw.SizedBox(height: 8),

          if (followUpTasks.isEmpty)
            pw.Text(
              'No incomplete actions identified.',
              style: pw.TextStyle(fontSize: 10, color: _mutedText),
            )
          else
            ...followUpTasks.map((_PdfFollowUpRow task) {
              final PdfColor pColor = _priorityColor(task.priority);
              return pw.Container(
                margin: const pw.EdgeInsets.only(bottom: 8),
                padding: const pw.EdgeInsets.all(10),
                decoration: pw.BoxDecoration(
                  border: pw.Border.all(color: _border),
                  borderRadius: pw.BorderRadius.circular(6),
                ),
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: <pw.Widget>[
                    pw.Row(
                      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                      children: <pw.Widget>[
                        pw.Expanded(
                          child: pw.Text(
                            '${task.isDone ? "[Done] " : ""}${task.title}',
                            style: pw.TextStyle(
                              fontSize: 10.5,
                              fontWeight: pw.FontWeight.bold,
                              color: _navy,
                            ),
                          ),
                        ),
                        pw.Text(
                          '${task.priority.label} Priority | ${task.category}',
                          style: pw.TextStyle(
                            fontSize: 9,
                            fontWeight: pw.FontWeight.bold,
                            color: pColor,
                          ),
                        ),
                      ],
                    ),
                    pw.SizedBox(height: 4),
                    pw.Text(
                      'Why: ${task.reason}',
                      style:
                          const pw.TextStyle(fontSize: 9.2, color: _mutedText),
                    ),
                    pw.SizedBox(height: 2),
                    pw.Text(
                      'Next Step: ${task.nextStep}',
                      style: pw.TextStyle(fontSize: 9.5, color: _navy),
                    ),
                  ],
                ),
              );
            }),

          pw.SizedBox(height: 16),
          pw.Text(
            'Recommended Next Steps',
            style: pw.TextStyle(
              fontSize: 13,
              fontWeight: pw.FontWeight.bold,
              color: _navy,
            ),
          ),
          pw.SizedBox(height: 6),
          ...recommendedSteps.map(
            (String step) => pw.Padding(
              padding: const pw.EdgeInsets.only(bottom: 4),
              child: pw.Text(
                '- $step',
                style: pw.TextStyle(fontSize: 9.8, color: _navy),
              ),
            ),
          ),
        ],
      ),
    );

    return doc.save();
  }

  /// Generates a PDF summary for a single [BreachCase].
  static Future<Uint8List> buildFromCase(BreachCase c) async {
    final pw.Document doc = pw.Document();
    final String exposedLabel = c.dataUnknown
        ? 'Unknown (to be updated)'
        : c.exposedData.map((ExposedDataType e) => e.label).join(', ');

    doc.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(28),
        build: (pw.Context context) => <pw.Widget>[
          pw.Container(
            padding: const pw.EdgeInsets.all(14),
            decoration: pw.BoxDecoration(
              color: _navy,
              borderRadius: pw.BorderRadius.circular(8),
            ),
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: <pw.Widget>[
                pw.Text(
                  'LEGAL AWARENESS • CASE SUMMARY',
                  style: const pw.TextStyle(
                    fontSize: 9,
                    color: PdfColors.grey300,
                    letterSpacing: 1.0,
                  ),
                ),
                pw.SizedBox(height: 4),
                pw.Text(
                  c.title,
                  style: pw.TextStyle(
                    fontSize: 18,
                    fontWeight: pw.FontWeight.bold,
                    color: PdfColors.white,
                  ),
                ),
                pw.SizedBox(height: 4),
                pw.Text(
                  '${c.incidentType.label} | Status: ${c.status.label} | Progress: ${c.progressPercent}%',
                  style: const pw.TextStyle(
                    fontSize: 10,
                    color: PdfColors.grey200,
                  ),
                ),
              ],
            ),
          ),
          pw.SizedBox(height: 12),
          pw.Text(
            'Created: ${_formatDate(c.createdAt)}   Updated: ${_formatDate(c.updatedAt)}'
            '${c.resolvedAt != null ? '   Resolved: ${_formatDate(c.resolvedAt!)}' : ''}',
            style: const pw.TextStyle(fontSize: 9.5, color: _mutedText),
          ),
          pw.SizedBox(height: 6),
          pw.Text(
            'Exposed data: $exposedLabel',
            style: pw.TextStyle(fontSize: 10.5, color: _navy),
          ),
          pw.SizedBox(height: 14),
          pw.Text(
            'Action Plan (${c.completedActionsCount}/${c.actions.length} done)',
            style: pw.TextStyle(
              fontSize: 13,
              fontWeight: pw.FontWeight.bold,
              color: _navy,
            ),
          ),
          pw.SizedBox(height: 6),
          ...c.sortedActions.map(
            (CaseAction a) => pw.Container(
              margin: const pw.EdgeInsets.only(bottom: 6),
              padding: const pw.EdgeInsets.all(8),
              decoration: pw.BoxDecoration(
                color: _lightBg,
                border: pw.Border.all(color: _border),
                borderRadius: pw.BorderRadius.circular(5),
              ),
              child: pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: <pw.Widget>[
                  pw.Text(
                    '[${a.done ? 'DONE' : 'TODO'}] ${a.title} (${a.priority.label})',
                    style: pw.TextStyle(
                      fontSize: 10,
                      fontWeight: pw.FontWeight.bold,
                      color: a.done ? _green : _priorityColor(a.priority),
                    ),
                  ),
                  pw.SizedBox(height: 2),
                  pw.Text(
                    'Why: ${a.why}',
                    style: const pw.TextStyle(fontSize: 9, color: _mutedText),
                  ),
                ],
              ),
            ),
          ),
          if (c.notes.isNotEmpty) ...<pw.Widget>[
            pw.SizedBox(height: 12),
            pw.Text(
              'Notes',
              style: pw.TextStyle(
                fontSize: 12,
                fontWeight: pw.FontWeight.bold,
                color: _navy,
              ),
            ),
            pw.SizedBox(height: 4),
            ...c.notes.map(
              (String n) => pw.Padding(
                padding: const pw.EdgeInsets.only(bottom: 3),
                child: pw.Text('- $n',
                    style: const pw.TextStyle(fontSize: 9.5, color: _navy)),
              ),
            ),
          ],
          if (c.evidence.isNotEmpty) ...<pw.Widget>[
            pw.SizedBox(height: 12),
            pw.Text(
              'Evidence Notes',
              style: pw.TextStyle(
                fontSize: 12,
                fontWeight: pw.FontWeight.bold,
                color: _navy,
              ),
            ),
            pw.SizedBox(height: 4),
            ...c.evidence.map(
              (String e) => pw.Padding(
                padding: const pw.EdgeInsets.only(bottom: 3),
                child: pw.Text('- $e',
                    style: const pw.TextStyle(fontSize: 9.5, color: _navy)),
              ),
            ),
          ],
          if (c.events.isNotEmpty) ...<pw.Widget>[
            pw.SizedBox(height: 12),
            pw.Text(
              'Timeline',
              style: pw.TextStyle(
                fontSize: 12,
                fontWeight: pw.FontWeight.bold,
                color: _navy,
              ),
            ),
            pw.SizedBox(height: 4),
            ...c.events.map(
              (HistoryEvent ev) => pw.Padding(
                padding: const pw.EdgeInsets.only(bottom: 2),
                child: pw.Text(
                  '${_formatDate(ev.timestamp)} - ${ev.message}',
                  style: const pw.TextStyle(fontSize: 9, color: _mutedText),
                ),
              ),
            ),
          ],
          pw.SizedBox(height: 14),
          pw.Text(
            'Educational information, not legal advice.',
            style: pw.TextStyle(
              fontSize: 8.5,
              fontStyle: pw.FontStyle.italic,
              color: _mutedText,
            ),
          ),
        ],
      ),
    );

    return doc.save();
  }

  static Future<void> shareCaseReport(BreachCase c) async {
    final Uint8List bytes = await buildFromCase(c);
    final String safeName =
        c.title.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]+'), '_');
    await Printing.layoutPdf(
      name: 'breach_case_$safeName.pdf',
      onLayout: (PdfPageFormat _) async => bytes,
    );
  }

  /// Generates a combined PDF of profile, all cases, and saved assessments.
  static Future<Uint8List> buildAllDataReport(AppController controller) async {
    final pw.Document doc = pw.Document();
    final DateTime now = DateTime.now();

    doc.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(28),
        build: (pw.Context context) => <pw.Widget>[
          pw.Text(
            'Legal Awareness - Full Data Export',
            style: pw.TextStyle(
              fontSize: 18,
              fontWeight: pw.FontWeight.bold,
              color: _navy,
            ),
          ),
          pw.SizedBox(height: 4),
          pw.Text(
            'Exported: ${_formatDate(now)} | Profile: ${controller.profile.displayName} (${controller.profile.region})',
            style: const pw.TextStyle(fontSize: 9.5, color: _mutedText),
          ),
          pw.SizedBox(height: 14),
          pw.Text(
            'Cases (${controller.cases.length})',
            style: pw.TextStyle(
              fontSize: 13,
              fontWeight: pw.FontWeight.bold,
              color: _navy,
            ),
          ),
          pw.SizedBox(height: 4),
          if (controller.cases.isEmpty)
            pw.Text('No cases recorded.',
                style: const pw.TextStyle(fontSize: 9.5, color: _mutedText))
          else
            ...controller.cases.map(
              (BreachCase c) => pw.Padding(
                padding: const pw.EdgeInsets.only(bottom: 4),
                child: pw.Text(
                  '- ${c.title} (${c.incidentType.label}) • ${c.status.label} • ${c.progressPercent}% done',
                  style: const pw.TextStyle(fontSize: 9.5, color: _navy),
                ),
              ),
            ),
          pw.SizedBox(height: 12),
          pw.Text(
            'Saved Assessments (${controller.savedChecklists.length})',
            style: pw.TextStyle(
              fontSize: 13,
              fontWeight: pw.FontWeight.bold,
              color: _navy,
            ),
          ),
          pw.SizedBox(height: 4),
          if (controller.savedChecklists.isEmpty)
            pw.Text('No saved assessments recorded.',
                style: const pw.TextStyle(fontSize: 9.5, color: _mutedText))
          else
            ...controller.savedChecklists.map(
              (SavedChecklist s) => pw.Padding(
                padding: const pw.EdgeInsets.only(bottom: 4),
                child: pw.Text(
                  '- ${s.title} • ${s.completionPercent}% (${s.statusLabel}) • ${_formatDate(s.createdAt)}',
                  style: const pw.TextStyle(fontSize: 9.5, color: _navy),
                ),
              ),
            ),
          pw.SizedBox(height: 12),
          pw.Text(
            'History Timeline (${controller.history.length} events)',
            style: pw.TextStyle(
              fontSize: 13,
              fontWeight: pw.FontWeight.bold,
              color: _navy,
            ),
          ),
          pw.SizedBox(height: 4),
          ...controller.history.take(40).map(
                (HistoryEvent e) => pw.Padding(
                  padding: const pw.EdgeInsets.only(bottom: 2),
                  child: pw.Text(
                    '${_formatDate(e.timestamp)} - ${e.message}',
                    style: const pw.TextStyle(fontSize: 9, color: _mutedText),
                  ),
                ),
              ),
          pw.SizedBox(height: 14),
          pw.Text(
            'Educational information, not legal advice.',
            style: pw.TextStyle(
              fontSize: 8.5,
              fontStyle: pw.FontStyle.italic,
              color: _mutedText,
            ),
          ),
        ],
      ),
    );
    return doc.save();
  }

  static Future<void> shareAllDataReport(AppController controller) async {
    final Uint8List bytes = await buildAllDataReport(controller);
    await Printing.layoutPdf(
      name: 'legal_awareness_all_data.pdf',
      onLayout: (PdfPageFormat _) async => bytes,
    );
  }

  static pw.Widget _summaryBox(String label, String value, PdfColor color) {
    return pw.Expanded(
      child: pw.Container(
        padding: const pw.EdgeInsets.symmetric(vertical: 8, horizontal: 10),
        decoration: pw.BoxDecoration(
          color: _lightBg,
          border: pw.Border.all(color: _border),
          borderRadius: pw.BorderRadius.circular(6),
        ),
        child: pw.Column(
          children: <pw.Widget>[
            pw.Text(
              value,
              style: pw.TextStyle(
                fontSize: 15,
                fontWeight: pw.FontWeight.bold,
                color: color,
              ),
            ),
            pw.SizedBox(height: 2),
            pw.Text(
              label,
              style: const pw.TextStyle(fontSize: 8.5, color: _mutedText),
            ),
          ],
        ),
      ),
    );
  }
}

class _PdfFollowUpRow {
  const _PdfFollowUpRow({
    required this.title,
    required this.category,
    required this.priority,
    required this.reason,
    required this.nextStep,
    required this.isDone,
  });

  final String title;
  final String category;
  final ActionPriority priority;
  final String reason;
  final String nextStep;
  final bool isDone;
}
