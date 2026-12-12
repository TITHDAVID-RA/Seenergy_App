import 'package:flutter/material.dart';
import '../localization/app_localizations.dart';
import '../localization/language_controller.dart';
import '../model/notice.dart';
import 'notice_detail_screen.dart';

class NoticesScreen extends StatefulWidget {
  const NoticesScreen({super.key});

  @override
  State<NoticesScreen> createState() => _NoticesScreenState();
}

class _NoticesScreenState extends State<NoticesScreen> {
  late List<NoticeItem> _notices;
  String _selectedCategory = 'all';
  String _searchQuery = '';
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _notices = NoticeItem.getSampleNotices();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  int get _unreadCount => _notices.where((n) => !n.isRead).length;

  List<NoticeItem> get _filteredNotices {
    return _notices.where((notice) {
      final isKhmer = LanguageController.instance.isKhmer;
      final matchesCategory = _selectedCategory == 'all' ||
          (_selectedCategory == 'urgent'
              ? notice.priority == NoticePriority.urgent
              : notice.categoryKey == _selectedCategory);

      final query = _searchQuery.trim().toLowerCase();
      final matchesSearch = query.isEmpty ||
          notice.getTitle(isKhmer).toLowerCase().contains(query) ||
          notice.getContent(isKhmer).toLowerCase().contains(query);

      return matchesCategory && matchesSearch;
    }).toList();
  }

