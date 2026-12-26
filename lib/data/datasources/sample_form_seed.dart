import 'package:flutter/material.dart';

import '../../domain/entities/sample_form_entity.dart';

/// Annotated sample application forms illustrating field explanations,
/// correct examples, and common mistakes that lead to rejections.
class SampleFormSeed {
  SampleFormSeed._();

  static const List<SampleFormEntity> samples = [
    SampleFormEntity(
      id: 'sample_aadhaar_update',
      title: 'Aadhaar Address Update',
      categoryLabel: 'Identity',
      summary:
          'See how to fill address fields accurately so your proof matches portal records.',
      icon: Icons.badge_outlined,
      accentColor: Color(0xFF0F2547),
      linkedDirectoryFormId: 'dir_aadhaar_update',
      fields: [
        SampleFieldEntity(
          label: 'Full Name (as on Aadhaar)',
          sampleValue: 'Arjun Kumar Nair',
          explanation:
              'Enter your complete name exactly as printed on your Aadhaar card without nicknames.',
          correctExample: 'Arjun Kumar Nair',
          commonMistake: 'Writing initials only like "A. K. Nair" or reversed order.',
        ),
        SampleFieldEntity(
          label: 'Care Of (C/O)',
          sampleValue: 'S/O Rajesh Nair',
          explanation:
              'Name of parent, spouse, or guardian if listed on your address proof document.',
          correctExample: 'S/O Rajesh Nair',
          commonMistake: 'Leaving out the relation prefix when your proof includes it.',
          isRequired: false,
        ),
        SampleFieldEntity(
          label: 'House / Street / Locality',
          sampleValue: 'No. 42, Lakeview Road, Anna Nagar',
          explanation:
              'Provide door number, street name, and locality word-for-word from your utility bill.',
          correctExample: 'No. 42, Lakeview Road, Anna Nagar',
          commonMistake: 'Using shorthand landmarks or omitting the door/flat number.',
        ),
        SampleFieldEntity(
          label: 'PIN Code',
          sampleValue: '600040',
          explanation:
              'Enter the 6-digit postal index number; city and state auto-populate from it.',
          correctExample: '600040',
          commonMistake: 'Adding spaces ("600 040") or entering a nearby area PIN.',
        ),
        SampleFieldEntity(
          label: 'Supporting Proof Upload',
          sampleValue: 'electricity_bill_nov2026.pdf (420 KB)',
          explanation:
              'Upload a recent, uncropped scan clearly showing both your name and full address.',
          correctExample: 'Clear color PDF under 2 MB showing full page edges.',
          commonMistake: 'Uploading blurry screenshots, cropped bills, or bills older than 3 months.',
        ),
      ],
    ),
    SampleFormEntity(
      id: 'sample_pan_49a',
      title: 'PAN Card (Form 49A)',
      categoryLabel: 'Identity',
      summary:
          'Avoid the top formatting mismatches that delay new PAN card approvals.',
      icon: Icons.credit_card_outlined,
      accentColor: Color(0xFF0F2547),
      linkedDirectoryFormId: 'dir_pan_application',
      fields: [
        SampleFieldEntity(
          label: 'Last Name / Surname',
          sampleValue: 'Sharma',
          explanation:
              'Mandatory surname field. If you only have a single name, enter it here.',
          correctExample: 'First: Priya · Last: Sharma',
          commonMistake: 'Putting your full name in the First Name field and leaving Surname blank.',
        ),
        SampleFieldEntity(
          label: 'Date of Birth',
          sampleValue: '14/08/2003',
          explanation:
              'Must match your birth certificate, school certificate, or Aadhaar exactly.',
          correctExample: '14/08/2003 (DD/MM/YYYY)',
          commonMistake: 'Swapping day and month format (08/14/2003).',
        ),
        SampleFieldEntity(
          label: 'Father’s Name',
          sampleValue: 'Suresh Sharma',
          explanation:
              'Required for standard PAN card printing unless single-mother exception is selected.',
          correctExample: 'Suresh Sharma',
          commonMistake: 'Adding prefixes like "Mr.", "Shri", or "Late".',
        ),
        SampleFieldEntity(
          label: 'Email & Mobile Number',
          sampleValue: 'priya.sharma@example.com · +91 9876543210',
          explanation:
              'Used to deliver your digital e-PAN PDF and OTP verification alerts.',
          correctExample: 'Personal active email with no typos.',
          commonMistake: 'Entering a cyber-cafe email you cannot access later.',
        ),
        SampleFieldEntity(
          label: 'Signature Scan',
          sampleValue: 'signature_black_ink.jpg (35 KB)',
          explanation:
              'Upload a clean horizontal signature written with black/blue ink on plain white paper.',
          correctExample: 'High-contrast white background, centered inside box.',
          commonMistake: 'Using lined notebook paper, dark shadows, or tilted photos.',
        ),
      ],
    ),
    SampleFormEntity(
      id: 'sample_scholarship',
      title: 'Scholarship Application',
      categoryLabel: 'Education',
      summary:
          'Complete student merit, income, and bank fields with zero verification delays.',
      icon: Icons.school_outlined,
      accentColor: Color(0xFF1D4E89),
      linkedDirectoryFormId: 'dir_scholarship',
      fields: [
        SampleFieldEntity(
          label: 'Student Name & Register No.',
          sampleValue: 'Kavya Menon · 24BSCIT042',
          explanation:
              'Enter your name matching Aadhaar AND your official institution register number.',
          correctExample: 'Kavya Menon · 24BSCIT042',
          commonMistake: 'Mismatch between college ID spelling and bank account name.',
        ),
        SampleFieldEntity(
          label: 'Previous Year Percentage',
          sampleValue: '84.50%',
          explanation:
              'Enter the exact aggregate percentage or converted CGPA printed on your marksheet.',
          correctExample: '84.50 (rounded to 2 decimals)',
          commonMistake: 'Rounding up 84.5% to 85% or entering a single semester score.',
        ),
        SampleFieldEntity(
          label: 'Annual Family Income',
          sampleValue: '₹1,80,000',
          explanation:
              'Combined yearly income of all earning parents/guardians matching your Income Certificate.',
          correctExample: '₹1,80,000 (exact figure from certificate)',
          commonMistake: 'Entering monthly salary instead of total annual income.',
        ),
        SampleFieldEntity(
          label: 'Bank IFSC & Account No.',
          sampleValue: 'SBIN0001234 · 30456789123',
          explanation:
              'Scholarships are transferred directly to the student’s active savings account.',
          correctExample: '11-character IFSC with zero (0), not letter O.',
          commonMistake: 'Confusing letter "O" with digit "0" or giving a closed account.',
        ),
      ],
    ),
    SampleFormEntity(
      id: 'sample_income_cert',
      title: 'Income Certificate',
      categoryLabel: 'Income',
      summary:
          'Understand household income totals, occupation entries, and self-declaration notes.',
      icon: Icons.account_balance_wallet_outlined,
      accentColor: Color(0xFF0E7490),
      linkedDirectoryFormId: 'dir_income_cert',
      fields: [
        SampleFieldEntity(
          label: 'Applicant & Family Head Name',
          sampleValue: 'Meena Devi (Applicant) · Ravi Kumar (Father)',
          explanation:
              'Clearly identify the applicant and the primary earning member(s) in the household.',
          correctExample: 'Matches ration card and Aadhaar records.',
          commonMistake: 'Listing only one member when the family card shows multiple earners.',
        ),
        SampleFieldEntity(
          label: 'Occupation Category',
          sampleValue: 'Private Salaried Employee',
          explanation:
              'Pick the exact income source type (Salaried, Self-Employed, Agriculture, Daily Wage).',
          correctExample: 'Private Salaried Employee',
          commonMistake: 'Selecting "Unemployed" when earning part-time or freelance income.',
        ),
        SampleFieldEntity(
          label: 'Total Annual Income',
          sampleValue: '₹2,10,000',
          explanation:
              'Sum of gross annual earnings from salary, rent, agriculture, or business sources.',
          correctExample: '₹2,10,000 (supported by bank statement/slips)',
          commonMistake: 'Leaving out secondary family income or subtracting personal loans.',
        ),
        SampleFieldEntity(
          label: 'Purpose of Certificate',
          sampleValue: 'College Scholarship / Fee Concession',
          explanation:
              'Briefly state why the certificate is requested so officials apply the right template.',
          correctExample: 'College Scholarship Application 2026–27',
          commonMistake: 'Writing vague text like "Personal use" or leaving blank.',
        ),
      ],
    ),
  ];
}
