/// Plain-language glossary term, mini-guide, and India-specific awareness items.
class GlossaryTerm {
  const GlossaryTerm({
    required this.term,
    required this.shortMeaning,
    this.example,
  });

  final String term;
  final String shortMeaning;
  final String? example;
}

class LeakedDataGuide {
  const LeakedDataGuide({
    required this.title,
    required this.summary,
    required this.steps,
  });

  final String title;
  final String summary;
  final List<String> steps;
}

class RegionBadgeItem {
  const RegionBadgeItem({
    required this.regionLabel,
    required this.title,
    required this.summary,
    required this.keyPoint,
  });

  final String regionLabel;
  final String title;
  final String summary;
  final String keyPoint;
}

class GlossaryData {
  GlossaryData._();

  static const List<GlossaryTerm> terms = <GlossaryTerm>[
    GlossaryTerm(
      term: 'PII (Personal Data)',
      shortMeaning:
          'Any information that can identify you, like your name, phone, email, or ID number.',
      example: 'Your email address plus your phone number.',
    ),
    GlossaryTerm(
      term: 'Containment',
      shortMeaning:
          'Quick steps to stop a breach from getting worse right now.',
      example: 'Locking a stolen phone or signing out of all devices.',
    ),
    GlossaryTerm(
      term: 'Notification',
      shortMeaning:
          'Telling affected people, a bank, or an authority what happened.',
      example: 'A company emailing customers after a password leak.',
    ),
    GlossaryTerm(
      term: 'Ransomware',
      shortMeaning:
          'Harmful software that locks your files and demands money to unlock them.',
      example: 'A pop-up saying your photos are locked until you pay.',
    ),
    GlossaryTerm(
      term: 'Phishing',
      shortMeaning:
          'Fake messages or websites trying to trick you into sharing passwords or OTPs.',
      example: 'An SMS claiming your bank account will close in 1 hour.',
    ),
    GlossaryTerm(
      term: '2FA (Two-Factor Auth)',
      shortMeaning:
          'A second lock at login: your password plus a one-time code or app prompt.',
      example: 'Typing a 6-digit code from an authenticator app.',
    ),
    GlossaryTerm(
      term: 'Encryption',
      shortMeaning:
          'Scrambling data so only someone with the right key or password can read it.',
      example: 'A locked phone whose files cannot be read without your PIN.',
    ),
    GlossaryTerm(
      term: 'Data Controller',
      shortMeaning:
          'The organization that decides why and how your personal data is collected.',
      example: 'A bank or shopping app deciding to store your address.',
    ),
    GlossaryTerm(
      term: 'Data Processor',
      shortMeaning:
          'A service company that handles data on behalf of the data controller.',
      example: 'A cloud hosting provider storing an app\'s database.',
    ),
  ];

  static const List<LeakedDataGuide> leakedGuides = <LeakedDataGuide>[
    LeakedDataGuide(
      title: 'What to do if your password is leaked',
      summary: 'Act fast so scammers cannot reuse it on other apps.',
      steps: <String>[
        'Change that password right away—start with your main email and bank.',
        'Change the same password anywhere else you reused it.',
        'Turn on 2-step verification (2FA) using an authenticator app if possible.',
      ],
    ),
    LeakedDataGuide(
      title: 'What to do if your bank or card details leak',
      summary: 'Protect your money before unauthorized charges go through.',
      steps: <String>[
        'Freeze or block the card inside your official bank app immediately.',
        'Call the official number on the back of your card—never a number in an SMS.',
        'Report any unknown transaction quickly and check statements for 30 days.',
      ],
    ),
    LeakedDataGuide(
      title: 'What to do if an ID number is leaked',
      summary: 'Government IDs (like Aadhaar/PAN/SSN) are hard to replace.',
      steps: <String>[
        'Save a screenshot or note of where and when the leak happened.',
        'In India, consider locking Aadhaar biometrics on the official portal.',
        'Watch for unknown loan requests, SIM changes, or new accounts in your name.',
      ],
    ),
    LeakedDataGuide(
      title: 'What to do if your phone number is leaked',
      summary: 'Expect extra spam calls, SMS scams, and fake OTP requests.',
      steps: <String>[
        'Never read out an OTP or click links sent in unexpected SMS messages.',
        'Set a SIM lock PIN or ask your carrier about extra SIM-swap protection.',
        'Warn family/friends if scammers pretend to be you.',
      ],
    ),
    LeakedDataGuide(
      title: 'What to do if health data is leaked',
      summary: 'Medical records are private and can be misused for fraud.',
      steps: <String>[
        'Inform your clinic, hospital, or insurer so they can flag unusual claims.',
        'Reset the password on any patient or insurance portal account.',
        'Keep copies of any notices you receive.',
      ],
    ),
  ];

  static const List<RegionBadgeItem> indiaSpecificItems = <RegionBadgeItem>[
    RegionBadgeItem(
      regionLabel: 'India-specific',
      title: 'DPDP Act 2023 (Digital Personal Data Protection Act)',
      summary:
          'India\'s main personal data law sets general rules for handling digital personal data, consent, security safeguards, and notifying about personal data breaches.',
      keyPoint:
          'Educational information, not legal advice. Exact duties and rules depend on applicable government notifications.',
    ),
    RegionBadgeItem(
      regionLabel: 'India-specific',
      title: 'CERT-In Directions (2022) — Incident Reporting',
      summary:
          'Under CERT-In directions of 2022, certain cyber incidents are required to be reported to CERT-In within 6 hours of noticing or being informed about them.',
      keyPoint:
          'Educational information, not legal advice. Organizations should consult their legal or security team for exact reporting scope.',
    ),
  ];
}
