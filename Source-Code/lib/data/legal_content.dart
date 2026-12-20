import '../models/legal_concept.dart';

/// Plain-English educational content covering all 7 Legal Awareness categories.
/// General awareness is clearly distinguished from jurisdiction-specific rules.
class LegalContent {
  LegalContent._();

  static const List<LegalConcept> entries = <LegalConcept>[
    // ── 1. UNDERSTANDING DATA BREACHES ──────────────────────────────────────
    LegalConcept(
      id: 'und-what-is',
      category: LegalCategory.understanding,
      title: 'What Is a Personal Data Breach?',
      summary:
          'A security incident leading to accidental or unlawful loss, alteration, disclosure, or unauthorized access to personal data.',
      details:
          'A data breach is not always caused by external hackers. Everyday mistakes—such as emailing a spreadsheet to the wrong recipient, leaving an unlocked laptop in a public place, or accidentally deleting records without backups—can also qualify.',
      example:
          'An employee attaches a customer contact list instead of a blank template to an external email.',
      whyItMatters:
          'Recognizing an incident early lets teams contain exposure before harm spreads.',
    ),
    LegalConcept(
      id: 'und-not-only-cyber',
      category: LegalCategory.understanding,
      title: 'Security Incident vs. Data Breach',
      summary:
          'Every data breach is a security incident, but not every security incident involves personal data.',
      details:
          'If a public marketing brochure is defaced or a non-personal test server goes offline briefly, it is an IT security incident. It becomes a personal data breach only when identifiable personal information is compromised.',
      example:
          'A brief outage on a static company homepage with no user database attached is an incident, not a data breach.',
      whyItMatters:
          'Distinguishing the two prevents panic while ensuring real personal data risks get immediate focus.',
    ),
    LegalConcept(
      id: 'und-common-causes',
      category: LegalCategory.understanding,
      title: 'Why Data Breaches Happen',
      summary:
          'Most breaches trace back to human error, stolen credentials, misconfigured cloud settings, or unpatched software.',
      details:
          'Phishing emails, reused passwords without multi-factor authentication (MFA), overly broad folder permissions, and lost unencrypted devices are among the most frequent root causes.',
      example:
          'A shared cloud folder containing HR forms is accidentally set to "Anyone with the link can view."',
      whyItMatters:
          'Knowing common causes helps organizations focus on practical, high-impact safeguards.',
    ),

    // ── 2. TYPES OF DATA BREACHES ───────────────────────────────────────────
    LegalConcept(
      id: 'type-confidentiality',
      category: LegalCategory.types,
      title: 'Confidentiality Breach',
      summary:
          'Unauthorized or accidental disclosure of, or access to, personal data.',
      details:
          'Occurs when people who should not see personal information gain access—whether through a cyber intrusion, a stolen device, or a misdirected email.',
      example:
          'An unauthorized third party downloads a database of customer emails and phone numbers.',
      whyItMatters:
          'Exposed personal details can be used for phishing, impersonation, or identity theft.',
    ),
    LegalConcept(
      id: 'type-integrity',
      category: LegalCategory.types,
      title: 'Integrity Breach',
      summary:
          'Unauthorized or accidental alteration of personal data.',
      details:
          'Occurs when stored personal records are changed, corrupted, or tampered with, making them inaccurate or unreliable.',
      example:
          'An attacker logs into an account portal and alters payout bank details or contact addresses.',
      whyItMatters:
          'Altered records can misdirect payments, medical instructions, or legal notices.',
    ),
    LegalConcept(
      id: 'type-availability',
      category: LegalCategory.types,
      title: 'Availability Breach',
      summary:
          'Accidental or unauthorized loss of access to, or destruction of, personal data.',
      details:
          'Even if no data is stolen, permanently losing access to essential records (for example, via ransomware encryption without working backups) counts as an availability breach.',
      example:
          'Ransomware locks a clinic’s appointment and patient records for several days.',
      whyItMatters:
          'Loss of critical records can disrupt essential services and cause serious harm to individuals.',
    ),

    // ── 3. IMPORTANT LEGAL DEFINITIONS ──────────────────────────────────────
    LegalConcept(
      id: 'def-personal-data',
      category: LegalCategory.definitions,
      title: 'Personal Data',
      summary:
          'Any information relating to an identified or identifiable living person.',
      details:
          'Includes names, email addresses, phone numbers, government IDs, and online identifiers like IP addresses or device IDs when they can be linked to an individual.',
      example:
          'A user profile pairing a full name with a home address and order history.',
      whyItMatters:
          'Data breach rules generally apply when personal data—not purely anonymous statistics—is affected.',
      jurisdictionNote:
          'Exact legal definitions of "personal data" or "personally identifiable information (PII)" vary by country and state.',
    ),
    LegalConcept(
      id: 'def-sensitive-data',
      category: LegalCategory.definitions,
      title: 'Sensitive / Special Category Data',
      summary:
          'Higher-risk personal data that can cause severe harm if exposed.',
      details:
          'Commonly covers health records, biometric identifiers, financial credentials, racial or ethnic origin, religious beliefs, and children’s data.',
      example:
          'Medical test reports or scanned national IDs stored in an unprotected folder.',
      whyItMatters:
          'Breaches involving sensitive data carry higher risk and typically require stricter safeguards and faster action.',
      jurisdictionNote:
          'Which categories count as "sensitive" depends on the applicable privacy law.',
    ),
    LegalConcept(
      id: 'def-controller-processor',
      category: LegalCategory.definitions,
      title: 'Data Controller vs. Data Processor',
      summary:
          'The controller decides why and how data is used; the processor handles data on the controller’s behalf.',
      details:
          'For instance, a business collecting customer orders is the controller, while its cloud hosting or email vendor is a processor. Processors generally must alert controllers promptly if they spot a breach.',
      example:
          'A payroll provider (processor) notifies an employer (controller) after detecting unauthorized access to payroll files.',
      whyItMatters:
          'Knowing your role clarifies who communicates with regulators and affected individuals.',
      jurisdictionNote:
          'Some jurisdictions use different terms such as "Business" and "Service Provider" or "Data Fiduciary."',
    ),
    LegalConcept(
      id: 'def-data-subject',
      category: LegalCategory.definitions,
      title: 'Data Subject',
      summary:
          'The individual person whose personal data is collected, stored, or affected.',
      details:
          'Customers, employees, students, patients, and website visitors are all data subjects.',
      example:
          'A student whose contact details are stored in a university portal.',
      whyItMatters:
          'Data protection practices exist primarily to safeguard individuals from harm.',
    ),
    LegalConcept(
      id: 'def-regulator',
      category: LegalCategory.definitions,
      title: 'Supervisory Authority / Regulator',
      summary:
          'The public authority responsible for overseeing and enforcing privacy and data protection laws.',
      details:
          'Depending on location, this may be a Data Protection Authority, Information Commissioner, Privacy Commissioner, or Attorney General.',
      example:
          'Submitting an official incident report to a national privacy commissioner when required by law.',
      whyItMatters:
          'Regulators issue guidance, investigate serious incidents, and enforce statutory reporting duties.',
      jurisdictionNote:
          'Reporting thresholds, forms, and deadlines differ significantly across jurisdictions.',
    ),

    // ── 4. INDIVIDUAL RIGHTS ────────────────────────────────────────────────
    LegalConcept(
      id: 'right-informed',
      category: LegalCategory.rights,
      title: 'Right to Be Informed',
      summary:
          'Individuals may have the right to clear, plain-language notice when a breach poses significant risk to them.',
      details:
          'Effective notices explain what happened, what data was involved, likely consequences, who to contact for help, and practical protective steps.',
      example:
          'Receiving a clear email advising a password change after an account database is exposed.',
      whyItMatters:
          'Timely communication enables people to act before fraudsters exploit leaked details.',
      jurisdictionNote:
          'The exact threshold for notifying individuals depends on applicable regional or sectoral law.',
    ),
    LegalConcept(
      id: 'right-access',
      category: LegalCategory.rights,
      title: 'Right of Access',
      summary:
          'Individuals can often request confirmation of what personal data an organization holds about them.',
      details:
          'Following a breach, people may ask whether their records were affected and request a copy of the personal data held.',
      example:
          'A customer writes to ask which profile fields were included in an exposed backup.',
      whyItMatters:
          'Helps individuals understand their personal exposure accurately.',
      jurisdictionNote:
          'Response timelines and verification rules depend on local privacy legislation.',
    ),
    LegalConcept(
      id: 'right-correction-deletion',
      category: LegalCategory.rights,
      title: 'Rights to Correction & Deletion',
      summary:
          'Individuals may request correction of inaccurate data or deletion of unneeded personal data.',
      details:
          'If an incident altered records (integrity breach), individuals can ask for wrong details to be fixed. Where no legal retention duty applies, unneeded accounts may be deleted.',
      example:
          'Asking a platform to restore an altered recovery email and delete an unused profile.',
      whyItMatters:
          'Prevents ongoing misuse of inaccurate records and shrinks future exposure.',
      jurisdictionNote:
          'Legal exceptions (such as tax, fraud-prevention, or audit retention laws) may apply.',
    ),
    LegalConcept(
      id: 'right-complaint',
      category: LegalCategory.rights,
      title: 'Right to Raise a Concern or Complaint',
      summary:
          'Individuals can escalate unresolved privacy concerns to an organization’s privacy contact or a regulator.',
      details:
          'Most frameworks allow people to contact an organization first and, if unsatisfied, lodge a formal inquiry or complaint with the relevant supervisory authority.',
      example:
          'Reporting an unanswered data breach inquiry to a regional privacy commissioner.',
      whyItMatters:
          'Encourages organizations to handle breach inquiries transparently and fairly.',
      jurisdictionNote:
          'Available complaint bodies and legal remedies vary by country and state.',
    ),

    // ── 5. ORGANIZATIONAL RESPONSIBILITIES ──────────────────────────────────
    LegalConcept(
      id: 'resp-safeguards',
      category: LegalCategory.responsibilities,
      title: 'Maintain Appropriate Safeguards',
      summary:
          'Organizations are expected to protect personal data using reasonable technical and organizational measures.',
      details:
          'Common safeguards include encryption, access control, multi-factor authentication (MFA), software patching, and staff awareness training.',
      example:
          'Requiring MFA for admin portals and encrypting portable laptops.',
      whyItMatters:
          'Preventive controls reduce both the likelihood and severity of data breaches.',
    ),
    LegalConcept(
      id: 'resp-assess-contain',
      category: LegalCategory.responsibilities,
      title: 'Contain & Evaluate Risk Promptly',
      summary:
          'Act quickly to stop ongoing exposure, preserve logs, and evaluate potential harm to individuals.',
      details:
          'Organizations should verify what happened, assess whether exposed data was encrypted, and evaluate realistic risks such as identity theft or financial harm.',
      example:
          'Revoking compromised API keys immediately and checking whether exported files were encrypted.',
      whyItMatters:
          'Fast, documented assessment supports sound decisions on communication and remediation.',
    ),
    LegalConcept(
      id: 'resp-notification-duty',
      category: LegalCategory.responsibilities,
      title: 'Assess Notification Obligations',
      summary:
          'Determine whether regulators, affected individuals, or business partners must be notified under applicable law.',
      details:
          'Many privacy regimes set strict timelines once an organization becomes aware of a qualifying breach, while others use risk-of-harm thresholds.',
      example:
          'Checking statutory timelines (such as 72-hour frameworks in certain regions) and customer contract notice clauses.',
      whyItMatters:
          'Missed or delayed notifications can increase harm to users and trigger regulatory scrutiny.',
      jurisdictionNote:
          'Notification deadlines (e.g., 72 hours under GDPR-style laws vs. other regional rules) depend on your jurisdiction and industry.',
    ),
    LegalConcept(
      id: 'resp-recordkeeping',
      category: LegalCategory.responsibilities,
      title: 'Keep an Internal Breach Register',
      summary:
          'Document every data breach—including smaller incidents that did not require external reporting.',
      details:
          'Recording discovery timestamps, facts, risk reasoning, containment actions, and decisions demonstrates accountability.',
      example:
          'Logging a misdirected internal email, confirming deletion by the recipient, and recording why no external notice was needed.',
      whyItMatters:
          'Written records provide clear evidence if an auditor or regulator reviews your response later.',
    ),

    // ── 6. DATA PROTECTION PRACTICES ────────────────────────────────────────
    LegalConcept(
      id: 'prac-minimization',
      category: LegalCategory.practices,
      title: 'Data Minimization & Retention',
      summary:
          'Collect only the personal data you truly need and delete it securely when no longer required.',
      details:
          'Less stored data means less exposure if an incident occurs. Set clear retention schedules for old exports, logs, and inactive accounts.',
      example:
          'Automatically purging temporary CSV exports after 7 days instead of keeping them indefinitely.',
      whyItMatters:
          'Data you no longer hold cannot be leaked in a future breach.',
    ),
    LegalConcept(
      id: 'prac-access-mfa',
      category: LegalCategory.practices,
      title: 'Least Privilege & Multi-Factor Auth (MFA)',
      summary:
          'Limit access strictly to what each role needs and require MFA on every sensitive account.',
      details:
          'Even if a password is guessed or phished, MFA blocks most automated account takeovers. Role-based permissions limit how much data any single account can reach.',
      example:
          'Separating read-only support access from full database export privileges.',
      whyItMatters:
          'Contains the blast radius if an individual credential is compromised.',
    ),
    LegalConcept(
      id: 'prac-encryption-backups',
      category: LegalCategory.practices,
      title: 'Encryption & Tested Backups',
      summary:
          'Encrypt sensitive data at rest and in transit, and keep offline/immutable backups.',
      details:
          'Strong encryption protects stolen devices or files from being read. Regularly tested backups allow clean recovery from ransomware or accidental deletion.',
      example:
          'Enabling full-disk encryption on all staff laptops and testing backup restoration quarterly.',
      whyItMatters:
          'Turns potential disasters into manageable technical recoveries.',
    ),

    // ── 7. WHAT TO DO WHEN A DATA BREACH OCCURS ─────────────────────────────
    LegalConcept(
      id: 'act-first-hour',
      category: LegalCategory.action,
      title: 'Immediate First Steps (Stay Calm & Contain)',
      summary:
          'Log the discovery time, alert your incident lead, and stop ongoing access without wiping evidence.',
      details:
          'Avoid deleting logs or re-imaging affected machines before saving read-only snapshots. Focus on revoking compromised credentials and closing public links first.',
      example:
          'Resetting an exposed account password and exporting authentication logs before cleanup.',
      whyItMatters:
          'Early containment protects users while preserved logs reveal what actually happened.',
    ),
    LegalConcept(
      id: 'act-get-help',
      category: LegalCategory.action,
      title: 'Engage Privacy, IT & Legal Advisors',
      summary:
          'Involve technical responders, your privacy contact, and qualified legal counsel early.',
      details:
          'Cross-functional coordination ensures technical fixes, customer communications, and jurisdiction-specific legal notices align accurately.',
      example:
          'Holding a focused 15-minute triage call with IT, support, and legal counsel to agree on facts and next steps.',
      whyItMatters:
          'Prevents conflicting statements and helps meet applicable legal and contractual duties.',
      jurisdictionNote:
          'Always verify mandatory reporting deadlines with legal counsel familiar with your region.',
    ),
    LegalConcept(
      id: 'act-communicate',
      category: LegalCategory.action,
      title: 'Communicate Clearly & Review Lessons',
      summary:
          'Provide honest, actionable guidance when notice is needed, then fix the root cause.',
      details:
          'Tell affected people what happened in plain language and what steps they can take (such as changing reused passwords). Afterward, update checklists and training.',
      example:
          'Sending a clear customer advisory warning about phishing follow-ups and enabling stricter link-sharing alerts.',
      whyItMatters:
          'Clear communication builds trust and prevents repeat incidents.',
    ),
  ];

  static List<LegalConcept> byCategory(LegalCategory category) {
    return entries
        .where((LegalConcept entry) => entry.category == category)
        .toList();
  }

  static const List<String> quickTips = <String>[
    'Record the exact date and time a suspected breach is discovered — it anchors your response timeline.',
    'Contain first, investigate second: revoke compromised credentials and disable public links without wiping logs.',
    'Data minimization is one of the simplest breach defenses: data you no longer store cannot be leaked.',
    'Always log minor incidents internally, including your plain reasoning if no external notice was needed.',
    'Strong encryption can dramatically lower harm risk when a device or file is lost.',
  ];
}
