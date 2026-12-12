import 'package:flutter/material.dart';

/// AppLocalizations handles bilingual strings for English (en) and Khmer (km).
class AppLocalizations {
  final Locale locale;

  AppLocalizations(this.locale);

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations) ??
        AppLocalizations(const Locale('en'));
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  static const List<Locale> supportedLocales = [
    Locale('en'),
    Locale('km'),
  ];

  static final Map<String, Map<String, String>> _localizedValues = {
    'en': {
      // Login Strings
      'brandName': 'SEENERGY',
      'brandSubtitle': 'CAPITAL',
      'signIn': 'Sign In',
      'welcomeBack': 'Welcome back! Enter your details to continue.',
      'emailLabel': 'EMAIL ADDRESS *',
      'emailHint': 'Email Address',
      'passwordLabel': 'PASSWORD *',
      'passwordHint': 'Password',
      'logIn': 'Log In',
      'securityFooter': 'Protected by Enterprise Security',
      'copyright': '© SEENERGY CAPITAL. All rights reserved.',
      'language': 'Language',
      'english': 'English',
      'khmer': 'ភាសាខ្មែរ',
      'testAccountHint': 'Test Account: admin@seenergy.com / password123',
      'autoFillTest': 'Auto-fill Test Account',
      'emptyEmailError': 'Please enter your email',
      'invalidEmailError': 'Please enter a valid email address',
      'emptyPasswordError': 'Please enter your password',
      'loginFailedError': 'Invalid email or password (Use admin@seenergy.com / password123)',

      // HRMS Strings
      'hrmsPortal': 'HRMS Portal',
      'dashboard': 'HR Dashboard',
      'greetingAdmin': 'Welcome back, Admin',
      'roleTitle': 'HR Operations Manager',
      'clockIn': 'Clock In',
      'clockedIn': 'Clocked In',
      'quickStats': 'Overview Today',
      'totalEmployees': 'Total Staff',
      'attendanceRate': 'Attendance',
      'onLeave': 'On Leave',
      'pendingApprovals': 'Approvals',
      'hrModules': 'HR Management',
      'moduleEmployees': 'Employees',
      'moduleAttendance': 'Attendance',
      'moduleLeaves': 'Leave Requests',
      'modulePayroll': 'Payroll',
      'modulePerformance': 'Performance',
      'moduleAnnouncements': 'Notices',
      'recentActivity': 'Recent Activity',
      'activity1': 'Dara Sok submitted an Annual Leave request',
      'activity2': 'Monthly Payroll processed for October',
      'activity3': 'Bopha Vong clocked in at 08:24 AM',
      'logoutConfirm': 'Do you want to log out?',
      'logout': 'Log Out',
      'cancel': 'Cancel',

      // Notice / Announcement Strings
      'notices': 'Notices',
      'allNotices': 'All',
      'urgent': 'Urgent',
      'hrPolicy': 'HR Policy',
      'holiday': 'Holiday',
      'event': 'Event',
      'general': 'General',
      'searchNotices': 'Search notices...',
      'markAllRead': 'Mark all as read',
      'allReadSuccess': 'All notices marked as read',
      'pinnedNotice': 'Pinned Announcement',
      'acknowledged': 'Acknowledged',
      'acknowledgeBtn': 'I have read and acknowledged',
      'createNotice': 'Create Notice',
      'noticeTitle': 'Notice Title',
      'noticeContent': 'Notice Content',
      'noticeCategory': 'Category',
      'noticePriority': 'Priority',
      'publishNotice': 'Publish Notice',
      'noticeCreatedSuccess': 'Notice published successfully',
      'noNoticesFound': 'No notices found',
      'attachments': 'Attachments',
      'downloadAttachment': 'Download',
      'pinToTop': 'Pin to top',
      'requiresAcknowledge': 'Requires Employee Acknowledgment',
      'urgentNoticeTag': 'URGENT',
      'pinnedTag': 'PINNED',
      'viewDetails': 'View Details',
      'targetAudience': 'Audience',
      'allEmployees': 'All Employees',
      'urgentFilter': 'Urgent',
      'fillRequiredFields': 'Please fill in all required fields',
      'attachmentDownloaded': 'Attachment downloaded',
    },
    'km': {
      // Login Strings
      'brandName': 'SEENERGY',
      'brandSubtitle': 'CAPITAL',
      'signIn': 'ចូលគណនី',
      'welcomeBack': 'សូមស្វាគមន៍ត្រឡប់មកវិញ! សូមបញ្ចូលព័ត៌មានរបស់អ្នកដើម្បីបន្ត។',
      'emailLabel': 'អាសយដ្ឋានអ៊ីមែល *',
      'emailHint': 'បញ្ចូលអាសយដ្ឋានអ៊ីមែល',
      'passwordLabel': 'ពាក្យសម្ងាត់ *',
      'passwordHint': 'បញ្ចូលពាក្យសម្ងាត់',
      'logIn': 'ចូលគណនី',
      'securityFooter': 'ការពារដោយប្រព័ន្ធសុវត្ថិភាពកម្រិតសហគ្រាស',
      'copyright': '© SEENERGY CAPITAL. រក្សាសិទ្ធិគ្រប់យ៉ាង។',
      'language': 'ភាសា',
      'english': 'English',
      'khmer': 'ភាសាខ្មែរ',
      'testAccountHint': 'គណនីសាកល្បង៖ admin@seenergy.com / password123',
      'autoFillTest': 'បំពេញគណនីសាកល្បង',
      'emptyEmailError': 'សូមបញ្ចូលអាសយដ្ឋានអ៊ីមែលរបស់អ្នក',
      'invalidEmailError': 'ទម្រង់អ៊ីមែលមិនត្រឹមត្រូវទេ',
      'emptyPasswordError': 'សូមបញ្ចូលពាក្យសម្ងាត់របស់អ្នក',
      'loginFailedError': 'អ៊ីមែល ឬពាក្យសម្ងាត់មិនត្រឹមត្រូវ (សូមប្រើ admin@seenergy.com / password123)',

      // HRMS Strings
      'hrmsPortal': 'ប្រព័ន្ធគ្រប់គ្រងធនធានមនុស្ស (HRMS)',
      'dashboard': 'ផ្ទាំងព័ត៌មាន HR',
      'greetingAdmin': 'សូមស្វាគមន៍ត្រឡប់មកវិញ, Admin',
      'roleTitle': 'អ្នកគ្រប់គ្រងធនធានមនុស្ស',
      'clockIn': 'កត់ត្រាម៉ោងចូល',
      'clockedIn': 'បានចូលធ្វើការរួចរាល់',
      'quickStats': 'ទិដ្ឋភាពទូទៅថ្ងៃនេះ',
      'totalEmployees': 'បុគ្គលិកសរុប',
      'attendanceRate': 'វត្តមាន',
      'onLeave': 'សុំច្បាប់',
      'pendingApprovals': 'ការអនុម័ត',
      'hrModules': 'ផ្នែកគ្រប់គ្រងទូទៅ',
      'moduleEmployees': 'បុគ្គលិក',
      'moduleAttendance': 'វត្តមាន',
      'moduleLeaves': 'ច្បាប់សម្រាក',
      'modulePayroll': 'ប្រាក់បៀវត្សរ៍',
      'modulePerformance': 'ការវាយតម្លៃ',
      'moduleAnnouncements': 'សេចក្តីជូនដំណឹង',
      'recentActivity': 'សកម្មភាពថ្មីៗ',
      'activity1': 'សុខ តារា បានដាក់ពាក្យសុំច្បាប់សម្រាកប្រចាំឆ្នាំ',
      'activity2': 'បានបើកផ្តល់ប្រាក់បៀវត្សរ៍ប្រចាំខែតុលា',
      'activity3': 'វង្ស បុប្ផា បានកត់ត្រាវត្តមាននៅម៉ោង ០៨:២៤ ព្រឹក',
      'logoutConfirm': 'តើអ្នកពិតជាចង់ចាកចេញមែនទេ?',
      'logout': 'ចាកចេញ',
      'cancel': 'បោះបង់',

      // Notice / Announcement Strings
      'notices': 'សេចក្តីជូនដំណឹង',
      'allNotices': 'ទាំងអស់',
      'urgent': 'បន្ទាន់',
      'hrPolicy': 'គោលការណ៍ HR',
      'holiday': 'ថ្ងៃឈប់សម្រាក',
      'event': 'ព្រឹត្តិការណ៍',
      'general': 'ទូទៅ',
      'searchNotices': 'ស្វែងរកសេចក្តីជូនដំណឹង...',
      'markAllRead': 'កំណត់ថាបានអានទាំងអស់',
      'allReadSuccess': 'បានកំណត់ថាបានអានសេចក្តីជូនដំណឹងទាំងអស់',
      'pinnedNotice': 'សេចក្តីជូនដំណឹងសំខាន់',
      'acknowledged': 'បានទទួលស្គាល់រួចរាល់',
      'acknowledgeBtn': 'ខ្ញុំបានអាន និងយល់ព្រម',
      'createNotice': 'បង្កើតសេចក្តីជូនដំណឹង',
      'noticeTitle': 'ចំណងជើងសេចក្តីជូនដំណឹង',
      'noticeContent': 'ខ្លឹមសារសេចក្តីជូនដំណឹង',
      'noticeCategory': 'ប្រភេទ',
      'noticePriority': 'កម្រិតអាទិភាព',
      'publishNotice': 'ផ្សព្វផ្សាយសេចក្តីជូនដំណឹង',
      'noticeCreatedSuccess': 'បានផ្សព្វផ្សាយសេចក្តីជូនដំណឹងដោយជោគជ័យ',
      'noNoticesFound': 'មិនមានសេចក្តីជូនដំណឹងទេ',
      'attachments': 'ឯកសារភ្ជាប់',
      'downloadAttachment': 'ទាញយក',
      'pinToTop': 'ខ្ទាស់ទៅលើគេ',
      'requiresAcknowledge': 'ទាមទារឱ្យបុគ្គលិកបញ្ជាក់ការអាន',
      'urgentNoticeTag': 'បន្ទាន់',
      'pinnedTag': 'សំខាន់',
      'viewDetails': 'មើលលម្អិត',
      'targetAudience': 'អ្នកទទួល',
      'allEmployees': 'បុគ្គលិកទាំងអស់',
      'urgentFilter': 'បន្ទាន់',
      'fillRequiredFields': 'សូមបំពេញព័ត៌មានដែលចាំបាច់',
      'attachmentDownloaded': 'បានទាញយកឯកសារភ្ជាប់',
    },
  };

  String _get(String key) {
    return _localizedValues[locale.languageCode]?[key] ??
        _localizedValues['en']?[key] ??
        key;
  }

  // Login Getters
  String get brandName => _get('brandName');
  String get brandSubtitle => _get('brandSubtitle');
  String get signIn => _get('signIn');
  String get welcomeBack => _get('welcomeBack');
  String get emailLabel => _get('emailLabel');
  String get emailHint => _get('emailHint');
  String get passwordLabel => _get('passwordLabel');
  String get passwordHint => _get('passwordHint');
  String get logIn => _get('logIn');
  String get securityFooter => _get('securityFooter');
  String get copyright => _get('copyright');
  String get language => _get('language');
  String get english => _get('english');
  String get khmer => _get('khmer');
  String get testAccountHint => _get('testAccountHint');
  String get autoFillTest => _get('autoFillTest');
  String get emptyEmailError => _get('emptyEmailError');
  String get invalidEmailError => _get('invalidEmailError');
  String get emptyPasswordError => _get('emptyPasswordError');
  String get loginFailedError => _get('loginFailedError');

  // HRMS Getters
  String get hrmsPortal => _get('hrmsPortal');
  String get dashboard => _get('dashboard');
  String get greetingAdmin => _get('greetingAdmin');
  String get roleTitle => _get('roleTitle');
  String get clockIn => _get('clockIn');
  String get clockedIn => _get('clockedIn');
  String get quickStats => _get('quickStats');
  String get totalEmployees => _get('totalEmployees');
  String get attendanceRate => _get('attendanceRate');
  String get onLeave => _get('onLeave');
  String get pendingApprovals => _get('pendingApprovals');
  String get hrModules => _get('hrModules');
  String get moduleEmployees => _get('moduleEmployees');
  String get moduleAttendance => _get('moduleAttendance');
  String get moduleLeaves => _get('moduleLeaves');
  String get modulePayroll => _get('modulePayroll');
  String get modulePerformance => _get('modulePerformance');
  String get moduleAnnouncements => _get('moduleAnnouncements');
  String get recentActivity => _get('recentActivity');
  String get activity1 => _get('activity1');
  String get activity2 => _get('activity2');
  String get activity3 => _get('activity3');
  String get logoutConfirm => _get('logoutConfirm');
  String get logout => _get('logout');
  String get cancel => _get('cancel');

  // Notice Getters
  String get notices => _get('notices');
  String get allNotices => _get('allNotices');
  String get urgent => _get('urgent');
  String get hrPolicy => _get('hrPolicy');
  String get holiday => _get('holiday');
  String get event => _get('event');
  String get general => _get('general');
  String get searchNotices => _get('searchNotices');
  String get markAllRead => _get('markAllRead');
  String get allReadSuccess => _get('allReadSuccess');
  String get pinnedNotice => _get('pinnedNotice');
  String get acknowledged => _get('acknowledged');
  String get acknowledgeBtn => _get('acknowledgeBtn');
  String get createNotice => _get('createNotice');
  String get noticeTitle => _get('noticeTitle');
  String get noticeContent => _get('noticeContent');
  String get noticeCategory => _get('noticeCategory');
  String get noticePriority => _get('noticePriority');
  String get publishNotice => _get('publishNotice');
  String get noticeCreatedSuccess => _get('noticeCreatedSuccess');
  String get noNoticesFound => _get('noNoticesFound');
  String get attachments => _get('attachments');
  String get downloadAttachment => _get('downloadAttachment');
  String get pinToTop => _get('pinToTop');
  String get requiresAcknowledge => _get('requiresAcknowledge');
  String get urgentNoticeTag => _get('urgentNoticeTag');
  String get pinnedTag => _get('pinnedTag');
  String get viewDetails => _get('viewDetails');
  String get targetAudience => _get('targetAudience');
  String get allEmployees => _get('allEmployees');
  String get urgentFilter => _get('urgentFilter');
  String get fillRequiredFields => _get('fillRequiredFields');
  String get attachmentDownloaded => _get('attachmentDownloaded');
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) {
    return ['en', 'km'].contains(locale.languageCode);
  }

  @override
  Future<AppLocalizations> load(Locale locale) async {
    return AppLocalizations(locale);
  }

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}
