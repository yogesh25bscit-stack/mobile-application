import '../models/legal_concept.dart';

/// Plain-English educational content covering data breach legal awareness.
/// Aligned with common global privacy principles (e.g., GDPR-style duties)
/// for awareness and learning — not formal legal advice.
class LegalContent {
  LegalContent._();

  static const List<LegalConcept> entries = <LegalConcept>[
    // ── DEFINITIONS ──────────────────────────────────────────────────────────
    LegalConcept(
      id: 'def-data-breach',
      category: LegalCategory.definition,
      title: 'Personal Data Breach',
      summary:
          'A security incident that leads to accidental or unlawful loss, alteration, disclosure, or access to personal data.',
      details:
          'A breach is not only a cyberattack or hacker intrusion. It also includes sending a confidential spreadsheet to the wrong recipient, losing an unencrypted laptop, or accidentally deleting customer records without a backup.',
      example:
          'An employee emails an unencrypted list of customer phone numbers to an external vendor by mistake.',
      whyItMatters:
          'Recognizing a breach quickly starts the clock on containment, risk assessment, and legal notification duties.',
    ),
    LegalConcept(
      id: 'def-personal-data',
      category: LegalCategory.definition,
      title: 'Personal Data',
      summary:
          'Any information that relates to an identified or identifiable living person.',
      details:
          'This includes obvious identifiers such as names, emails, and ID numbers, as well as online identifiers like IP addresses, device IDs, or location logs when they can be linked back to a person.',
      example:
          'A customer profile containing a full name, home address, and order history.',
      whyItMatters:
          'Only incidents involving personal data trigger most data breach notification laws.',
    ),
    LegalConcept(
      id: 'def-sensitive-data',
      category: LegalCategory.definition,
      title: 'Sensitive / Special Category Data',
      summary:
          'Higher-risk personal data that can cause serious harm if exposed.',
      details:
          'Examples typically include health records, biometric traits, racial or ethnic origin, religious beliefs, financial account credentials, and children’s data. Laws generally require stronger safeguards and stricter breach scrutiny for this category.',
      example:
          'Medical diagnosis reports or scanned government IDs stored on a shared drive.',
      whyItMatters:
          'Exposing sensitive data significantly raises the likelihood of harm and the urgency to notify affected people.',
    ),
    LegalConcept(
      id: 'def-controller',
      category: LegalCategory.definition,
      title: 'Data Controller',
      summary:
          'The organization or person that decides why and how personal data is collected and used.',
      details:
          'Even if a third-party cloud vendor stores the data, the controller remains primarily responsible for compliance, security oversight, and notifying authorities when a breach occurs.',
      example:
          'A clinic deciding to collect patient contact details for appointment reminders.',
      whyItMatters:
          'The controller holds legal responsibility for timely breach reporting and user communication.',
    ),
    LegalConcept(
      id: 'def-processor',
      category: LegalCategory.definition,
      title: 'Data Processor',
      summary:
          'A service provider that handles personal data strictly on behalf of a controller.',
      details:
          'Common processors include payroll platforms, email delivery services, analytics tools, and cloud hosting providers. Processors must inform the controller without undue delay if they discover a breach.',
      example:
          'A cloud backup company hosting encrypted customer files for an online store.',
      whyItMatters:
          'Clear contracts ensure processors alert you fast enough to meet statutory reporting deadlines.',
    ),
    LegalConcept(
      id: 'def-data-subject',
      category: LegalCategory.definition,
      title: 'Data Subject',
      summary:
          'The individual person whose personal data is collected, stored, or exposed.',
      details:
          'Customers, employees, students, patients, and website visitors are all data subjects with legal rights over how their personal information is protected and handled.',
      example:
          'A student whose email and grade record are stored in a university portal.',
      whyItMatters:
          'Breach response exists primarily to protect data subjects from fraud, distress, and misuse.',
    ),
    LegalConcept(
      id: 'def-supervisory-authority',
      category: LegalCategory.definition,
      title: 'Supervisory Authority / Regulator',
      summary:
          'The independent public body responsible for enforcing data protection laws.',
      details:
          'Depending on your country or region, this may be a Data Protection Authority, Information Commissioner, Privacy Commissioner, or sectoral regulator.',
      example:
          'Submitting an official breach notification form to your national privacy regulator.',
      whyItMatters:
          'Failing to notify the regulator when required can lead to formal investigations and penalties.',
    ),
    LegalConcept(
      id: 'def-72-hour-rule',
      category: LegalCategory.definition,
      title: '72-Hour Notification Window',
      summary:
          'A widely adopted benchmark requiring controllers to report qualifying breaches within 72 hours of becoming aware.',
      details:
          'You do not need every final forensic detail before reporting. Many laws allow submitting an initial notice with known facts and following up in phases as the investigation progresses.',
      example:
          'Logging awareness on Monday at 10:00 AM and sending an initial regulatory report before Thursday at 10:00 AM.',
      whyItMatters:
          'Waiting for a 100% complete investigation often causes teams to miss legal deadlines.',
    ),
    LegalConcept(
      id: 'def-containment',
      category: LegalCategory.definition,
      title: 'Containment',
      summary:
          'Immediate actions taken to stop ongoing unauthorized access or further data loss.',
      details:
          'Containment focuses on stabilizing the situation without destroying evidence needed to investigate what happened.',
      example:
          'Revoking compromised API keys, resetting exposed passwords, and isolating an infected device from Wi-Fi.',
      whyItMatters:
          'Fast containment limits real-world harm and demonstrates responsible incident handling.',
    ),
    LegalConcept(
      id: 'def-root-cause',
      category: LegalCategory.definition,
      title: 'Root Cause Analysis',
      summary:
          'The structured review that identifies why a breach happened and how to prevent a repeat.',
      details:
          'Rather than blaming individuals, root cause analysis checks weak controls, missing patches, unclear access rules, or outdated training.',
      example:
          'Discovering an open storage bucket lacked default encryption and automated permission alerts.',
      whyItMatters:
          'Regulators expect organizations to fix underlying gaps—not just patch symptoms.',
    ),

    // ── RIGHTS ───────────────────────────────────────────────────────────────
    LegalConcept(
      id: 'right-informed',
      category: LegalCategory.right,
      title: 'Right to Be Informed',
      summary:
          'People have the right to clear, plain-language notice when a breach creates high risk to them.',
      details:
          'Notices should explain what happened, which categories of data were affected, likely consequences, who to contact for help, and concrete steps individuals can take to protect themselves.',
      example:
          'Receiving a concise email explaining exposed contact info and advising password resets—without confusing jargon.',
      whyItMatters:
          'Timely, honest updates let people act before fraudsters misuse their details.',
    ),
    LegalConcept(
      id: 'right-access',
      category: LegalCategory.right,
      title: 'Right of Access',
      summary:
          'Individuals can ask what personal data an organization holds about them and how it is used.',
      details:
          'After a breach, affected people may request confirmation of whether their account or records were included and ask for a copy of their stored data.',
      example:
          'Submitting a written request asking a company to confirm which fields were affected in your account.',
      whyItMatters:
          'Transparency empowers individuals to verify their personal risk accurately.',
    ),
    LegalConcept(
      id: 'right-rectification',
      category: LegalCategory.right,
      title: 'Right to Rectification',
      summary:
          'People can ask to correct inaccurate or incomplete personal data.',
      details:
          'If a breach involved unauthorized alteration of records, individuals have the right to have wrong entries repaired promptly.',
      example:
          'Requesting correction of a bank payout address or phone number modified during an account takeover.',
      whyItMatters:
          'Restoring accurate records prevents ongoing billing, delivery, or identity errors.',
    ),
    LegalConcept(
      id: 'right-erasure',
      category: LegalCategory.right,
      title: 'Right to Erasure',
      summary:
          'In many situations, individuals can request deletion of personal data that is no longer needed.',
      details:
          'While legal retention rules may apply to certain records (such as tax invoices), unnecessary copies should be permanently removed upon valid request.',
      example:
          'Deleting an inactive account after a security incident when no legal obligation requires keeping it.',
      whyItMatters:
          'Removing unneeded personal data reduces future breach exposure.',
    ),
    LegalConcept(
      id: 'right-restrict',
      category: LegalCategory.right,
      title: 'Right to Restrict Processing',
      summary:
          'Individuals can ask an organization to pause using their data while a dispute or breach check is underway.',
      details:
          'Restricted data may still be stored securely, but it should not be shared, analyzed, or processed for marketing until the issue is resolved.',
      example:
          'Flagging a customer profile as frozen while investigating suspicious login activity.',
      whyItMatters:
          'Gives affected people immediate breathing room while facts are verified.',
    ),
    LegalConcept(
      id: 'right-complaint',
      category: LegalCategory.right,
      title: 'Right to Lodge a Complaint',
      summary:
          'Anyone who believes their data rights were mishandled can report the issue to a privacy regulator.',
      details:
          'Affected individuals may also seek legal remedies depending on local law if an organization acted negligently or failed to communicate.',
      example:
          'Filing an online complaint with a data protection authority after receiving no response to a breach inquiry.',
      whyItMatters:
          'Encourages organizations to take every breach inquiry seriously and document fair responses.',
    ),

    // ── RESPONSIBILITIES ─────────────────────────────────────────────────────
    LegalConcept(
      id: 'resp-safeguards',
      category: LegalCategory.responsibility,
      title: 'Maintain Appropriate Safeguards',
      summary:
          'Use practical technical and organizational protections before an incident happens.',
      details:
          'Core safeguards include encryption, strong access control, multi-factor authentication (MFA), regular backups, software patching, and staff security awareness.',
      example:
          'Enforcing MFA for all admin accounts and restricting spreadsheet access to need-to-know roles.',
      whyItMatters:
          'Preventive safeguards drastically shrink the odds and severity of a breach.',
    ),
    LegalConcept(
      id: 'resp-detect-contain',
      category: LegalCategory.responsibility,
      title: 'Detect & Contain Promptly',
      summary:
          'Act immediately once a suspected incident is spotted to stop further exposure.',
      details:
          'Assign clear ownership inside your team, isolate affected systems, revoke compromised tokens, and preserve logs so investigators can establish an accurate timeline.',
      example:
          'Suspending a compromised email account within minutes instead of waiting until the next workday.',
      whyItMatters:
          'Speedy containment shows due diligence and limits damage to users.',
    ),
    LegalConcept(
      id: 'resp-assess-risk',
      category: LegalCategory.responsibility,
      title: 'Assess Risk & Severity Objectively',
      summary:
          'Evaluate what data was involved, how many people are affected, and the real-world harm possible.',
      details:
          'Check whether exposed data was strongly encrypted, whether backups exist, and whether attackers could commit identity theft, financial fraud, or reputational harm.',
      example:
          'Distinguishing a lost encrypted USB drive with a strong key from an exposed plaintext password list.',
      whyItMatters:
          'Your risk score determines whether regulator and individual notifications are legally required.',
    ),
    LegalConcept(
      id: 'resp-notify-authority',
      category: LegalCategory.responsibility,
      title: 'Notify Regulators on Time',
      summary:
          'Report qualifying breaches to the relevant supervisory authority within statutory deadlines.',
      details:
          'Include incident summary, categories and approximate count of affected records, contact point details, likely impact, and actions already taken to contain the issue.',
      example:
          'Filing an initial report inside 72 hours and sending an updated forensic summary later.',
      whyItMatters:
          'Prompt transparency lowers regulatory risk and builds institutional trust.',
    ),
    LegalConcept(
      id: 'resp-notify-people',
      category: LegalCategory.responsibility,
      title: 'Inform Affected Individuals Clearly',
      summary:
          'Communicate honestly and promptly when a breach poses a high risk to people.',
      details:
          'Avoid burying facts in legal jargon. Tell people exactly what happened, what they should do right now (like changing passwords or watching statements), and how to reach support.',
      example:
          'Sending a plain-English alert with a dedicated help email and step-by-step account protection tips.',
      whyItMatters:
          'Clear guidance helps individuals prevent secondary scams and phishing.',
    ),
    LegalConcept(
      id: 'resp-document',
      category: LegalCategory.responsibility,
      title: 'Keep a Complete Breach Register',
      summary:
          'Document every data breach—even minor ones that do not require external reporting.',
      details:
          'Record the discovery timestamp, facts, affected data, risk reasoning, containment actions, notification decisions, and lessons learned.',
      example:
          'Logging an accidental email sent to the wrong person, the recall confirmation, and why no regulator report was needed.',
      whyItMatters:
          'Accountability requires written proof if a regulator ever asks how you decided what to report.',
    ),

    // ── RESPONSE GUIDANCE ────────────────────────────────────────────────────
    LegalConcept(
      id: 'guide-1',
      category: LegalCategory.guidance,
      stepNumber: 1,
      title: 'Detect & Verify the Incident',
      summary:
          'Confirm whether an unusual alert or report truly involves personal data.',
      details:
          'Write down the exact date and time you became aware, name an incident lead, and gather basic facts without jumping to conclusions or spreading rumors.',
      example:
          'A team member flags a suspicious login alert; IT verifies unusual downloads from an unknown location.',
      whyItMatters:
          'The discovery timestamp anchors all legal reporting deadlines.',
    ),
    LegalConcept(
      id: 'guide-2',
      category: LegalCategory.guidance,
      stepNumber: 2,
      title: 'Contain & Preserve Evidence',
      summary:
          'Stop the leak immediately while keeping logs and snapshots intact.',
      details:
          'Change credentials, disable compromised accounts, turn off public sharing links, and isolate infected machines. Do not wipe logs before saving copies.',
      example:
          'Revoking a leaked cloud token and exporting server access logs to read-only storage.',
      whyItMatters:
          'Destroying logs makes it nearly impossible to prove what happened or who was affected.',
    ),
    LegalConcept(
      id: 'guide-3',
      category: LegalCategory.guidance,
      stepNumber: 3,
      title: 'Assess Risk & Legal Scope',
      summary:
          'Identify affected individuals, data types, encryption status, and likely harm.',
      details:
          'List which jurisdictions apply, review contracts with third-party vendors, and consult legal counsel or your privacy officer on notification thresholds.',
      example:
          'Confirming 120 customer emails were exposed without passwords or payment info.',
      whyItMatters:
          'Accurate scoping keeps notifications honest, focused, and compliant.',
    ),
    LegalConcept(
      id: 'guide-4',
      category: LegalCategory.guidance,
      stepNumber: 4,
      title: 'Notify & Communicate',
      summary:
          'Brief leadership, notify regulators if required, and guide affected individuals.',
      details:
          'Prepare one consistent factual message so support teams, regulators, and users hear accurate, non-conflicting updates.',
      example:
          'Sending a clear email to affected customers explaining the incident and warning about phishing follow-ups.',
      whyItMatters:
          'Calm, accurate communication reduces panic and limits reputational harm.',
    ),
    LegalConcept(
      id: 'guide-5',
      category: LegalCategory.guidance,
      stepNumber: 5,
      title: 'Recover, Fix & Learn',
      summary:
          'Restore normal operations safely, close the root gap, and update your response plan.',
      details:
          'Verify backups are clean, roll out preventive fixes (like MFA or stricter permissions), record everything in your breach log, and run a brief team debrief.',
      example:
          'Scheduling a 30-minute review meeting and adding automated public-link alerts across cloud folders.',
      whyItMatters:
          'Turning lessons into action makes your next response faster and prevents repeat incidents.',
    ),
  ];

  static List<LegalConcept> byCategory(LegalCategory category) {
    return entries
        .where((LegalConcept entry) => entry.category == category)
        .toList();
  }

  static const List<String> quickTips = <String>[
    'Start your incident clock immediately: record the exact date and time a breach is first confirmed.',
    'Contain first, investigate second — revoke compromised keys and disable public links without wiping logs.',
    'You do not need every forensic answer before filing an initial 72-hour notification; phased updates are normal.',
    'Always log minor breaches internally too, including the plain reason if no external report was needed.',
    'Encryption can dramatically lower harm risk — document whether exposed devices or files were encrypted.',
  ];
}
