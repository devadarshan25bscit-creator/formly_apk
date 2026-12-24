import 'package:flutter/material.dart';

import '../../domain/entities/directory_form_entity.dart';

/// Curated catalog of 12 real-world forms with purpose, eligibility,
/// required documents, fees, instructions, and official portal links.
class DirectoryFormSeed {
  DirectoryFormSeed._();

  static const List<DirectoryFormEntity> forms = [
    DirectoryFormEntity(
      id: 'dir_aadhaar_update',
      title: 'Aadhaar Address Update',
      description:
          'Update your residential address records cleanly with guided proof checks and review steps.',
      categoryId: 'identity',
      categoryLabel: 'Identity',
      icon: Icons.badge_outlined,
      accentColor: Color(0xFF0F2547),
      estimatedMinutes: 5,
      difficulty: FormDifficulty.easy,
      popularityScore: 98,
      stepCount: 3,
      linkedTemplateId: 'profile_setup',
      purpose:
          'Used to update your current residential address in official identity records so banking, KYC, and government notices reach the right location.',
      eligibility: [
        'Must hold a valid, active Aadhaar number.',
        'Mobile number must be linked to receive OTP verification.',
        'Must possess at least one approved address proof document.',
      ],
      requiredDocuments: [
        'Existing Photo ID (Aadhaar)',
        'Recent Utility Bill or Bank Statement',
        'Rental Agreement (if residing on lease)',
      ],
      feeAmount: '₹50',
      feeNote: 'Standard online portal charge; confirm latest fee before payment.',
      processingTime: '7–14 working days',
      instructions: [
        'Sign in on the official portal using your Aadhaar number and OTP.',
        'Enter the exact new address matching your supporting proof document.',
        'Upload a clear scanned copy (PDF/JPEG) with readable text.',
        'Pay the applicable update fee and save the Service Request Number (SRN).',
      ],
      officialLinks: [
        OfficialLinkEntity(
          label: 'UIDAI myAadhaar Portal',
          url: 'https://myaadhaar.uidai.gov.in/',
          note: 'Online address update & status tracking',
        ),
        OfficialLinkEntity(
          label: 'UIDAI Official Website',
          url: 'https://uidai.gov.in/',
          note: 'Approved document list & FAQs',
        ),
      ],
      tags: ['kyc', 'address', 'id', 'aadhaar'],
    ),
    DirectoryFormEntity(
      id: 'dir_pan_application',
      title: 'PAN Card Application',
      description:
          'Prepare personal, contact, and identity details for a new PAN card or correction request.',
      categoryId: 'identity',
      categoryLabel: 'Identity',
      icon: Icons.credit_card_outlined,
      accentColor: Color(0xFF0F2547),
      estimatedMinutes: 7,
      difficulty: FormDifficulty.standard,
      popularityScore: 94,
      stepCount: 4,
      linkedTemplateId: 'profile_setup',
      purpose:
          'Provides a permanent tax identification number required for opening bank accounts, filing income tax returns, and high-value financial transactions.',
      eligibility: [
        'Resident individuals, students, or professionals without an active PAN.',
        'Foreign citizens and NRIs may apply using Form 49AA.',
        'Minors may apply through a parent or legal guardian.',
      ],
      requiredDocuments: [
        'Date of Birth Proof',
        'Address Proof',
        'Identity Proof',
        'Passport-size Photograph & Signature',
      ],
      feeAmount: '₹107',
      feeNote: 'Approximate physical card fee in India; e-PAN via Aadhaar may be free.',
      processingTime: '10–15 working days',
      instructions: [
        'Select New PAN (Form 49A) or Correction based on your requirement.',
        'Enter full name and date of birth exactly as printed on ID proof.',
        'Upload clear identity, address, DOB proof, photo, and signature.',
        'Complete e-KYC/e-Sign and keep the acknowledgement number for tracking.',
      ],
      officialLinks: [
        OfficialLinkEntity(
          label: 'Income Tax e-Filing (Instant e-PAN)',
          url: 'https://www.incometax.gov.in/',
          note: 'Paperless instant e-PAN option',
        ),
        OfficialLinkEntity(
          label: 'Protean (NSDL) PAN Portal',
          url: 'https://www.onlineservices.nsdl.com/paam/endUserRegisterContact.html',
          note: 'Physical PAN card application & reprints',
        ),
      ],
      tags: ['tax', 'pan', 'identity', 'kyc'],
    ),
    DirectoryFormEntity(
      id: 'dir_scholarship',
      title: 'Scholarship Application',
      description:
          'Submit academic background, family income summary, and supporting enrollment records.',
      categoryId: 'education',
      categoryLabel: 'Education',
      icon: Icons.school_outlined,
      accentColor: Color(0xFF1D4E89),
      estimatedMinutes: 10,
      difficulty: FormDifficulty.detailed,
      popularityScore: 96,
      stepCount: 5,
      linkedTemplateId: 'profile_setup',
      purpose:
          'Enables eligible school and college students to apply for merit-based or need-based financial assistance covering tuition and study expenses.',
      eligibility: [
        'Enrolled in a recognized school, college, or university program.',
        'Meets minimum academic score criteria set by the specific scheme.',
        'Family annual income within the scheme threshold.',
      ],
      requiredDocuments: [
        'Student ID Card & Fee Receipt',
        'Latest Academic Marksheet',
        'Family Income Certificate',
        'Bank Account Passbook (student name)',
      ],
      feeAmount: 'Free',
      feeNote: 'No government application fee is charged for official scholarships.',
      processingTime: '4–8 weeks after verification',
      instructions: [
        'Register on the scholarship portal with your verified academic details.',
        'Pick the eligible scholarship scheme before the closing deadline.',
        'Upload signed bonafide, marksheet, and income proof documents.',
        'Verify bank account IFSC details and submit for institute verification.',
      ],
      officialLinks: [
        OfficialLinkEntity(
          label: 'National Scholarship Portal (NSP)',
          url: 'https://scholarships.gov.in/',
          note: 'Central & state scholarship schemes',
        ),
      ],
      tags: ['student', 'grant', 'college', 'tuition'],
    ),
    DirectoryFormEntity(
      id: 'dir_bonafide',
      title: 'Bonafide Certificate Request',
      description:
          'Quick request checklist for obtaining a verified student enrollment certificate.',
      categoryId: 'education',
      categoryLabel: 'Education',
      icon: Icons.menu_book_outlined,
      accentColor: Color(0xFF1D4E89),
      estimatedMinutes: 3,
      difficulty: FormDifficulty.easy,
      popularityScore: 86,
      stepCount: 2,
      linkedTemplateId: 'profile_setup',
      purpose:
          'Confirms active enrollment at an educational institution — commonly required for education loans, bus passes, passport applications, and scholarships.',
      eligibility: [
        'Currently enrolled student with cleared semester/term registration.',
        'No pending mandatory library or fee holds (varies by institution).',
      ],
      requiredDocuments: [
        'Student ID Card',
        'Current Term Fee Receipt',
        'Purpose Letter (if requested)',
      ],
      feeAmount: 'Free – ₹20',
      feeNote: 'Usually free or nominal institution office fee.',
      processingTime: '2–5 working days',
      instructions: [
        'Fill in student register number, course, year, and exact purpose.',
        'Attach photocopies of your ID card and latest fee receipt.',
        'Submit to the department/student office or campus ERP portal.',
        'Collect the stamped and signed certificate on the notified date.',
      ],
      officialLinks: [
        OfficialLinkEntity(
          label: 'DigiLocker Student Documents',
          url: 'https://www.digilocker.gov.in/',
          note: 'Digital academic records & verification',
        ),
      ],
      tags: ['certificate', 'school', 'enrollment'],
    ),
    DirectoryFormEntity(
      id: 'dir_income_cert',
      title: 'Income Certificate Form',
      description:
          'Organize annual household income sources and verification proofs before official filing.',
      categoryId: 'income',
      categoryLabel: 'Income',
      icon: Icons.account_balance_wallet_outlined,
      accentColor: Color(0xFF0E7490),
      estimatedMinutes: 8,
      difficulty: FormDifficulty.standard,
      popularityScore: 92,
      stepCount: 4,
      linkedTemplateId: 'community_survey',
      purpose:
          'Certifies annual family income from all sources, issued by revenue authorities for scholarships, fee concessions, EWS eligibility, and welfare benefits.',
      eligibility: [
        'Resident of the state/district where the application is filed.',
        'Must declare total annual income of all earning household members.',
      ],
      requiredDocuments: [
        'Salary Slips / Bank Statement',
        'Identity Proof (Aadhaar / Voter ID)',
        'Ration or Family Card',
        'Self-Declaration Affidavit',
      ],
      feeAmount: '₹20 – ₹60',
      feeNote: 'Nominal state e-District fee; varies slightly by state.',
      processingTime: '7–21 working days',
      instructions: [
        'Create or sign in to your state e-District citizen portal account.',
        'Choose Revenue Department → Income Certificate service.',
        'Enter accurate annual income figures across all family members.',
        'Upload proofs, pay the portal fee, and track via acknowledgement ID.',
      ],
      officialLinks: [
        OfficialLinkEntity(
          label: 'National Government Services Portal',
          url: 'https://services.india.gov.in/',
          note: 'Links to your state e-District portal',
        ),
        OfficialLinkEntity(
          label: 'UMANG Citizen App Portal',
          url: 'https://web.umang.gov.in/',
          note: 'Unified state & central certificate services',
        ),
      ],
      tags: ['salary', 'earnings', 'certificate', 'ews'],
    ),
    DirectoryFormEntity(
      id: 'dir_tax_decl',
      title: 'Tax Declaration Summary',
      description:
          'Record deductions, exemptions, and annual declaration notes with zero missing fields.',
      categoryId: 'income',
      categoryLabel: 'Income',
      icon: Icons.receipt_long_outlined,
      accentColor: Color(0xFF0E7490),
      estimatedMinutes: 9,
      difficulty: FormDifficulty.detailed,
      popularityScore: 81,
      stepCount: 4,
      linkedTemplateId: 'community_survey',
      purpose:
          'Helps salaried individuals organize eligible deductions, tax regime choices, and proof receipts before submitting investment declarations or filing returns.',
      eligibility: [
        'Individuals with taxable salary, freelance, or business income.',
        'Valid PAN linked with active Aadhaar and bank account.',
      ],
      requiredDocuments: [
        'PAN Card Copy',
        'Form 16 / Salary Summary',
        'Investment & Insurance Receipts',
        'Rent Receipts (for HRA, if applicable)',
      ],
      feeAmount: 'Free',
      feeNote: 'Direct filing on the official Income Tax portal is completely free.',
      processingTime: 'Instant acknowledgement',
      instructions: [
        'Compare old vs. new tax regime totals before locking declarations.',
        'Gather all deduction receipts matching the financial year dates.',
        'Verify pre-filled AIS/TIS income figures against your Form 16.',
        'Complete e-verification within 30 days of filing your return.',
      ],
      officialLinks: [
        OfficialLinkEntity(
          label: 'Income Tax e-Filing Portal',
          url: 'https://www.incometax.gov.in/',
          note: 'Official ITR filing & AIS review',
        ),
      ],
      tags: ['tax', 'finance', 'deductions'],
    ),
    DirectoryFormEntity(
      id: 'dir_domicile',
      title: 'Domicile Certificate',
      description:
          'Document residency history and local address proofs for state domicile verification.',
      categoryId: 'residence',
      categoryLabel: 'Residence',
      icon: Icons.home_work_outlined,
      accentColor: Color(0xFF334E68),
      estimatedMinutes: 6,
      difficulty: FormDifficulty.standard,
      popularityScore: 88,
      stepCount: 3,
      linkedTemplateId: 'community_survey',
      purpose:
          'Proves permanent or long-term residence in a specific state/UT — widely required for state university quotas, local jobs, and housing schemes.',
      eligibility: [
        'Must have continuously resided in the state for the mandated period.',
        'Applicants born or educated in the state may qualify under state rules.',
      ],
      requiredDocuments: [
        'Electricity / Water Bill',
        'Identity Proof',
        'Lease Deed or Property Tax Receipt',
        'School / Birth Certificate',
      ],
      feeAmount: '₹30 – ₹60',
      feeNote: 'Varies by state revenue department portal.',
      processingTime: '10–21 working days',
      instructions: [
        'Visit your state e-District or MeeSeva/Seva Sindhu portal.',
        'Enter duration of stay and complete address details consistently.',
        'Upload residency and identity proofs in supported file sizes.',
        'Save your tracking ID and download the signed digital certificate.',
      ],
      officialLinks: [
        OfficialLinkEntity(
          label: 'National Services Directory',
          url: 'https://services.india.gov.in/',
          note: 'Locate state-specific domicile filing portals',
        ),
      ],
      tags: ['domicile', 'state', 'address', 'residency'],
    ),
    DirectoryFormEntity(
      id: 'dir_rental_draft',
      title: 'Rental Agreement Checklist',
      description:
          'Capture tenant, landlord, deposit, and term details neatly before preparing your lease.',
      categoryId: 'residence',
      categoryLabel: 'Residence',
      icon: Icons.key_outlined,
      accentColor: Color(0xFF334E68),
      estimatedMinutes: 4,
      difficulty: FormDifficulty.easy,
      popularityScore: 79,
      stepCount: 3,
      linkedTemplateId: 'community_survey',
      purpose:
          'Ensures both landlord and tenant agree on rent, security deposit, notice period, and maintenance terms before drafting a legally valid lease agreement.',
      eligibility: [
        'Adults (18+) entering a residential or commercial lease agreement.',
        'Property owner or legally authorized representative.',
      ],
      requiredDocuments: [
        'Tenant & Landlord Photo ID',
        'Property Address Proof',
        'Two Witness Names & Addresses',
      ],
      feeAmount: 'Stamp duty varies',
      feeNote: 'Depends on state stamp duty rules and lease duration.',
      processingTime: '1–3 working days',
      instructions: [
        'Confirm exact monthly rent, due date, and security deposit amount.',
        'List included fixtures, utility responsibilities, and notice period.',
        'Verify spellings of landlord, tenant, and property address.',
        'Execute on appropriate e-stamp paper and register if required.',
      ],
      officialLinks: [
        OfficialLinkEntity(
          label: 'National Portal of India — Housing',
          url: 'https://www.india.gov.in/',
          note: 'General legal & state registration references',
        ),
      ],
      tags: ['rent', 'tenant', 'lease', 'housing'],
    ),
    DirectoryFormEntity(
      id: 'dir_job_profile',
      title: 'Job Application Profile',
      description:
          'Build a polished candidate summary covering role, experience, skills, and bio.',
      categoryId: 'employment',
      categoryLabel: 'Employment',
      icon: Icons.work_outline_rounded,
      accentColor: Color(0xFF3730A3),
      estimatedMinutes: 4,
      difficulty: FormDifficulty.easy,
      popularityScore: 95,
      stepCount: 3,
      linkedTemplateId: 'profile_setup',
      purpose:
          'Creates a clean, reusable candidate summary so you can apply consistently across job portals, career fairs, and public employment exchanges.',
      eligibility: [
        'Students, fresh graduates, and experienced professionals seeking roles.',
        'Active email address and reachable phone number.',
      ],
      requiredDocuments: [
        'Updated Resume (PDF)',
        'Contact Email & Phone',
        'Academic Summary / Portfolio Link',
      ],
      feeAmount: 'Free',
      feeNote: 'Official job portals and career exchanges do not charge registration fees.',
      processingTime: 'Instant profile save',
      instructions: [
        'Enter your current role, experience level, and core skill areas.',
        'Write a crisp 2–3 line summary highlighting measurable strengths.',
        'Double-check email and phone formatting for recruiter callbacks.',
        'Review your summary before exporting or saving locally.',
      ],
      officialLinks: [
        OfficialLinkEntity(
          label: 'National Career Service (NCS)',
          url: 'https://www.ncs.gov.in/',
          note: 'Official job listings & employment registration',
        ),
      ],
      tags: ['career', 'resume', 'hiring', 'job'],
    ),
    DirectoryFormEntity(
      id: 'dir_exp_verification',
      title: 'Experience Verification',
      description:
          'Collect past employer details, tenure dates, and supervisor contacts accurately.',
      categoryId: 'employment',
      categoryLabel: 'Employment',
      icon: Icons.fact_check_outlined,
      accentColor: Color(0xFF3730A3),
      estimatedMinutes: 6,
      difficulty: FormDifficulty.standard,
      popularityScore: 83,
      stepCount: 3,
      linkedTemplateId: 'profile_setup',
      purpose:
          'Streamlines HR background verification by gathering accurate dates of employment, job titles, and supporting service letters in one place.',
      eligibility: [
        'Candidates who have completed internships, full-time, or contract roles.',
      ],
      requiredDocuments: [
        'Offer / Appointment Letter',
        'Relieving / Experience Letter',
        'Last 3 Months Payslips',
      ],
      feeAmount: 'Free',
      feeNote: 'Verification checks are normally coordinated at no cost to applicants.',
      processingTime: '5–10 working days',
      instructions: [
        'List each employer chronologically with exact start and end dates.',
        'Use official HR or manager contact details rather than personal emails.',
        'Attach matching appointment and relieving letters as clear PDFs.',
        'Note any gap periods briefly for smooth verification clearance.',
      ],
      officialLinks: [
        OfficialLinkEntity(
          label: 'EPFO Member Portal',
          url: 'https://unifiedportal-mem.epfindia.gov.in/',
          note: 'Verify UAN service history records',
        ),
      ],
      tags: ['hr', 'background', 'work', 'verification'],
    ),
    DirectoryFormEntity(
      id: 'dir_health_scheme',
      title: 'Health Insurance Enrollment',
      description:
          'Prepare household member details and eligibility proofs for public health coverage.',
      categoryId: 'government_schemes',
      categoryLabel: 'Government Schemes',
      icon: Icons.health_and_safety_outlined,
      accentColor: Color(0xFF1E3A8A),
      estimatedMinutes: 7,
      difficulty: FormDifficulty.standard,
      popularityScore: 91,
      stepCount: 4,
      linkedTemplateId: 'community_survey',
      purpose:
          'Helps eligible families verify coverage status and prepare household documents for cashless public health protection schemes.',
      eligibility: [
        'Families listed in eligible socio-economic or state health registries.',
        'Senior citizens eligible under expanded public health coverage rules.',
      ],
      requiredDocuments: [
        'Identity Proof (Aadhaar)',
        'Family Ration / Health Card',
        'Income Certificate (if applicable)',
      ],
      feeAmount: 'Free',
      feeNote: 'Check eligibility and enroll free via official portals or empaneled centers.',
      processingTime: '7–15 working days',
      instructions: [
        'Check family eligibility using your registered mobile number or ID.',
        'Confirm spelling and birth year of every household member.',
        'Complete e-KYC verification online or at an authorized center.',
        'Download and store your digital beneficiary card safely.',
      ],
      officialLinks: [
        OfficialLinkEntity(
          label: 'PM-JAY Official Portal',
          url: 'https://pmjay.gov.in/',
          note: 'Eligibility check & empaneled hospital search',
        ),
        OfficialLinkEntity(
          label: 'Beneficiary NHA Portal',
          url: 'https://beneficiary.nha.gov.in/',
          note: 'e-KYC & card download',
        ),
      ],
      tags: ['welfare', 'medical', 'insurance', 'scheme'],
    ),
    DirectoryFormEntity(
      id: 'dir_scheme_feedback',
      title: 'Citizen Scheme Feedback',
      description:
          'Share ratings, service turnaround insights, and improvement ideas for local schemes.',
      categoryId: 'government_schemes',
      categoryLabel: 'Government Schemes',
      icon: Icons.assured_workload_outlined,
      accentColor: Color(0xFF1E3A8A),
      estimatedMinutes: 2,
      difficulty: FormDifficulty.easy,
      popularityScore: 84,
      stepCount: 3,
      linkedTemplateId: 'product_feedback',
      purpose:
          'Collects structured citizen feedback on public service quality, processing delays, and accessibility to help improve delivery.',
      eligibility: [
        'Any citizen or resident who interacted with a public service scheme.',
      ],
      requiredDocuments: [
        'Optional Application / Grievance Reference ID',
      ],
      feeAmount: 'Free',
      feeNote: 'Submitting feedback or public grievances is always free.',
      processingTime: '2–7 working days for acknowledgement',
      instructions: [
        'Rate your overall experience honestly using the 1–5 star scale.',
        'Include specific scheme name and office location if relevant.',
        'Describe issues clearly and constructively in a few sentences.',
        'Keep your reference number handy if you request a follow-up.',
      ],
      officialLinks: [
        OfficialLinkEntity(
          label: 'CPGRAMS Public Grievance Portal',
          url: 'https://pgportal.gov.in/',
          note: 'Submit & track official citizen feedback',
        ),
      ],
      tags: ['feedback', 'citizen', 'government', 'rating'],
    ),
  ];
}
