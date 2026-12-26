import '../../domain/entities/help_center_entity.dart';

/// Curated searchable FAQs covering Formly's key workflows.
class FaqSeed {
  FaqSeed._();

  static const List<FaqItemEntity> items = [
    FaqItemEntity(
      id: 'faq_offline',
      category: 'General',
      question: 'Does Formly work without an internet connection?',
      answer:
          'Yes. All form templates, directory guides, document checklists, sample forms, quizzes, and saved bookmarks work 100% offline on your device.',
    ),
    FaqItemEntity(
      id: 'faq_official_submit',
      category: 'General',
      question: 'Does Formly submit government applications directly?',
      answer:
          'No. Formly helps you prepare with eligibility checks, required document checklists, sample forms, and step-by-step guidance. Always submit final forms using the Official Links inside each form page.',
    ),
    FaqItemEntity(
      id: 'faq_smart_search',
      category: 'Forms & Guides',
      question: 'How does Smart Search find the right form?',
      answer:
          'Smart Search checks form names, categories, keywords/tags, required documents, and descriptions — ranking exact title matches first and saving your recent search history locally.',
    ),
    FaqItemEntity(
      id: 'faq_step_tracking',
      category: 'Forms & Guides',
      question: 'Are my step-by-step guide checkmarks saved?',
      answer:
          'Yes. Every completed step in an interactive guide is automatically saved and resumed right where you left off when you return.',
    ),
    FaqItemEntity(
      id: 'faq_checklists',
      category: 'Checklists',
      question: 'How do Document Checklists track readiness?',
      answer:
          'Tick each required document you have ready on a form detail page or inside the Document Checklists hub. Progress bars update live and incomplete checklists surface reminders in Notifications.',
    ),
    FaqItemEntity(
      id: 'faq_eligibility',
      category: 'Forms & Guides',
      question: 'Are Eligibility Checker results official?',
      answer:
          'Eligibility Checker results are preliminary guidance based on your age, annual income bracket, and residence status. Always verify final criteria on the official portal before applying.',
    ),
    FaqItemEntity(
      id: 'faq_saved_folders',
      category: 'Checklists',
      question: 'Can I organize bookmarked forms into custom folders?',
      answer:
          'Yes. Open Saved Guides and tap the New Collection icon in the top bar to create custom folders such as "College Docs" or "Family", then move any bookmarked form into them.',
    ),
    FaqItemEntity(
      id: 'faq_firebase_sync',
      category: 'Accounts & Sync',
      question: 'How do I enable Firebase Cloud Sync across devices?',
      answer:
          'Formly runs safely in Local Mode until connected. Follow FIREBASE_SETUP.md to run `flutterfire configure`, add your project options, and deploy firestore.rules to activate live sync.',
    ),
    FaqItemEntity(
      id: 'faq_guest_mode',
      category: 'Accounts & Sync',
      question: 'What happens to my data in Guest Mode?',
      answer:
          'Guest Mode lets you use every offline wizard, checklist, bookmark, and quiz immediately with no account. Your local data stays on your device even if you exit Guest Mode.',
    ),
    FaqItemEntity(
      id: 'faq_report_outdated',
      category: 'General',
      question: 'What if a fee, link, or instruction looks outdated?',
      answer:
          'Use the "Report Info" option right inside this Help Centre to flag the form name and issue type so it can be reviewed and updated quickly.',
    ),
  ];
}