  void _markAllAsRead() {
    setState(() {
      _notices = _notices.map((n) => n.copyWith(isRead: true)).toList();
    });

    final l10n = AppLocalizations.of(context);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(l10n.allReadSuccess),
        duration: const Duration(seconds: 2),
        backgroundColor: const Color(0xFF10B981),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _openNoticeDetail(NoticeItem notice) async {
    final updatedNotice = await Navigator.push<NoticeItem>(
      context,
      MaterialPageRoute(
        builder: (_) => NoticeDetailScreen(notice: notice),
      ),
    );

    if (updatedNotice != null) {
      setState(() {
        final index = _notices.indexWhere((n) => n.id == updatedNotice.id);
        if (index != -1) {
          _notices[index] = updatedNotice;
        }
      });
    }
  }

  void _showCreateNoticeDialog() {
    final l10n = AppLocalizations.of(context);
    final isKhmer = LanguageController.instance.isKhmer;

    final titleController = TextEditingController();
    final contentController = TextEditingController();
    String categoryKey = 'general';
    NoticePriority priority = NoticePriority.normal;
    bool isPinned = false;
    bool requiresAcknowledgment = false;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (dialogCtx, setModalState) {
            return Padding(
              padding: EdgeInsets.only(
                left: 20,
                right: 20,
                top: 20,
                bottom: MediaQuery.of(dialogCtx).viewInsets.bottom + 20,
              ),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          l10n.createNotice,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF0F172A),
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.close_rounded,
                              color: Color(0xFF64748B)),
                          onPressed: () => Navigator.pop(dialogCtx),
                        ),
                      ],
                    ),
                    const Divider(height: 1, color: Color(0xFFE2E8F0)),
                    const SizedBox(height: 16),

                    // Title Input
                    TextField(
                      controller: titleController,
                      decoration: InputDecoration(
                        labelText: '${l10n.noticeTitle} *',
                        hintText: isKhmer
                            ? 'ឧទាហរណ៍៖ ការឈប់សម្រាកបុណ្យចូលឆ្នាំ'
                            : 'e.g. Office Relocation Update',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                        contentPadding: const EdgeInsets.symmetric(
                            horizontal: 14, vertical: 12),
                      ),
                    ),
                    const SizedBox(height: 14),

                    // Category & Priority Row
                    Row(
                      children: [
                        Expanded(
                          child: DropdownButtonFormField<String>(
                            value: categoryKey,
                            decoration: InputDecoration(
                              labelText: l10n.noticeCategory,
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                              contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 12, vertical: 8),
                            ),
                            items: [
                              DropdownMenuItem(
                                  value: 'general', child: Text(l10n.general)),
                              DropdownMenuItem(
                                  value: 'hrPolicy',
                                  child: Text(l10n.hrPolicy)),
                              DropdownMenuItem(
                                  value: 'holiday', child: Text(l10n.holiday)),
                              DropdownMenuItem(
                                  value: 'event', child: Text(l10n.event)),
                            ],
                            onChanged: (val) {
                              if (val != null) {
                                setModalState(() => categoryKey = val);
                              }
                            },
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: DropdownButtonFormField<NoticePriority>(
                            value: priority,
                            decoration: InputDecoration(
                              labelText: l10n.noticePriority,
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                              contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 12, vertical: 8),
                            ),
                            items: [
                              DropdownMenuItem(
                                value: NoticePriority.normal,
                                child: Text(isKhmer ? 'ធម្មតា' : 'Normal'),
                              ),
                              DropdownMenuItem(
                                value: NoticePriority.important,
                                child: Text(isKhmer ? 'សំខាន់' : 'Important'),
                              ),
                              DropdownMenuItem(
                                value: NoticePriority.urgent,
                                child: Text(l10n.urgent),
                              ),
                            ],
                            onChanged: (val) {
                              if (val != null) {
                                setModalState(() => priority = val);
                              }
                            },
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),

                    // Content Input
                    TextField(
                      controller: contentController,
                      maxLines: 4,
                      decoration: InputDecoration(
                        labelText: '${l10n.noticeContent} *',
                        hintText: isKhmer
                            ? 'បញ្ចូលព័ត៌មានលម្អិតនៃសេចក្តីជូនដំណឹង...'
                            : 'Enter the full announcement details...',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                        contentPadding: const EdgeInsets.all(14),
                      ),
                    ),
                    const SizedBox(height: 12),

                    // Pin & Acknowledgment Switches
                    SwitchListTile(
                      dense: true,
                      contentPadding: EdgeInsets.zero,
                      title: Text(
                        l10n.pinToTop,
                        style: const TextStyle(
                            fontSize: 13, fontWeight: FontWeight.w600),
                      ),
                      value: isPinned,
                      activeColor: const Color(0xFF2563EB),
                      onChanged: (val) => setModalState(() => isPinned = val),
                    ),
                    SwitchListTile(
                      dense: true,
                      contentPadding: EdgeInsets.zero,
                      title: Text(
                        l10n.requiresAcknowledge,
                        style: const TextStyle(
                            fontSize: 13, fontWeight: FontWeight.w600),
                      ),
                      value: requiresAcknowledgment,
                      activeColor: const Color(0xFF2563EB),
                      onChanged: (val) =>
                          setModalState(() => requiresAcknowledgment = val),
                    ),
                    const SizedBox(height: 18),

                    // Publish Button
                    ElevatedButton(
                      onPressed: () {
                        if (titleController.text.trim().isEmpty ||
                            contentController.text.trim().isEmpty) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(l10n.fillRequiredFields),
                              backgroundColor: const Color(0xFFEF4444),
                            ),
                          );
                          return;
                        }

                        final newNotice = NoticeItem(
                          id: 'NOT-${DateTime.now().millisecondsSinceEpoch}',
                          titleEn: titleController.text.trim(),
                          titleKm: titleController.text.trim(),
                          contentEn: contentController.text.trim(),
                          contentKm: contentController.text.trim(),
                          categoryKey: categoryKey,
                          priority: priority,
                          publishedBy: 'HR Management',
                          publishedAt: DateTime.now(),
                          isPinned: isPinned,
                          isRead: true,
                          requiresAcknowledgment: requiresAcknowledgment,
                          attachments: const [],
                        );

                        setState(() {
                          _notices.insert(0, newNotice);
                        });

                        Navigator.pop(dialogCtx);

                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(l10n.noticeCreatedSuccess),
                            backgroundColor: const Color(0xFF10B981),
                          ),
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF2563EB),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                        elevation: 0,
                      ),
                      child: Text(
                        l10n.publishNotice,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Color _getCategoryColor(String key) {
    switch (key) {
      case 'urgent':
        return const Color(0xFFEF4444);
      case 'hrPolicy':
        return const Color(0xFF2563EB);
      case 'holiday':
        return const Color(0xFFF59E0B);
      case 'event':
        return const Color(0xFF10B981);
      default:
        return const Color(0xFF64748B);
    }
  }

  String _getCategoryLabel(String key, AppLocalizations l10n) {
    switch (key) {
      case 'urgent':
        return l10n.urgent;
      case 'hrPolicy':
        return l10n.hrPolicy;
      case 'holiday':
        return l10n.holiday;
      case 'event':
        return l10n.event;
      default:
        return l10n.general;
    }
  }

  String _formatRelativeTime(DateTime dt, bool isKhmer) {
    final diff = DateTime.now().difference(dt);
    if (diff.inMinutes < 60) {
      return isKhmer
          ? '${diff.inMinutes} នាទីមុន'
          : '${diff.inMinutes} mins ago';
    } else if (diff.inHours < 24) {
      return isKhmer
          ? '${diff.inHours} ម៉ោងមុន'
          : '${diff.inHours} hours ago';
    } else {
      return isKhmer
          ? '${diff.inDays} ថ្ងៃមុន'
          : '${diff.inDays} days ago';
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isKhmer = LanguageController.instance.isKhmer;
    final filtered = _filteredNotices;

    // Segregate pinned notices that match criteria
    final pinnedList = filtered.where((n) => n.isPinned).toList();
    final normalList = filtered.where((n) => !n.isPinned).toList();

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0.5,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded,
              color: Color(0xFF1E293B), size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        title: Row(
          children: [
            Text(
              l10n.notices,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Color(0xFF0F172A),
              ),
            ),
            if (_unreadCount > 0) ...[
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                decoration: BoxDecoration(
                  color: const Color(0xFFEF4444),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  '$_unreadCount',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.done_all_rounded,
                color: Color(0xFF2563EB), size: 22),
            tooltip: l10n.markAllRead,
            onPressed: _unreadCount > 0 ? _markAllAsRead : null,
          ),
          const SizedBox(width: 8),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showCreateNoticeDialog,
        backgroundColor: const Color(0xFF2563EB),
        foregroundColor: Colors.white,
        elevation: 3,
        icon: const Icon(Icons.add_rounded),
        label: Text(
          l10n.createNotice,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          await Future.delayed(const Duration(milliseconds: 600));
          setState(() {
            _notices = NoticeItem.getSampleNotices();
          });
        },
        child: Column(
          children: [
            // Search & Category Filters Bar
            Container(
              color: Colors.white,
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
              child: Column(
                children: [
                  // Search Bar
                  Container(
                    height: 44,
                    decoration: BoxDecoration(
                      color: const Color(0xFFF1F5F9),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: const Color(0xFFE2E8F0)),
                    ),
                    child: TextField(
                      controller: _searchController,
                      onChanged: (val) {
                        setState(() => _searchQuery = val);
                      },
                      style: const TextStyle(fontSize: 14),
                      decoration: InputDecoration(
                        hintText: l10n.searchNotices,
                        hintStyle: const TextStyle(
                            fontSize: 13, color: Color(0xFF94A3B8)),
                        prefixIcon: const Icon(Icons.search_rounded,
                            size: 20, color: Color(0xFF64748B)),
                        suffixIcon: _searchQuery.isNotEmpty
                            ? IconButton(
                                icon: const Icon(Icons.clear_rounded,
                                    size: 18, color: Color(0xFF64748B)),
                                onPressed: () {
                                  _searchController.clear();
                                  setState(() => _searchQuery = '');
                                },
                              )
                            : null,
                        border: InputBorder.none,
                        contentPadding: const EdgeInsets.symmetric(vertical: 10),
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),

                  // Horizontal Filter Chips
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        _buildFilterChip(
                            label: l10n.allNotices, categoryKey: 'all'),
                        const SizedBox(width: 8),
                        _buildFilterChip(
                            label: l10n.urgentFilter, categoryKey: 'urgent'),
                        const SizedBox(width: 8),
                        _buildFilterChip(
                            label: l10n.hrPolicy, categoryKey: 'hrPolicy'),
                        const SizedBox(width: 8),
                        _buildFilterChip(
                            label: l10n.holiday, categoryKey: 'holiday'),
                        const SizedBox(width: 8),
                        _buildFilterChip(
                            label: l10n.event, categoryKey: 'event'),
                        const SizedBox(width: 8),
                        _buildFilterChip(
                            label: l10n.general, categoryKey: 'general'),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // Notices List View
            Expanded(
              child: filtered.isEmpty
                  ? _buildEmptyState(l10n)
                  : ListView(
                      padding: const EdgeInsets.fromLTRB(16, 16, 16, 80),
                      children: [
                        // Pinned Section
                        if (pinnedList.isNotEmpty) ...[
                          Row(
                            children: [
                              const Icon(Icons.push_pin_rounded,
                                  size: 16, color: Color(0xFF2563EB)),
                              const SizedBox(width: 6),
                              Text(
                                l10n.pinnedNotice,
                                style: const TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF2563EB),
                                  letterSpacing: 0.3,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          ...pinnedList.map(
                              (item) => _buildNoticeCard(item, l10n, isKhmer, isPinnedCard: true)),
                          const SizedBox(height: 16),
                        ],

                        // Regular Notices Section
                        if (normalList.isNotEmpty) ...[
                          if (pinnedList.isNotEmpty)
                            Padding(
                              padding: const EdgeInsets.only(bottom: 8),
                              child: Text(
                                l10n.notices,
                                style: const TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF64748B),
                                ),
                              ),
                            ),
                          ...normalList.map(
                              (item) => _buildNoticeCard(item, l10n, isKhmer, isPinnedCard: false)),
                        ],
                      ],
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFilterChip(
      {required String label, required String categoryKey}) {
    final isSelected = _selectedCategory == categoryKey;
    return GestureDetector(
      onTap: () {
        setState(() => _selectedCategory = categoryKey);
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFF2563EB) : const Color(0xFFF1F5F9),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? const Color(0xFF2563EB) : const Color(0xFFE2E8F0),
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
            color: isSelected ? Colors.white : const Color(0xFF64748B),
          ),
        ),
      ),
    );
  }

  Widget _buildNoticeCard(NoticeItem item, AppLocalizations l10n, bool isKhmer,
      {required bool isPinnedCard}) {
    final categoryColor = _getCategoryColor(item.categoryKey);

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isPinnedCard
              ? const Color(0xFF93C5FD)
              : const Color(0xFFE2E8F0),
          width: isPinnedCard ? 1.5 : 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: () => _openNoticeDetail(item),
          child: IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Left Priority Color Accent Strip
                Container(
                  width: 5,
                  decoration: BoxDecoration(
                    color: item.priority == NoticePriority.urgent
                        ? const Color(0xFFEF4444)
                        : (item.priority == NoticePriority.important
                            ? const Color(0xFFF59E0B)
                            : const Color(0xFF2563EB)),
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(14),
                      bottomLeft: Radius.circular(14),
                    ),
                  ),
                ),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Category, Badges & Unread Status Row
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 8, vertical: 3),
                              decoration: BoxDecoration(
                                color: categoryColor.withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                _getCategoryLabel(item.categoryKey, l10n),
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                  color: categoryColor,
                                ),
                              ),
                            ),
                            if (item.priority == NoticePriority.urgent) ...[
                              const SizedBox(width: 6),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 6, vertical: 2),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFFEE2E2),
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                child: Text(
                                  l10n.urgentNoticeTag,
                                  style: const TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.bold,
                                    color: Color(0xFFDC2626),
                                  ),
                                ),
                              ),
                            ],
                            const Spacer(),
                            if (!item.isRead) ...[
                              Container(
                                width: 8,
                                height: 8,
                                decoration: const BoxDecoration(
                                  color: Color(0xFF2563EB),
                                  shape: BoxShape.circle,
                                ),
                              ),
                              const SizedBox(width: 6),
                            ],
                            Text(
                              _formatRelativeTime(item.publishedAt, isKhmer),
                              style: const TextStyle(
                                fontSize: 11,
                                color: Color(0xFF94A3B8),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),

                        // Title
                        Text(
                          item.getTitle(isKhmer),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 14.5,
                            fontWeight: item.isRead
                                ? FontWeight.w600
                                : FontWeight.bold,
                            color: const Color(0xFF0F172A),
                            height: 1.3,
                          ),
                        ),
                        const SizedBox(height: 6),

                        // Content Snippet
                        Text(
                          item.getContent(isKhmer).replaceAll('\n', ' '),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 12.5,
                            color: Color(0xFF64748B),
                            height: 1.4,
                          ),
                        ),
                        const SizedBox(height: 10),

                        // Bottom Footer: Author & Attachment/Acknowledgment indicators
                        Row(
                          children: [
                            const Icon(Icons.corporate_fare_rounded,
                                size: 14, color: Color(0xFF94A3B8)),
                            const SizedBox(width: 4),
                            Text(
                              item.publishedBy,
                              style: const TextStyle(
                                fontSize: 11,
                                color: Color(0xFF64748B),
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            const Spacer(),
                            if (item.attachments.isNotEmpty) ...[
                              const Icon(Icons.attach_file_rounded,
                                  size: 14, color: Color(0xFF64748B)),
                              const SizedBox(width: 2),
                              Text(
                                '${item.attachments.length}',
                                style: const TextStyle(
                                  fontSize: 11,
                                  color: Color(0xFF64748B),
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(width: 10),
                            ],
                            if (item.requiresAcknowledgment)
                              Icon(
                                item.isAcknowledged
                                    ? Icons.check_circle_rounded
                                    : Icons.assignment_late_outlined,
                                size: 15,
                                color: item.isAcknowledged
                                    ? const Color(0xFF10B981)
                                    : const Color(0xFFF59E0B),
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState(AppLocalizations l10n) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: const BoxDecoration(
              color: Color(0xFFF1F5F9),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.notifications_off_outlined,
              size: 48,
              color: Color(0xFF94A3B8),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            l10n.noNoticesFound,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Color(0xFF475569),
            ),
          ),
        ],
      ),
    );
  }
}

