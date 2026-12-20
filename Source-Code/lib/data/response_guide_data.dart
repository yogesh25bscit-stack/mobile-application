/// One structured step in the 7-step Data Breach Response Guide.
class ResponseGuideStep {
  const ResponseGuideStep({
    required this.stepNumber,
    required this.title,
    required this.shortExplanation,
    required this.whyImportant,
    required this.suggestedActions,
    required this.practicalExample,
    this.legalCaution,
  });

  final int stepNumber;
  final String title;
  final String shortExplanation;
  final String whyImportant;
  final List<String> suggestedActions;
  final String practicalExample;
  final String? legalCaution;
}

/// General educational 7-step Data Breach Response Guide (not legal advice).
class ResponseGuideData {
  ResponseGuideData._();

  static const List<ResponseGuideStep> steps = <ResponseGuideStep>[
    ResponseGuideStep(
      stepNumber: 1,
      title: 'Identify the Breach',
      shortExplanation:
          'Confirm whether an unusual alert, report, or mistake actually involves unauthorized access, loss, or alteration of personal data.',
      whyImportant:
          'Separating confirmed personal data exposure from false alarms ensures the right response team acts promptly and establishes an accurate discovery timestamp.',
      suggestedActions: <String>[
        'Record the exact date, time, and source of discovery.',
        'Assign a clear incident coordinator to track facts.',
        'Verify which systems, files, or accounts are involved.',
      ],
      practicalExample:
          'A staff member notices an email with customer phone numbers was sent to an external address and immediately logs the time and recipient.',
    ),
    ResponseGuideStep(
      stepNumber: 2,
      title: 'Contain the Breach',
      shortExplanation:
          'Take immediate practical steps to stop ongoing unauthorized access or further exposure of personal information.',
      whyImportant:
          'Fast containment limits the amount of data exposed and reduces the potential harm to affected individuals.',
      suggestedActions: <String>[
        'Revoke compromised passwords, API keys, or active sessions.',
        'Disable unintended public sharing links or misconfigured portals.',
        'Isolate infected devices from Wi-Fi or internal networks.',
      ],
      practicalExample:
          'IT disables a compromised user account within minutes and turns off public link access on a shared cloud folder.',
    ),
    ResponseGuideStep(
      stepNumber: 3,
      title: 'Assess the Impact',
      shortExplanation:
          'Evaluate what types of personal data were affected, how many people are involved, and the likelihood of real-world harm.',
      whyImportant:
          'Understanding severity—such as whether sensitive data was exposed or files were encrypted—guides every follow-up decision.',
      suggestedActions: <String>[
        'List affected data categories (contact, ID, financial, health).',
        'Estimate the number of affected individuals and regions.',
        'Check whether exposed files or devices were strongly encrypted.',
      ],
      practicalExample:
          'The team confirms 85 customer email addresses were exposed, while passwords and payment details remained separate and encrypted.',
    ),
    ResponseGuideStep(
      stepNumber: 4,
      title: 'Preserve Evidence',
      shortExplanation:
          'Secure read-only copies of logs, alerts, and system snapshots before making destructive cleanups.',
      whyImportant:
          'Without preserved logs, it becomes very difficult to prove what happened, verify who was affected, or answer external inquiries.',
      suggestedActions: <String>[
        'Export authentication, server, and cloud audit logs before rotation.',
        'Save copies of phishing emails, alerts, or misconfiguration screenshots.',
        'Store preserved records in restricted, tamper-evident storage.',
      ],
      practicalExample:
          'Before resetting a compromised mailbox, the admin exports the sign-in IP history and forwarding rule logs to secure storage.',
    ),
    ResponseGuideStep(
      stepNumber: 5,
      title: 'Determine Notification Requirements',
      shortExplanation:
          'Review whether regulators, affected individuals, or contractual partners should be informed based on risk and applicable rules.',
      whyImportant:
          'Clear, timely communication helps individuals protect themselves (e.g., against phishing) and supports compliance with regional laws.',
      suggestedActions: <String>[
        'Consult your privacy contact or qualified legal counsel.',
        'Check applicable regional privacy laws and customer contracts.',
        'Prepare plain-language guidance if individuals need to act.',
      ],
      practicalExample:
          'After reviewing risk with legal counsel, the organization sends a clear notice to affected users advising them to watch for phishing emails.',
      legalCaution:
          'General guidance only: mandatory reporting deadlines and legal thresholds vary by jurisdiction and industry.',
    ),
    ResponseGuideStep(
      stepNumber: 6,
      title: 'Recover Affected Systems',
      shortExplanation:
          'Restore normal operations safely using verified clean backups, updated credentials, and patched software.',
      whyImportant:
          'Rushing back online without verifying integrity can leave attackers or vulnerabilities active.',
      suggestedActions: <String>[
        'Verify backups are clean and test restoration before going live.',
        'Apply missing security patches and rotate shared secrets.',
        'Monitor restored systems closely for unusual login or traffic spikes.',
      ],
      practicalExample:
          'The team restores a clean database snapshot, enforces MFA on all admin accounts, and monitors access logs for 14 days.',
    ),
    ResponseGuideStep(
      stepNumber: 7,
      title: 'Prevent Future Incidents',
      shortExplanation:
          'Identify the root cause, record lessons in an internal breach log, and strengthen controls and staff awareness.',
      whyImportant:
          'Turning every incident or near-miss into concrete improvements reduces the chance of a repeat breach.',
      suggestedActions: <String>[
        'Document the full timeline, decisions, and root cause internally.',
        'Tighten least-privilege permissions and add automated alerts.',
        'Run a brief blameless team debrief and refresh staff training.',
      ],
      practicalExample:
          'The organization enables automatic alerts whenever a cloud folder is shared externally and updates its onboarding checklist.',
    ),
  ];
}
