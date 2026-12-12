import 'package:flutter/material.dart';

enum NoticePriority {
  normal,
  important,
  urgent,
}

class NoticeAttachment {
  final String fileName;
  final String fileSize;
  final IconData icon;

  const NoticeAttachment({
    required this.fileName,
    required this.fileSize,
    this.icon = Icons.picture_as_pdf_rounded,
  });
}

class NoticeItem {
  final String id;
  final String titleEn;
  final String titleKm;
  final String contentEn;
  final String contentKm;
  final String categoryKey; // 'hrPolicy', 'holiday', 'event', 'general', 'urgent'
  final NoticePriority priority;
  final String publishedBy;
  final DateTime publishedAt;
  final bool isPinned;
  final bool isRead;
  final bool isAcknowledged;
  final bool requiresAcknowledgment;
  final List<NoticeAttachment> attachments;
  final String targetAudience;

  const NoticeItem({
    required this.id,
    required this.titleEn,
    required this.titleKm,
    required this.contentEn,
    required this.contentKm,
    required this.categoryKey,
    this.priority = NoticePriority.normal,
    required this.publishedBy,
    required this.publishedAt,
    this.isPinned = false,
    this.isRead = false,
    this.isAcknowledged = false,
    this.requiresAcknowledgment = false,
    this.attachments = const [],
    this.targetAudience = 'All Employees',
  });

  String getTitle(bool isKhmer) => isKhmer ? titleKm : titleEn;
  String getContent(bool isKhmer) => isKhmer ? contentKm : contentEn;

  NoticeItem copyWith({
    String? id,
    String? titleEn,
    String? titleKm,
    String? contentEn,
    String? contentKm,
    String? categoryKey,
    NoticePriority? priority,
    String? publishedBy,
    DateTime? publishedAt,
    bool? isPinned,
    bool? isRead,
    bool? isAcknowledged,
    bool? requiresAcknowledgment,
    List<NoticeAttachment>? attachments,
    String? targetAudience,
  }) {
    return NoticeItem(
      id: id ?? this.id,
      titleEn: titleEn ?? this.titleEn,
      titleKm: titleKm ?? this.titleKm,
      contentEn: contentEn ?? this.contentEn,
      contentKm: contentKm ?? this.contentKm,
      categoryKey: categoryKey ?? this.categoryKey,
      priority: priority ?? this.priority,
      publishedBy: publishedBy ?? this.publishedBy,
      publishedAt: publishedAt ?? this.publishedAt,
      isPinned: isPinned ?? this.isPinned,
      isRead: isRead ?? this.isRead,
      isAcknowledged: isAcknowledged ?? this.isAcknowledged,
      requiresAcknowledgment:
          requiresAcknowledgment ?? this.requiresAcknowledgment,
      attachments: attachments ?? this.attachments,
      targetAudience: targetAudience ?? this.targetAudience,
    );
  }

