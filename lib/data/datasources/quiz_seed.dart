import 'package:flutter/material.dart';

import '../../domain/entities/quiz_entity.dart';

/// Curated practical MCQ quizzes covering Formly's core form categories.
class QuizSeed {
  QuizSeed._();

  static const List<QuizEntity> quizzes = [
    QuizEntity(
      id: 'quiz_identity_kyc',
      title: 'Identity & KYC Basics',
      subtitle: 'Master Aadhaar updates, PAN Form 49A, and document scan rules.',
      categoryLabel: 'Identity',
      icon: Icons.badge_outlined,
      accentColor: Color(0xFF0F2547),
      estimatedMinutes: 3,
      questions: [
        QuizQuestionEntity(
          question:
              'How should your full name be entered during an Aadhaar address update?',
          options: [
            'Initials only to save space',
            'Exactly as printed on your Aadhaar card',
            'All lowercase letters without spaces',
            'A common nickname you use daily',
          ],
          correctIndex: 1,
          explanation:
              'Names must match official identity records exactly; abbreviations or nicknames can cause verification rejection.',
        ),
        QuizQuestionEntity(
          question:
              'Which date format is standard for PAN Form 49A applications?',
          options: [
            'MM/DD/YYYY',
            'YYYY/DD/MM',
            'DD/MM/YYYY',
            'Month name only',
          ],
          correctIndex: 2,
          explanation:
              'PAN applications follow the DD/MM/YYYY format matching your birth or school certificate.',
        ),
        QuizQuestionEntity(
          question:
              'What makes a signature scan acceptable on an online identity form?',
          options: [
            'Dark shadow over lined notebook paper',
            'Clean horizontal ink signature on plain white paper',
            'A blurry photo taken at an angle',
            'A typed signature inside a screenshot',
          ],
          correctIndex: 1,
          explanation:
              'High-contrast black or blue ink on plain white paper keeps your signature legible when printed on official cards.',
        ),
        QuizQuestionEntity(
          question:
              'What should you NOT add before Father’s Name on a PAN application?',
          options: [
            'Middle name',
            'Correct spelling matching proof',
            'Prefixes like "Mr." or "Shri"',
            'Last name / surname',
          ],
          correctIndex: 2,
          explanation:
              'Honorifics such as Mr., Shri, or Late should be omitted on official PAN form name fields.',
        ),
        QuizQuestionEntity(
          question:
              'Which number should you always save right after paying an Aadhaar update fee?',
          options: [
            'Your browser history link',
            'The Service Request Number (SRN)',
            'Your Wi-Fi network ID',
            'The file size of the PDF',
          ],
          correctIndex: 1,
          explanation:
              'The SRN lets you track update progress and download receipts on the official UIDAI portal.',
        ),
      ],
    ),
    QuizEntity(
      id: 'quiz_scholarships',
      title: 'Scholarships & Certificates',
      subtitle: 'Avoid bank, marksheet, and income mistakes on student forms.',
      categoryLabel: 'Education',
      icon: Icons.school_outlined,
      accentColor: Color(0xFF1D4E89),
      estimatedMinutes: 3,
      questions: [
        QuizQuestionEntity(
          question:
              'Which income figure should be entered on a scholarship application?',
          options: [
            'Monthly pocket money',
            'Total annual family income matching your Income Certificate',
            'A rough guess without checking documents',
            'Only one month of salary',
          ],
          correctIndex: 1,
          explanation:
              'Scholarship verification checks annual household income directly against your official Income Certificate.',
        ),
        QuizQuestionEntity(
          question:
              'What is the 5th character of an Indian bank IFSC code?',
          options: [
            'The letter O',
            'Always the digit 0 (zero)',
            'A hyphen (-)',
            'The first letter of your city',
          ],
          correctIndex: 1,
          explanation:
              'Every 11-character IFSC code uses the digit 0 (zero) as its 5th character; typing letter O causes failed transfers.',
        ),
        QuizQuestionEntity(
          question:
              'If your official aggregate marksheet reads 84.50%, what should you enter?',
          options: [
            '85% rounded up',
            '84.50 exactly as printed',
            '90% estimated',
            'Only your highest subject score',
          ],
          correctIndex: 1,
          explanation:
              'Entering rounded-up scores causes institute verification mismatches and can delay or reject funding.',
        ),
        QuizQuestionEntity(
          question:
              'What is a Bonafide Certificate primarily used to confirm?',
          options: [
            'Tax return filing status',
            'Active student enrollment at an institution',
            'Property ownership rights',
            'Driving license validity',
          ],
          correctIndex: 1,
          explanation:
              'Institutions issue bonafide certificates to verify enrollment for scholarships, loans, bus passes, and passports.',
        ),
        QuizQuestionEntity(
          question:
              'Which document proves student bank account details for direct transfer?',
          options: [
            'College canteen receipt',
            'Active bank passbook copy showing name & IFSC',
            'Library membership card',
            'Class timetable PDF',
          ],
          correctIndex: 1,
          explanation:
              'A clear passbook front page verifies the student’s name, account number, and IFSC code.',
        ),
      ],
    ),
    QuizEntity(
      id: 'quiz_readiness',
      title: 'Application Readiness Check',
      subtitle: 'Verify document scans, income proofs, and domicile rules fast.',
      categoryLabel: 'Readiness',
      icon: Icons.fact_check_outlined,
      accentColor: Color(0xFF0E7490),
      estimatedMinutes: 2,
      questions: [
        QuizQuestionEntity(
          question:
              'Why is preparing a document checklist helpful before starting an online form?',
          options: [
            'It increases portal fees',
            'It prevents session timeouts and missing upload errors',
            'It skips official verification automatically',
            'It changes your address permanently',
          ],
          correctIndex: 1,
          explanation:
              'Government portals often expire idle sessions; having verified scans ready helps you finish in one smooth pass.',
        ),
        QuizQuestionEntity(
          question:
              'Which utility bill is generally accepted as recent address proof?',
          options: [
            'A bill older than 2 years',
            'An electricity or water bill issued within the last 3 months',
            'A handwritten sticky note',
            'A cropped screenshot missing the name',
          ],
          correctIndex: 1,
          explanation:
              'Recent uncropped utility bills clearly showing your name and full address meet most portal checks.',
        ),
        QuizQuestionEntity(
          question:
              'Which certificate proves long-term residence in a specific state or UT?',
          options: [
            'Bonafide Certificate',
            'Domicile Certificate',
            'Movie Ticket Receipt',
            'Gym Membership Card',
          ],
          correctIndex: 1,
          explanation:
              'Domicile certificates confirm state residency for university quotas, local jobs, and welfare benefits.',
        ),
        QuizQuestionEntity(
          question:
              'On an Income Certificate form, which members must be counted?',
          options: [
            'All earning members of the household',
            'Only the youngest family member',
            'Only income earned on weekends',
            'Neighbors sharing the same PIN code',
          ],
          correctIndex: 0,
          explanation:
              'Income certificates measure combined annual household income across every earning member listed on the family card.',
        ),
        QuizQuestionEntity(
          question:
              'How much is the standard filing fee on the official Income Tax e-Filing portal?',
          options: [
            '₹1,500 mandatory portal charge',
            'Free for direct filing on the official portal',
            '₹500 per page uploaded',
            '10% of annual salary',
          ],
          correctIndex: 1,
          explanation:
              'Direct income tax return filing on the official incometax.gov.in portal is completely free.',
        ),
      ],
    ),
  ];
}
