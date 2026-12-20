import '../models/checklist_item.dart';

/// Structured 16-item data breach response readiness checklist.
class ChecklistData {
  ChecklistData._();

  static const List<ChecklistItem> items = <ChecklistItem>[
    // ── PHASE 1: DETECT & VERIFY ─────────────────────────────────────────────
    ChecklistItem(
      id: 'chk-det-1',
      phase: BreachPhase.detect,
      title: 'Log Exact Discovery Time & Reporter',
      description:
          'Record the date, time, and person who first discovered the suspected breach.',
      rationale:
          'Legal notification windows (such as 72 hours) start when you become aware of a confirmed breach.',
      priority: ActionPriority.critical,
      dueWindow: 'Immediate (0–1 hr)',
      actionSteps: <String>[
        'Create a dated incident ticket or log entry.',
        'Note the exact time, system involved, and who noticed it.',
        'Keep the original alert email or screenshot unmodified.',
      ],
    ),
    ChecklistItem(
      id: 'chk-det-2',
      phase: BreachPhase.detect,
      title: 'Assign an Incident Response Lead',
      description:
          'Name one clear coordinator to drive containment, tracking, and communication.',
      rationale:
          'Clear ownership prevents duplicated work, delayed alerts, and missing legal deadlines.',
      priority: ActionPriority.high,
      dueWindow: 'Immediate (0–2 hrs)',
      actionSteps: <String>[
        'Designate one lead coordinator and one backup.',
        'Set up a restricted team channel for updates.',
        'Schedule a short check-in cadence until stabilized.',
      ],
    ),
    ChecklistItem(
      id: 'chk-det-3',
      phase: BreachPhase.detect,
      title: 'Confirm Personal Data Is Involved',
      description:
          'Verify whether personal, customer, employee, or sensitive records were exposed.',
      rationale:
          'Determines whether privacy laws and breach notification duties apply to the event.',
      priority: ActionPriority.critical,
      dueWindow: 'Within 2 hrs',
      actionSteps: <String>[
        'List the files, tables, or mailboxes touched by the incident.',
        'Check whether names, emails, IDs, or financial/health data appear.',
        'Distinguish confirmed exposure from unverified rumors.',
      ],
    ),

    // ── PHASE 2: CONTAIN & PRESERVE ──────────────────────────────────────────
    ChecklistItem(
      id: 'chk-con-1',
      phase: BreachPhase.contain,
      title: 'Stop Ongoing Unauthorized Access',
      description:
          'Revoke compromised credentials, close exposed links, or isolate affected devices.',
      rationale:
          'Fast containment limits harm to affected people and demonstrates responsible care.',
      priority: ActionPriority.critical,
      dueWindow: 'Immediate (0–2 hrs)',
      actionSteps: <String>[
        'Force password resets and invalidate active sessions/tokens.',
        'Disconnect infected devices from Wi-Fi or corporate networks.',
        'Turn off unintended public sharing permissions immediately.',
      ],
    ),
    ChecklistItem(
      id: 'chk-con-2',
      phase: BreachPhase.contain,
      title: 'Preserve Logs & Forensic Evidence',
      description:
          'Export read-only copies of audit logs, access history, and affected configurations.',
      rationale:
          'Evidence is essential to verify what left the system and answer regulator questions.',
      priority: ActionPriority.high,
      dueWindow: 'Within 4 hrs',
      actionSteps: <String>[
        'Copy authentication, server, and cloud access logs before rotation.',
        'Do not wipe or re-image compromised devices before imaging/review.',
        'Store preserved records in restricted, tamper-evident storage.',
      ],
    ),
    ChecklistItem(
      id: 'chk-con-3',
      phase: BreachPhase.contain,
      title: 'Alert Critical Vendors & Hosting Partners',
      description:
          'Notify cloud providers, IT support, or third-party processors if their systems are implicated.',
      rationale:
          'Joint containment is often required under data processing agreements.',
      priority: ActionPriority.medium,
      dueWindow: 'Within 6 hrs',
      actionSteps: <String>[
        'Review vendor security contact details from your contract register.',
        'Share minimal necessary facts through a trusted channel.',
        'Request vendor access logs and written confirmation of action.',
      ],
    ),

    // ── PHASE 3: ASSESS RISK & SCOPE ─────────────────────────────────────────
    ChecklistItem(
      id: 'chk-ass-1',
      phase: BreachPhase.assess,
      title: 'Identify Affected People & Record Count',
      description:
          'Estimate how many individuals and which data categories are affected.',
      rationale:
          'Regulators and affected users need accurate scope information, even if initial figures are estimates.',
      priority: ActionPriority.high,
      dueWindow: 'Within 24 hrs',
      actionSteps: <String>[
        'Group affected records by data type (contact, ID, financial, health).',
        'Note approximate count of individuals and their countries/regions.',
        'Update estimates clearly as more logs are reviewed.',
      ],
    ),
    ChecklistItem(
      id: 'chk-ass-2',
      phase: BreachPhase.assess,
      title: 'Check Encryption & Harm Likelihood',
      description:
          'Assess whether exposed data was encrypted and evaluate realistic risks of misuse.',
      rationale:
          'Strongly encrypted or anonymized data may reduce legal harm risk and notification triggers.',
      priority: ActionPriority.high,
      dueWindow: 'Within 24 hrs',
      actionSteps: <String>[
        'Confirm whether affected files/drives used strong encryption.',
        'Verify whether decryption keys remained safe and unexposed.',
        'Score potential harm (phishing, fraud, discrimination, distress).',
      ],
    ),
    ChecklistItem(
      id: 'chk-ass-3',
      phase: BreachPhase.assess,
      title: 'Review Legal & Contractual Thresholds',
      description:
          'Check applicable privacy laws, industry rules, and customer contract notice terms.',
      rationale:
          'Different laws and enterprise contracts set distinct reporting deadlines and recipients.',
      priority: ActionPriority.critical,
      dueWindow: 'Within 24 hrs',
      actionSteps: <String>[
        'Confirm applicable jurisdictions (e.g., GDPR, local privacy acts).',
        'Check enterprise customer SLAs requiring breach notice.',
        'Consult your privacy officer or legal advisor on reporting obligations.',
      ],
    ),

    // ── PHASE 4: NOTIFY & COMMUNICATE ────────────────────────────────────────
    ChecklistItem(
      id: 'chk-not-1',
      phase: BreachPhase.notify,
      title: 'Brief Leadership & Privacy Contacts',
      description:
          'Deliver a concise factual summary to decision-makers, legal, and support leads.',
      rationale:
          'Prevents conflicting external statements and unlocks approval for urgent fixes or notices.',
      priority: ActionPriority.high,
      dueWindow: 'Within 24 hrs',
      actionSteps: <String>[
        'Share a 1-page timeline: what happened, what is contained, next steps.',
        'Identify who has authority to approve external notices.',
        'Prepare short FAQ talking points for front-line support staff.',
      ],
    ),
    ChecklistItem(
      id: 'chk-not-2',
      phase: BreachPhase.notify,
      title: 'Prepare Regulator Notification (72-Hr Check)',
      description:
          'Draft and submit the official supervisory authority notice if the breach meets reporting thresholds.',
      rationale:
          'Late or omitted regulatory reporting is one of the most common compliance failures.',
      priority: ActionPriority.critical,
      dueWindow: 'Within 72 hrs',
      actionSteps: <String>[
        'Include nature of breach, data categories, and approximate count.',
        'Provide contact details for your privacy officer or lead.',
        'Submit initial report on time; note if follow-up details are pending.',
      ],
    ),
    ChecklistItem(
      id: 'chk-not-3',
      phase: BreachPhase.notify,
      title: 'Draft Clear User Notice & Protection Tips',
      description:
          'Write plain-English guidance for affected people if risk to them is significant.',
      rationale:
          'Honest, actionable alerts help people spot scams and protect their accounts right away.',
      priority: ActionPriority.critical,
      dueWindow: 'Without undue delay',
      actionSteps: <String>[
        'Explain what happened and what personal data was involved simply.',
        'Give concrete protective steps (reset passwords, watch for phishing).',
        'Include a real support email or contact channel for questions.',
      ],
    ),
    ChecklistItem(
      id: 'chk-not-4',
      phase: BreachPhase.notify,
      title: 'Set Up Support & Inquiry Handling',
      description:
          'Assign a trained point of contact to respond promptly to user questions and rights requests.',
      rationale:
          'Data subjects may exercise access, deletion, or complaint rights immediately after notice.',
      priority: ActionPriority.medium,
      dueWindow: 'Before sending notice',
      actionSteps: <String>[
        'Brief support staff on approved facts and escalation rules.',
        'Track incoming user questions and privacy rights requests.',
        'Reply promptly and verify identity before sharing account details.',
      ],
    ),

    // ── PHASE 5: RECOVER & REVIEW ────────────────────────────────────────────
    ChecklistItem(
      id: 'chk-rec-1',
      phase: BreachPhase.recover,
      title: 'Record Incident in the Breach Register',
      description:
          'Document full facts, timestamps, decisions, and reasoning — even if no external report was sent.',
      rationale:
          'Written records prove accountability if an auditor or regulator reviews the incident later.',
      priority: ActionPriority.high,
      dueWindow: 'Within 7 days',
      actionSteps: <String>[
        'Log timeline, scope, containment steps, and final risk assessment.',
        'Record why regulator or user notice was or was not required.',
        'Attach copies of any notices sent and submission receipts.',
      ],
    ),
    ChecklistItem(
      id: 'chk-rec-2',
      phase: BreachPhase.recover,
      title: 'Fix Root Cause & Verify Backups',
      description:
          'Patch the underlying vulnerability, strengthen access controls, and test clean recovery.',
      rationale:
          'Preventing repeat incidents protects users and fulfills ongoing security obligations.',
      priority: ActionPriority.high,
      dueWindow: 'Within 14 days',
      actionSteps: <String>[
        'Enable MFA, tighten least-privilege permissions, or apply patches.',
        'Confirm backups are intact, clean, and restorable.',
        'Set alerts to catch similar misconfigurations early.',
      ],
    ),
    ChecklistItem(
      id: 'chk-rec-3',
      phase: BreachPhase.recover,
      title: 'Run Lessons-Learned Debrief & Training',
      description:
          'Hold a blameless team review and update your breach playbook with concrete improvements.',
      rationale:
          'Awareness fades unless checklists and staff habits improve after every near-miss or incident.',
      priority: ActionPriority.medium,
      dueWindow: 'Within 30 days',
      actionSteps: <String>[
        'Review what slowed detection, containment, or communication.',
        'Update outdated contact lists, templates, and checklist steps.',
        'Share key takeaways in a brief team awareness refresher.',
      ],
    ),
  ];

  static List<ChecklistItem> byPhase(BreachPhase phase) {
    return items.where((ChecklistItem item) => item.phase == phase).toList();
  }
}
