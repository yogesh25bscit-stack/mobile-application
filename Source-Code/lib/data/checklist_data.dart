import '../models/checklist_item.dart';

/// Structured 14-question Data Breach Response Checklist across 7 categories.
class ChecklistData {
  ChecklistData._();

  static const List<ChecklistItem> items = <ChecklistItem>[
    // ── 1. IDENTIFICATION ────────────────────────────────────────────────────
    ChecklistItem(
      id: 'chk-id-1',
      phase: BreachPhase.identification,
      question: 'Has the data breach been identified and logged with an exact discovery time?',
      title: 'Identify & Log Breach Discovery Time',
      guidance:
          'Determine whether unauthorized access, disclosure, loss, or alteration of personal information has occurred, and record when you first became aware.',
      priority: ActionPriority.high,
      priorityReason:
          'High priority because an accurate discovery timestamp anchors your entire response timeline and any applicable reporting windows.',
      suggestedNextStep:
          'Create a dated incident record noting the exact time, affected system, and who discovered the issue.',
      actionSteps: <String>[
        'Open a dedicated, access-restricted incident log entry.',
        'Record the exact date, time, and source of the alert.',
        'Save the original alert email or screenshot unmodified.',
      ],
    ),
    ChecklistItem(
      id: 'chk-id-2',
      phase: BreachPhase.identification,
      question: 'Has an incident coordinator been assigned to oversee the response?',
      title: 'Assign an Incident Response Coordinator',
      guidance:
          'Designate one clear person (and a backup) to coordinate technical checks, documentation, and communication.',
      priority: ActionPriority.medium,
      priorityReason:
          'Medium priority because clear ownership prevents duplicated effort and missed follow-up steps.',
      suggestedNextStep:
          'Name one lead coordinator and set up a private team channel for status updates.',
      actionSteps: <String>[
        'Assign a primary coordinator and backup contact.',
        'Create a restricted communication channel for responders.',
        'Agree on brief check-in intervals until contained.',
      ],
    ),

    // ── 2. CONTAINMENT ───────────────────────────────────────────────────────
    ChecklistItem(
      id: 'chk-con-1',
      phase: BreachPhase.containment,
      question: 'Has the breach been contained to stop further unauthorized access or exposure?',
      title: 'Contain Ongoing Unauthorized Exposure',
      guidance:
          'Take appropriate steps to prevent further unauthorized access or exposure, such as revoking credentials, closing public links, or isolating devices.',
      priority: ActionPriority.high,
      priorityReason:
          'High priority because uncontained access allows additional personal data to be exposed or altered.',
      suggestedNextStep:
          'Revoke compromised passwords/tokens, disable unintended public sharing links, and isolate affected devices.',
      actionSteps: <String>[
        'Reset compromised credentials and invalidate active sessions.',
        'Turn off unintended public folder or link permissions.',
        'Disconnect affected devices from Wi-Fi or internal networks.',
      ],
    ),
    ChecklistItem(
      id: 'chk-con-2',
      phase: BreachPhase.containment,
      question: 'Have third-party vendors or hosting providers been alerted if their systems are involved?',
      title: 'Coordinate Containment with Involved Vendors',
      guidance:
          'If a cloud service, email provider, or external processor handles the affected system, notify their security contact promptly.',
      priority: ActionPriority.medium,
      priorityReason:
          'Medium priority because external service providers may hold logs or controls needed to close the exposure.',
      suggestedNextStep:
          'Contact the vendor’s security support channel and request confirmation that the exposure path is closed.',
      actionSteps: <String>[
        'Locate vendor security or support contact details.',
        'Share minimal necessary facts via a secure channel.',
        'Request written confirmation and relevant access logs.',
      ],
    ),

    // ── 3. INVESTIGATION ─────────────────────────────────────────────────────
    ChecklistItem(
      id: 'chk-inv-1',
      phase: BreachPhase.investigation,
      question: 'Have system logs and forensic evidence been preserved before cleanup?',
      title: 'Preserve Access Logs & Incident Evidence',
      guidance:
          'Export read-only copies of authentication, server, and cloud access logs before they rotate or get overwritten.',
      priority: ActionPriority.high,
      priorityReason:
          'High priority because erased or rotated logs make it impossible to verify what data was accessed or who was affected.',
      suggestedNextStep:
          'Export relevant authentication and audit logs into restricted, read-only storage immediately.',
      actionSteps: <String>[
        'Copy sign-in, server, and file-access logs before rotation.',
        'Avoid wiping affected devices until key evidence is saved.',
        'Store preserved logs in a restricted, tamper-evident folder.',
      ],
    ),
    ChecklistItem(
      id: 'chk-inv-2',
      phase: BreachPhase.investigation,
      question: 'Has the root cause of the incident been investigated?',
      title: 'Investigate Root Cause of the Incident',
      guidance:
          'Determine how the breach occurred—such as a phishing email, misconfigured permission, stolen token, or unpatched software.',
      priority: ActionPriority.medium,
      priorityReason:
          'Medium priority because fixing symptoms without finding the root cause leaves the same gap open.',
      suggestedNextStep:
          'Trace the entry point in preserved logs and document the weakness that allowed the incident.',
      actionSteps: <String>[
        'Review preserved logs around the suspected entry time.',
        'Identify whether human error, credentials, or misconfiguration caused it.',
        'Document the confirmed cause in your internal incident log.',
      ],
    ),

    // ── 4. IMPACT ASSESSMENT ─────────────────────────────────────────────────
    ChecklistItem(
      id: 'chk-imp-1',
      phase: BreachPhase.impactAssessment,
      question: 'Has the impact on affected individuals, data types, and systems been assessed?',
      title: 'Assess Affected Data, Systems & People',
      guidance:
          'Identify which personal data categories (contact, ID, financial, health) were involved, roughly how many people are affected, and which systems were touched.',
      priority: ActionPriority.high,
      priorityReason:
          'High priority because knowing what data and how many people are affected drives protective and communication decisions.',
      suggestedNextStep:
          'List the affected data types, estimate the number of individuals, and note whether sensitive data is involved.',
      actionSteps: <String>[
        'List affected files, databases, or mailboxes.',
        'Categorize exposed personal data (contact vs. sensitive records).',
        'Estimate the count and regions of affected individuals.',
      ],
    ),
    ChecklistItem(
      id: 'chk-imp-2',
      phase: BreachPhase.impactAssessment,
      question: 'Has encryption status and realistic likelihood of harm been evaluated?',
      title: 'Evaluate Encryption & Likelihood of Harm',
      guidance:
          'Check whether exposed files or devices were strongly encrypted and assess realistic risks such as phishing, identity theft, or service disruption.',
      priority: ActionPriority.medium,
      priorityReason:
          'Medium priority because encryption and harm likelihood directly influence risk severity and next steps.',
      suggestedNextStep:
          'Verify whether encryption keys remained safe and document realistic harm scenarios for affected people.',
      actionSteps: <String>[
        'Confirm if affected devices or files used strong encryption.',
        'Verify that decryption keys were not exposed alongside data.',
        'Document realistic risks (phishing, fraud, or distress).',
      ],
    ),

    // ── 5. NOTIFICATION ──────────────────────────────────────────────────────
    ChecklistItem(
      id: 'chk-not-1',
      phase: BreachPhase.notification,
      question: 'Have applicable legal, regulatory, and contractual notification requirements been reviewed?',
      title: 'Review Notification Requirements with Advisors',
      guidance:
          'Determine whether privacy regulators, contractual partners, or leadership must be notified. Deadlines and thresholds depend on your jurisdiction.',
      priority: ActionPriority.high,
      priorityReason:
          'High priority because missing applicable legal or contractual notice obligations can increase harm and regulatory exposure.',
      suggestedNextStep:
          'Consult your privacy contact or qualified legal counsel to verify which notifications apply in your jurisdiction.',
      actionSteps: <String>[
        'Brief leadership and your privacy or legal contact with confirmed facts.',
        'Check applicable regional privacy laws and customer contracts.',
        'Document the decision and reasoning whether to notify.',
      ],
    ),
    ChecklistItem(
      id: 'chk-not-2',
      phase: BreachPhase.notification,
      question: 'Has plain-language guidance been prepared for affected individuals (if notification is needed)?',
      title: 'Prepare Clear User Notice & Protection Tips',
      guidance:
          'When individuals need to be informed, provide clear, jargon-free facts, protective steps they can take, and a real support contact.',
      priority: ActionPriority.medium,
      priorityReason:
          'Medium priority because timely, understandable updates help people protect their accounts and spot phishing scams.',
      suggestedNextStep:
          'Draft a short, plain-English notice explaining what happened, what data was involved, and how users can stay safe.',
      actionSteps: <String>[
        'Avoid legal jargon; state confirmed facts simply.',
        'Include concrete user actions (password reset, watch for phishing).',
        'Provide a dedicated support email or help channel.',
      ],
    ),

    // ── 6. RECOVERY ──────────────────────────────────────────────────────────
    ChecklistItem(
      id: 'chk-rec-1',
      phase: BreachPhase.recovery,
      question: 'Have affected systems been safely restored from verified clean backups?',
      title: 'Restore Systems Safely from Clean Backups',
      guidance:
          'Verify backups are uncorrupted, restore affected services safely, and confirm credentials and permissions are clean before resuming normal use.',
      priority: ActionPriority.high,
      priorityReason:
          'High priority because restoring unverified or unpatched systems risks immediate re-exposure.',
      suggestedNextStep:
          'Verify backup integrity in a safe environment and rotate shared secrets before bringing systems back online.',
      actionSteps: <String>[
        'Scan and test backup snapshots before restoring.',
        'Rotate any shared service credentials or API keys.',
        'Monitor restored services closely for unusual activity.',
      ],
    ),
    ChecklistItem(
      id: 'chk-rec-2',
      phase: BreachPhase.recovery,
      question: 'Has the incident been recorded in an internal breach register?',
      title: 'Record Incident in Internal Breach Register',
      guidance:
          'Document the full timeline, facts, risk reasoning, containment actions, and notification decisions—even for minor incidents.',
      priority: ActionPriority.low,
      priorityReason:
          'Low operational urgency once stabilized, but important for accountability and future audits.',
      suggestedNextStep:
          'Complete a concise entry in your internal breach register summarizing facts, actions, and lessons.',
      actionSteps: <String>[
        'Log discovery time, scope, and containment steps.',
        'Record notification decisions and supporting reasoning.',
        'Archive copies of any notices sent.',
      ],
    ),

    // ── 7. PREVENTION ────────────────────────────────────────────────────────
    ChecklistItem(
      id: 'chk-pre-1',
      phase: BreachPhase.prevention,
      question: 'Have technical safeguards (such as MFA, patches, or stricter access) been updated to fix the gap?',
      title: 'Apply Technical Fixes & Harden Safeguards',
      guidance:
          'Close the underlying security gap by enabling multi-factor authentication (MFA), tightening access permissions, or applying software updates.',
      priority: ActionPriority.medium,
      priorityReason:
          'Medium priority because closing the root technical gap prevents a repeat of the same incident.',
      suggestedNextStep:
          'Enable MFA on sensitive accounts, tighten folder permissions, and apply pending security patches.',
      actionSteps: <String>[
        'Enforce MFA and least-privilege access rules.',
        'Apply missing OS, app, or dependency security patches.',
        'Add alerts for unusual logins or public link sharing.',
      ],
    ),
    ChecklistItem(
      id: 'chk-pre-2',
      phase: BreachPhase.prevention,
      question: 'Has a post-incident review and staff awareness refresher been scheduled?',
      title: 'Run Post-Incident Review & Team Refresher',
      guidance:
          'Hold a brief, blameless review of what slowed or helped the response and update your playbook and team awareness training.',
      priority: ActionPriority.low,
      priorityReason:
          'Low immediate urgency, but essential for long-term team readiness and continuous improvement.',
      suggestedNextStep:
          'Schedule a 20-minute team debrief and update your breach response contacts and checklist.',
      actionSteps: <String>[
        'Identify what worked well and what caused delays.',
        'Update outdated contact lists and response playbooks.',
        'Share key takeaways in a short team awareness refresher.',
      ],
    ),
  ];

  static List<ChecklistItem> byPhase(BreachPhase phase) {
    return items.where((ChecklistItem item) => item.phase == phase).toList();
  }
}