  static List<NoticeItem> getSampleNotices() {
    return [
      NoticeItem(
        id: 'NOT-2026-001',
        titleEn: 'Office Closure for Water Festival Holiday & Emergency Guidelines',
        titleKm: 'ការឈប់សម្រាកក្នុងឱកាសពិធីបុណ្យអុំទូក និងគោលការណ៍បន្ទាន់',
        contentEn:
            'Please be informed that SEENERGY CAPITAL offices will be officially closed from November 24 to November 26, 2026 in observance of the Water Festival Holiday.\n\nKey Guidelines:\n• All staff must submit their attendance timecards before 5:00 PM on Friday.\n• Branch security and 24/7 technical hotline remains on call.\n• Normal business operations will resume promptly at 8:00 AM on Monday.\n\nWishing you and your family a safe, joy-filled celebration!',
        contentKm:
            'សូមជម្រាបជូនដំណឹងដល់បុគ្គលិកទាំងអស់ឱ្យបានជ្រាបថា ការិយាល័យ SEENERGY CAPITAL នឹងត្រូវឈប់សម្រាកជាផ្លូវការចាប់ពីថ្ងៃទី ២៤ ដល់ ២៦ ខែវិច្ឆិកា ឆ្នាំ ២០២៦ ក្នុងឱកាសព្រះរាជពិធីបុណ្យអុំទូក។\n\nចំណុចសំខាន់ៗ៖\n• បុគ្គលិកទាំងអស់ត្រូវបញ្ជូនរបាយការណ៍វត្តមានមុនម៉ោង ៥:០០ ល្ងាច ថ្ងៃសុក្រ។\n• ផ្នែកសន្តិសុខ និងក្រុមការងារបច្ចេកទេសប្រចាំការ ២៤/៧ នៅតែបម្រើសេវាជាធម្មតា។\n• ការិយាល័យនឹងបើកដំណើរការឡើងវិញនៅម៉ោង ៨:០០ ព្រឹក ថ្ងៃចន្ទ។\n\nសូមជូនពរលោកអ្នក និងក្រុមគ្រួសារជួបតែសេចក្តីសុខ និងសុភមង្គល!',
        categoryKey: 'holiday',
        priority: NoticePriority.urgent,
        publishedBy: 'HR Operations',
        publishedAt: DateTime.now().subtract(const Duration(hours: 3)),
        isPinned: true,
        isRead: false,
        requiresAcknowledgment: true,
        attachments: const [
          NoticeAttachment(
            fileName: 'Water_Festival_Holiday_Roster_2026.pdf',
            fileSize: '1.4 MB',
          ),
          NoticeAttachment(
            fileName: 'Emergency_Contact_Directory.pdf',
            fileSize: '820 KB',
          ),
        ],
      ),
      NoticeItem(
        id: 'NOT-2026-002',
        titleEn: 'Updated 2026 Annual Leave & Overtime Compensation Policy',
        titleKm: 'គោលការណ៍កែសម្រួលស្តីពីច្បាប់ឈប់សម្រាកប្រចាំឆ្នាំ និងការបន្ថែមម៉ោងឆ្នាំ ២០២៦',
        contentEn:
            'The Board of Directors has approved the revised HR Leave & Compensation Policy effective immediately:\n\n1. Annual Leave Carry-Forward: Up to 6 unused days can now be carried forward into Q1 2027.\n2. Overtime Approval SLA: Requests must be approved by Department Line Managers at least 24 hours prior.\n3. Compassionate Leave: Extended to 5 working days for direct family members.\n\nPlease review the attached official policy handbook and submit your acknowledgment below.',
        contentKm:
            'ក្រុមប្រឹក្សាភិបាលបានអនុម័តគោលការណ៍ធនធានមនុស្សថ្មីស្តីពីច្បាប់សម្រាក និងការបើកប្រាក់បំណាច់បន្ថែមម៉ោង៖\n\n១. ការបង្វែរច្បាប់សម្រាកប្រចាំឆ្នាំ៖ អនុញ្ញាតឱ្យផ្ទេរថ្ងៃសម្រាកដែលនៅសល់រហូតដល់ ៦ ថ្ងៃ ទៅត្រីមាសទី ១ ឆ្នាំ ២០២៧។\n២. ការស្នើសុំបន្ថែមម៉ោង៖ ត្រូវមានការអនុម័តពីប្រធានផ្នែកយ៉ាងតិច ២៤ ម៉ោងមុន។\n៣. ច្បាប់សម្រាកពិសេសគ្រួសារ៖ បង្កើនរហូតដល់ ៥ ថ្ងៃធ្វើការសម្រាប់សមាជិកគ្រួសារផ្ទាល់។\n\nសូមពិនិត្យមើលសៀវភៅណែនាំផ្លូវការដែលបានភ្ជាប់ ហើយចុចទទួលស្គាល់ខាងក្រោម។',
        categoryKey: 'hrPolicy',
        priority: NoticePriority.important,
        publishedBy: 'People & Culture Dept',
        publishedAt: DateTime.now().subtract(const Duration(days: 1)),
        isPinned: true,
        isRead: false,
        requiresAcknowledgment: true,
        attachments: const [
          NoticeAttachment(
            fileName: 'HR_Leave_Policy_Handbook_v2.4.pdf',
            fileSize: '2.8 MB',
          ),
        ],
      ),
      NoticeItem(
        id: 'NOT-2026-003',
        titleEn: 'Annual Company Gala Dinner & Recognition Awards 2026',
        titleKm: 'ពិធីជប់លៀងប្រចាំឆ្នាំ និងការផ្តល់រង្វាន់បុគ្គលិកឆ្នើម ២០២៦',
        contentEn:
            'We are thrilled to invite all staff to the SEENERGY Gala Dinner 2026!\n\n• Date: Friday, December 18, 2026\n• Time: 6:00 PM – 10:30 PM\n• Venue: Grand Ballroom, Sokha Phnom Penh Hotel\n• Dress Code: Elegant Evening / Navy Blue & Gold\n\nFree round-trip shuttle transportation will depart from Headquarters at 5:00 PM.',
        contentKm:
            'យើងខ្ញុំមានសេចក្តីរំភើបរីករាយសូមគោរពអញ្ជើញបុគ្គលិកទាំងអស់ចូលរួមពិធីជប់លៀងប្រចាំឆ្នាំ ២០២៦!\n\n• កាលបរិច្ឆេទ៖ ថ្ងៃសុក្រ ទី ១៨ ខែធ្នូ ឆ្នាំ ២០២៦\n• ពេលវេលា៖ ម៉ោង ៦:០០ ល្ងាច ដល់ ១០:៣០ យប់\n• ទីកន្លែង៖ សណ្ឋាគារ សុខា ភ្នំពេញ (Grand Ballroom)\n• សម្លៀកបំពាក់៖ ពណ៌ខៀវចាស់ និងមាស (Navy Blue & Gold)\n\nមានរថយន្តក្រុងជូនដំណើរចេញពីការិយាល័យកណ្តាលនៅម៉ោង ៥:០០ ល្ងាច។',
        categoryKey: 'event',
        priority: NoticePriority.normal,
        publishedBy: 'Internal Communications',
        publishedAt: DateTime.now().subtract(const Duration(days: 2)),
        isPinned: false,
        isRead: true,
        requiresAcknowledgment: false,
        attachments: const [
          NoticeAttachment(
            fileName: 'Gala_Dinner_Invitation_and_Seat_Map.pdf',
            fileSize: '3.1 MB',
          ),
        ],
      ),
      NoticeItem(
        id: 'NOT-2026-004',
        titleEn: 'Scheduled Core HRMS Cloud Platform Maintenance',
        titleKm: 'ការថែទាំប្រព័ន្ធ HRMS Cloud តាមកាលវិភាគ',
        contentEn:
            'IT Infrastructure will be performing routine security patching and server upgrades this coming Sunday from 01:00 AM to 04:00 AM.\n\nDuring this window, Clock-in via Mobile and the Web Portal may experience intermittent downtime. Attendance records will sync automatically once services resume.',
        contentKm:
            'ផ្នែកបច្ចេកវិទ្យាព័ត៌មាន (IT) នឹងធ្វើការអាប់ដេតប្រព័ន្ធសុវត្ថិភាពម៉ាស៊ីនមេនៅថ្ងៃអាទិត្យនេះ ចាប់ពីម៉ោង ០១:០០ ដល់ ០៤:០០ ទៀបភ្លឺ។\n\nក្នុងអំឡុងពេលនេះ ការកត់ត្រាវត្តមានលើទូរស័ព្ទ និងគេហទំព័រអាចមានការរអាក់រអួលបណ្តោះអាសន្ន។ ទិន្នន័យវត្តមាននឹងធ្វើសមកាលកម្មដោយស្វ័យប្រវត្តិនៅពេលប្រព័ន្ធដំណើរការឡើងវិញ។',
        categoryKey: 'general',
        priority: NoticePriority.normal,
        publishedBy: 'IT Infrastructure',
        publishedAt: DateTime.now().subtract(const Duration(days: 4)),
        isPinned: false,
        isRead: true,
        requiresAcknowledgment: false,
      ),
      NoticeItem(
        id: 'NOT-2026-005',
        titleEn: 'Urgent: Monthly Timesheet & Overtime Submission Deadline',
        titleKm: 'បន្ទាន់៖ កាលបរិច្ឆេទកំណត់បញ្ជូនតារាងម៉ោងធ្វើការ និងបន្ថែមម៉ោង',
        contentEn:
            'All staff members and department leads are reminded that timesheet cut-off for payroll calculation is the 25th of every month at 6:00 PM. Unsubmitted or unapproved hours may be deferred to the next payroll cycle.',
        contentKm:
            'សូមរំលឹកដល់បុគ្គលិក និងប្រធានផ្នែកទាំងអស់ថា កាលបរិច្ឆេទកំណត់បញ្ជូនតារាងម៉ោងធ្វើការសម្រាប់គិតប្រាក់បៀវត្សរ៍ គឺត្រឹមថ្ងៃទី ២៥ វេលាម៉ោង ៦:០០ ល្ងាច។ ការស្នើសុំដែលមិនទាន់បានអនុម័ត នឹងត្រូវពន្យារពេលទៅវដ្តបើកប្រាក់ខែបន្ទាប់។',
        categoryKey: 'urgent',
        priority: NoticePriority.urgent,
        publishedBy: 'Payroll Operations',
        publishedAt: DateTime.now().subtract(const Duration(days: 5)),
        isPinned: false,
        isRead: true,
        requiresAcknowledgment: false,
      ),
    ];
  }
}

