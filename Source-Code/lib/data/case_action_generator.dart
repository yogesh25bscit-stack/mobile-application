import '../models/breach_case.dart';
import '../models/checklist_item.dart';

/// Generates a personalized, plain-language action plan for a [BreachCase]
/// based on the 7 Data Breach Response steps, incident type, and exposed data.
class CaseActionGenerator {
  CaseActionGenerator._();

  static const List<String> stepOrder = <String>[
    'identify',
    'contain',
    'assess',
    'evidence',
    'notify',
    'recover',
    'prevent',
  ];

  static String stepLabel(String stepKey) {
    switch (stepKey) {
      case 'identify':
        return '1. Identify';
      case 'contain':
        return '2. Contain';
      case 'assess':
        return '3. Assess Impact';
      case 'evidence':
        return '4. Preserve Evidence';
      case 'notify':
        return '5. Notify';
      case 'recover':
        return '6. Recover';
      case 'prevent':
        return '7. Prevent';
      default:
        return 'Action';
    }
  }

  /// Helper tips shown when the user chooses "I don't know" for exposed data.
  static const List<({String title, String tip})> unknownDataChecks =
      <({String title, String tip})>[
    (
      title: 'Check recent login alerts',
      tip:
          'Open your email or social app security settings and look for unknown devices or cities.',
    ),
    (
      title: 'Look in your email "Sent" folder',
      tip:
          'Check if messages were sent without you knowing, or if forwarding rules were added.',
    ),
    (
      title: 'Check device last-seen location',
      tip:
          'Use Find My Device / Find My iPhone to see where a missing phone or laptop was last online.',
    ),
    (
      title: 'Review bank & UPI SMS alerts',
      tip:
          'Scan the last few days of SMS and statements for small test charges or unknown logins.',
    ),
    (
      title: 'Check a public breach lookup',
      tip:
          'Reputable breach-check services (like "Have I Been Pwned" style tools) let you check if your email appeared in a known leak.',
    ),
  ];

