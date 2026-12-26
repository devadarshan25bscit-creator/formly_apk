import '../../domain/entities/notification_entity.dart';

/// Curated verified announcements shown in the Notifications Center.
class VerifiedAnnouncementsSeed {
  VerifiedAnnouncementsSeed._();

  static const List<AppNotificationEntity> announcements = [
    AppNotificationEntity(
      id: 'ann_scholarship_2026',
      type: NotificationType.announcement,
      title: 'Scholarship Checklist Window Open',
      body:
          'Verify your latest marksheet, income certificate, and bank IFSC details before applying on the National Scholarship Portal.',
      timestampLabel: 'Verified · Dec 2026',
      isVerified: true,
      linkedFormId: 'dir_scholarship',
    ),
    AppNotificationEntity(
      id: 'ann_pan_ekyc',
      type: NotificationType.announcement,
      title: 'Updated PAN Form 49A Guidance',
      body:
          'Review our sample PAN form to avoid DD/MM/YYYY date swaps and white-paper signature scan issues.',
      timestampLabel: 'Verified · Dec 2026',
      isVerified: true,
      linkedFormId: 'dir_pan_application',
    ),
    AppNotificationEntity(
      id: 'ann_aadhaar_proofs',
      type: NotificationType.announcement,
      title: 'Reminder: Use Recent Address Proofs',
      body:
          'Always upload uncropped utility bills or bank statements issued within the last 3 months for Aadhaar updates.',
      timestampLabel: 'Verified · Dec 2026',
      isVerified: true,
      linkedFormId: 'dir_aadhaar_update',
    ),
  ];
}
