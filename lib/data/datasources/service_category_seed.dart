import 'package:flutter/material.dart';

import '../../domain/entities/service_category_entity.dart';

/// Six core real-world service categories rendered as cards on the dashboard.
class ServiceCategorySeed {
  ServiceCategorySeed._();

  static const List<ServiceCategoryEntity> categories = [
    ServiceCategoryEntity(
      id: 'identity',
      title: 'Identity',
      subtitle: 'ID cards & KYC updates',
      icon: Icons.badge_outlined,
      accentColor: Color(0xFF0F2547), // Deep Navy
      linkedTemplateId: 'profile_setup',
      commonForms: [
        'Aadhaar Address Update',
        'PAN Card Application',
        'Voter ID Registration',
        'Passport Renewal',
      ],
      requiredDocuments: [
        'Existing Photo ID',
        'Recent Passport Photo',
        'Date of Birth Proof',
      ],
    ),
    ServiceCategoryEntity(
      id: 'education',
      title: 'Education',
      subtitle: 'Admissions & certificates',
      icon: Icons.school_outlined,
      accentColor: Color(0xFF1D4E89), // Royal Blue
      linkedTemplateId: 'profile_setup',
      commonForms: [
        'Scholarship Application',
        'Bonafide Certificate',
        'Transfer Certificate',
        'Exam Re-evaluation',
      ],
      requiredDocuments: [
        'Student ID Card',
        'Latest Marksheet',
        'Fee Receipt',
      ],
    ),
    ServiceCategoryEntity(
      id: 'income',
      title: 'Income',
      subtitle: 'Proof & tax declarations',
      icon: Icons.account_balance_wallet_outlined,
      accentColor: Color(0xFF0E7490), // Deep Cyan Slate
      linkedTemplateId: 'community_survey',
      commonForms: [
        'Income Certificate',
        'EWS Eligibility Form',
        'Fee Reimbursement',
        'Tax Declaration Summary',
      ],
      requiredDocuments: [
        'Salary Slips / Bank Statement',
        'Identity Proof',
        'Ration or Family Card',
      ],
    ),
    ServiceCategoryEntity(
      id: 'residence',
      title: 'Residence',
      subtitle: 'Address & domicile proofs',
      icon: Icons.home_work_outlined,
      accentColor: Color(0xFF334E68), // Steel Blue Grey
      linkedTemplateId: 'community_survey',
      commonForms: [
        'Domicile Certificate',
        'Address Change Request',
        'Rental Agreement Draft',
        'Utility Connection Form',
      ],
      requiredDocuments: [
        'Electricity / Water Bill',
        'Lease Deed or Tax Receipt',
        'Identity Proof',
      ],
    ),
    ServiceCategoryEntity(
      id: 'employment',
      title: 'Employment',
      subtitle: 'Jobs & work records',
      icon: Icons.work_outline_rounded,
      accentColor: Color(0xFF3730A3), // Crisp Indigo
      linkedTemplateId: 'profile_setup',
      commonForms: [
        'Job Profile Submission',
        'Experience Verification',
        'Employment Exchange Form',
        'Relieving Letter Request',
      ],
      requiredDocuments: [
        'Updated Resume',
        'Offer / Appointment Letter',
        'Academic Certificates',
      ],
    ),
    ServiceCategoryEntity(
      id: 'government_schemes',
      title: 'Government Schemes',
      subtitle: 'Welfare & subsidies',
      icon: Icons.assured_workload_outlined,
      accentColor: Color(0xFF1E3A8A), // Sovereign Navy Blue
      linkedTemplateId: 'product_feedback',
      commonForms: [
        'Health Coverage Enrollment',
        'Housing Subsidy Form',
        'Senior Pension Registration',
        'Citizen Benefit Feedback',
      ],
      requiredDocuments: [
        'Identity & Address Proof',
        'Income Certificate',
        'Bank Passbook Copy',
      ],
    ),
  ];
}