  static List<CaseAction> generate({
    required IncidentType incidentType,
    required List<ExposedDataType> exposedData,
    required bool dataUnknown,
  }) {
    final Set<ExposedDataType> dataSet = Set<ExposedDataType>.from(exposedData);
    final bool hasUnknown =
        dataUnknown || dataSet.contains(ExposedDataType.unknown) || dataSet.isEmpty;

    final List<CaseAction> actions = <CaseAction>[
      // 1. Identify
      const CaseAction(
        id: 'gen_id_time',
        stepKey: 'identify',
        title: 'Write down when you first noticed this',
        why: 'A clear start time helps you explain what happened accurately.',
        explanation:
            'Note the date, time, and what looked strange (for example, an SMS alert, a missing phone, or a weird email). Even a rough estimate is fine.',
        priority: ActionPriority.medium,
        priorityReason:
            'Early notes stop important details from being forgotten later.',
      ),
    ];

    // Incident-specific containment / immediate steps
    switch (incidentType) {
      case IncidentType.lostDevice:
        actions.add(
          const CaseAction(
            id: 'gen_lost_lock',
            stepKey: 'contain',
            title: 'Lock or remotely wipe the missing device',
            why: 'Stops whoever has the device from reading your apps and files.',
            explanation:
                'Sign in to your Google or Apple account from another device and open Find My Device. Turn on Lost Mode or erase the device if it cannot be recovered.',
            priority: ActionPriority.high,
            priorityReason:
                'Someone holding your device may access unlocked apps quickly.',
          ),
        );
        actions.add(
          const CaseAction(
            id: 'gen_lost_sim',
            stepKey: 'contain',
            title: 'Ask your mobile carrier to pause your SIM card',
            why: 'Blocks thieves from receiving your bank OTP codes by SMS.',
            explanation:
                'Call your carrier helpline from another phone and request a temporary SIM block. You can request a replacement SIM with the same number later.',
            priority: ActionPriority.high,
            priorityReason:
                'OTP texts can be used to reset passwords and approve payments.',
          ),
        );
        break;
      case IncidentType.phishing:
        actions.add(
          const CaseAction(
            id: 'gen_phish_stop',
            stepKey: 'contain',
            title: 'Stop replying and close the suspicious link',
            why: 'Prevents the scammer from getting more details or codes.',
            explanation:
                'Do not click any more links, download files, or send money. If you already typed a password on that page, treat that password as stolen.',
            priority: ActionPriority.high,
            priorityReason:
                'Scammers often send follow-up messages quickly once someone replies.',
          ),
        );
        break;
      case IncidentType.malware:
        actions.add(
          const CaseAction(
            id: 'gen_mal_disconnect',
            stepKey: 'contain',
            title: 'Disconnect the device from Wi-Fi and mobile data',
            why: 'Stops harmful software from sending out data or spreading.',
            explanation:
                'Turn on Airplane Mode or switch off Wi-Fi right away. Do not plug in USB drives until the device has been scanned and cleaned.',
            priority: ActionPriority.high,
            priorityReason:
                'Offline devices cannot upload files or lock shared folders over the network.',
          ),
        );
        break;
      case IncidentType.accountHacked:
        actions.add(
          const CaseAction(
            id: 'gen_hack_sessions',
            stepKey: 'contain',
            title: 'Sign out of all active sessions on that account',
            why: 'Kicks out anyone who is currently logged in.',
            explanation:
                'Open the account security page and tap "Sign out of all devices" or remove unknown phones and laptops from the list.',
            priority: ActionPriority.high,
            priorityReason:
                'Changing a password alone may not end an already open session.',
          ),
        );
        break;
      case IncidentType.passwordLeaked:
        actions.add(
          const CaseAction(
            id: 'gen_pw_leak_check',
            stepKey: 'contain',
            title: 'Change the leaked password everywhere you reused it',
            why: 'Attackers try leaked passwords on email, bank, and shopping sites.',
            explanation:
                'Start with your main email and banking accounts. Pick a new, unique passphrase for each site instead of reusing one password.',
            priority: ActionPriority.high,
            priorityReason:
                'Reused passwords let one leak open multiple accounts at once.',
          ),
        );
        break;
      case IncidentType.wrongRecipient:
        actions.add(
          const CaseAction(
            id: 'gen_wrong_ask',
            stepKey: 'contain',
            title: 'Ask the wrong recipient to delete the message or file',
            why: 'Limits how long the shared information stays exposed.',
            explanation:
                'Send a polite, short note asking them to delete the email or file without forwarding it, and confirm once they have done so.',
            priority: ActionPriority.high,
            priorityReason:
                'Quick outreach reduces the chance of sensitive info being saved or shared.',
          ),
        );
        break;
      case IncidentType.notSure:
        actions.add(
          const CaseAction(
            id: 'gen_unsure_secure',
            stepKey: 'contain',
            title: 'Change your main email password and sign out unknown devices',
            why: 'Your email controls password resets for almost every other app.',
            explanation:
                'Even when unsure what happened, locking down your primary email first stops most follow-on account takeovers.',
            priority: ActionPriority.high,
            priorityReason:
                'Protecting your main email is the fastest safety step when unsure.',
          ),
        );
        break;
    }

    // Exposed-data-specific actions
    if (dataSet.contains(ExposedDataType.bankCard)) {
      actions.add(
        const CaseAction(
          id: 'gen_data_bank',
          stepKey: 'contain',
          title: 'Contact your bank and block affected cards or UPI',
          why: 'Stops unauthorized payments before money leaves your account.',
          explanation:
              'Use your bank app to temporarily freeze or permanently block the card, and call the official helpline on the back of your card (never a number from a strange SMS).',
          priority: ActionPriority.high,
          priorityReason:
              'Financial data exposure carries immediate risk of money loss.',
        ),
      );
    }

    if (dataSet.contains(ExposedDataType.passwords)) {
      actions.add(
        const CaseAction(
          id: 'gen_data_pw_2fa',
          stepKey: 'contain',
          title: 'Change exposed passwords and turn on 2-step verification (2FA)',
          why: 'Adds a second lock so a stolen password alone cannot log in.',
          explanation:
              '2FA means logging in needs your password plus a one-time code from an authenticator app or SMS. Prefer an authenticator app when available.',
          priority: ActionPriority.high,
          priorityReason:
              'Exposed passwords can be used immediately by automated tools.',
        ),
      );
    }

    if (dataSet.contains(ExposedDataType.governmentId)) {
      actions.add(
        const CaseAction(
          id: 'gen_data_govid',
          stepKey: 'notify',
          title: 'Watch for ID misuse and check official lock options',
          why: 'Government IDs can be used to open accounts or loans in your name.',
          explanation:
              'Keep records of the exposure. In India, for example, you can lock Aadhaar biometrics on the official portal and watch credit reports for new requests.',
          priority: ActionPriority.high,
          priorityReason:
              'ID numbers are hard to replace once copied or shared.',
        ),
      );
    }

    if (dataSet.contains(ExposedDataType.businessCustomer)) {
      actions.add(
        const CaseAction(
          id: 'gen_data_biz',
          stepKey: 'notify',
          title: 'Alert your manager, team lead, or privacy contact',
          why: 'Customer data breaches may require telling affected people or regulators.',
          explanation:
              'Do not try to hide or quietly fix a customer leak. Share the facts you wrote down so your organization can review any legal reporting rules promptly.',
          priority: ActionPriority.high,
          priorityReason:
              'Business breaches can affect many people and have strict reporting timelines.',
        ),
      );
    }

    if (dataSet.contains(ExposedDataType.health)) {
      actions.add(
        const CaseAction(
          id: 'gen_data_health',
          stepKey: 'notify',
          title: 'Inform your clinic or insurer if medical records were exposed',
          why: 'Helps protect you against privacy harm or insurance fraud.',
          explanation:
              'Ask them to watch for unusual claims or changes to your contact details, and confirm whether they need to reset any portal login.',
          priority: ActionPriority.medium,
          priorityReason:
              'Health records are private and sensitive even if not immediately tied to bank loss.',
        ),
      );
    }

    if (dataSet.contains(ExposedDataType.photosFiles)) {
      actions.add(
        const CaseAction(
          id: 'gen_data_files',
          stepKey: 'contain',
          title: 'Turn off public sharing links on cloud folders',
          why: 'Prevents anyone with the link from downloading more files.',
          explanation:
              'Open Google Drive, OneDrive, or iCloud sharing settings and switch affected folders back to "Private" or "Only people added".',
          priority: ActionPriority.medium,
          priorityReason:
              'Open links can stay accessible long after a mistake.',
        ),
      );
    }

    if (dataSet.contains(ExposedDataType.email) ||
        dataSet.contains(ExposedDataType.phone)) {
      actions.add(
        const CaseAction(
          id: 'gen_data_contact_scam',
          stepKey: 'prevent',
          title: 'Stay alert for fake calls, SMS, or reset emails',
          why: 'Scammers use leaked emails and phone numbers for follow-up tricks.',
          explanation:
              'Never share OTPs over the phone and double-check the sender address before clicking links—even if the message knows your name.',
          priority: ActionPriority.low,
          priorityReason:
              'Contact info leaks mostly increase spam and phishing risk.',
        ),
      );
    }

    // 3. Assess impact (especially helpful when unknown)
    actions.add(
      CaseAction(
        id: 'gen_assess_scope',
        stepKey: 'assess',
        title: hasUnknown
            ? 'Check what data may have been exposed'
            : 'Confirm which accounts or people were affected',
        why: hasUnknown
            ? 'Finding out what was exposed helps you focus on the biggest risk.'
            : 'Knowing the full scope ensures no affected account is missed.',
        explanation: hasUnknown
            ? 'Check recent login alerts, your email "Sent" folder, device last-seen, and bank SMS alerts. Update this case once you know more.'
            : 'Make a short list of every app, account, or person tied to this event so you can check each one off.',
        priority: hasUnknown ? ActionPriority.high : ActionPriority.medium,
        priorityReason: hasUnknown
            ? 'Unknown exposure hides potential high-risk items like banking or passwords.'
            : 'Clear scope keeps recovery accurate and complete.',
      ),
    );

    // 4. Preserve evidence
    actions.add(
      const CaseAction(
        id: 'gen_evidence_save',
        stepKey: 'evidence',
        title: 'Save screenshots, alerts, or suspicious messages',
        why: 'Banks, police, or support teams may ask for proof later.',
        explanation:
            'Take screenshots of scam messages, login alerts, or error screens before deleting anything. Write down key details in this case\'s Evidence list.',
        priority: ActionPriority.medium,
        priorityReason:
            'Messages and logs can auto-delete after a few days.',
      ),
    );

    // 5. Notify
    actions.add(
      const CaseAction(
        id: 'gen_notify_check',
        stepKey: 'notify',
        title: 'Check if anyone else needs to be warned',
        why: 'Warning friends, family, or affected people helps them stay safe too.',
        explanation:
            'If your account sent spam to contacts or exposed shared info, send a brief warning telling them not to click suspicious links. Consider reporting fraud to your local cybercrime helpline.',
        priority: ActionPriority.medium,
        priorityReason:
            'Quick warnings limit harm spreading to other people.',
      ),
    );

    // 6. Recover
    actions.add(
      const CaseAction(
        id: 'gen_recover_scan',
        stepKey: 'recover',
        title: 'Update your device and run a security check',
        why: 'Fixes known bugs and removes leftover threats before normal use.',
        explanation:
            'Install the latest phone or computer software updates, remove unknown apps or browser extensions, and run a built-in antivirus scan.',
        priority: ActionPriority.medium,
        priorityReason:
            'Skipping recovery steps can let the same problem happen again.',
      ),
    );

    // 7. Prevent
    actions.add(
      const CaseAction(
        id: 'gen_prevent_backup',
        stepKey: 'prevent',
        title: 'Turn on automatic backups and a password manager',
        why: 'Makes future mistakes much easier to recover from.',
        explanation:
            'Backups protect your photos and files if a device is lost or locked. A password manager lets you use strong, unique passwords without memorizing them.',
        priority: ActionPriority.low,
        priorityReason:
            'Good long-term habits reduce the impact of any future incident.',
      ),
    );

    // Sort: High -> Medium -> Low, then by 7-step response order.
    actions.sort((CaseAction a, CaseAction b) {
      final int pCmp = a.priority.sortOrder.compareTo(b.priority.sortOrder);
      if (pCmp != 0) return pCmp;
      final int idxA = stepOrder.indexOf(a.stepKey);
      final int idxB = stepOrder.indexOf(b.stepKey);
      return idxA.compareTo(idxB);
    });

    return actions;
  }
}
