import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

// ======================= MODELS =======================

enum LeaveType { annual, unpaid }

enum LeaveDuration { fullDay, morning, afternoon, time }

enum LeaveStatus { pending, approved, rejected }

class LeaveRequest {
  final LeaveType type;
  final LeaveDuration duration;
  final DateTime startDate;
  final DateTime endDate;
  final TimeOfDay? fromTime; // only for LeaveDuration.time
  final TimeOfDay? toTime; // only for LeaveDuration.time
  final String approver;
  final String reason;
  final String? imagePath;
  final DateTime appliedAt;
  final LeaveStatus status;

  const LeaveRequest({
    required this.type,
    required this.duration,
    required this.startDate,
    required this.endDate,
    this.fromTime,
    this.toTime,
    required this.approver,
    required this.reason,
    this.imagePath,
    required this.appliedAt,
    required this.status,
  });

  /// Leave days used. Half day = 0.5, time leave = hours / 8 (8h work day).
  double get days => calcLeaveDays(
        duration: duration,
        start: startDate,
        end: endDate,
        fromTime: fromTime,
        toTime: toTime,
      );
}

double calcLeaveDays({
  required LeaveDuration duration,
  required DateTime start,
  required DateTime end,
  TimeOfDay? fromTime,
  TimeOfDay? toTime,
}) {
  final dayCount = end.difference(start).inDays + 1;
  switch (duration) {
    case LeaveDuration.fullDay:
      return dayCount.toDouble();
    case LeaveDuration.morning:
    case LeaveDuration.afternoon:
      return dayCount * 0.5;
    case LeaveDuration.time:
      if (fromTime == null || toTime == null) return 0;
      final minutes = (toTime.hour * 60 + toTime.minute) -
          (fromTime.hour * 60 + fromTime.minute);
      return minutes <= 0 ? 0 : minutes / 60 / 8;
  }
}

// ======================= FORMAT HELPERS =======================

const _months = [
  'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
  'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
];

String _fmtDate(DateTime d) => '${d.day} ${_months[d.month - 1]} ${d.year}';

String _fmtClock(int hour, int minute) {
  final h12 = hour % 12 == 0 ? 12 : hour % 12;
  final m = minute.toString().padLeft(2, '0');
  final ap = hour < 12 ? 'AM' : 'PM';
  return '${h12.toString().padLeft(2, '0')}:$m $ap';
}

String _fmtDateTime(DateTime d) => _fmtClock(d.hour, d.minute);

String _fmtTimeOfDay(TimeOfDay t) => _fmtClock(t.hour, t.minute);

String _fmtDays(double d) {
  final s = d == d.roundToDouble() ? d.toInt().toString() : d.toStringAsFixed(2);
  return s.replaceFirst(RegExp(r'0+$'), '').replaceFirst(RegExp(r'\.$'), '');
}

String _durationLabel(LeaveDuration d) {
  switch (d) {
    case LeaveDuration.fullDay:
      return 'Full Day';
    case LeaveDuration.morning:
      return 'Morning';
    case LeaveDuration.afternoon:
      return 'Afternoon';
    case LeaveDuration.time:
      return 'Time';
  }
}

// ======================= COLORS =======================

const _blue = Color(0xFF2563EB);
const _textDark = Color(0xFF0F172A);
const _textGrey = Color(0xFF64748B);
const _border = Color(0xFFE2E8F0);

// ======================= LEAVE SCREEN =======================

/// Leave screen: balances, tabbed request list, and an Apply Leave button.
class LeaveScreen extends StatefulWidget {
  const LeaveScreen({super.key});

  @override
  State<LeaveScreen> createState() => _LeaveScreenState();
}

class _LeaveScreenState extends State<LeaveScreen> {
  // Yearly entitlement (change to match your policy / API data)
  static const double _annualTotal = 18;
  static const double _unpaidTotal = 10;

  // The approver is fixed per employee (the person they report to).
  // Replace with the value from your backend after login.
  static const String _approverName = 'Sok Dara (Manager)';

  // Sample data. Replace with data from your backend.
  final List<LeaveRequest> _requests = [
    LeaveRequest(
      type: LeaveType.annual,
      duration: LeaveDuration.fullDay,
      startDate: DateTime(2026, 12, 24),
      endDate: DateTime(2026, 12, 26),
      approver: _approverName,
      reason: 'Family trip to Siem Reap',
      appliedAt: DateTime(2026, 12, 10, 9, 15),
      status: LeaveStatus.pending,
    ),
    LeaveRequest(
      type: LeaveType.annual,
      duration: LeaveDuration.morning,
      startDate: DateTime(2026, 11, 3),
      endDate: DateTime(2026, 11, 3),
      approver: _approverName,
      reason: 'Personal matter',
      appliedAt: DateTime(2026, 10, 30, 14, 40),
      status: LeaveStatus.approved,
    ),
    LeaveRequest(
      type: LeaveType.unpaid,
      duration: LeaveDuration.time,
      startDate: DateTime(2026, 9, 12),
      endDate: DateTime(2026, 9, 12),
      fromTime: const TimeOfDay(hour: 14, minute: 0),
      toTime: const TimeOfDay(hour: 16, minute: 0),
      approver: _approverName,
      reason: 'Doctor appointment',
      appliedAt: DateTime(2026, 9, 11, 8, 5),
      status: LeaveStatus.approved,
    ),
  ];

  double _usedDays(LeaveType type) => _requests
      .where((r) => r.type == type && r.status == LeaveStatus.approved)
      .fold(0.0, (sum, r) => sum + r.days);

  double _pendingDays(LeaveType type) => _requests
      .where((r) => r.type == type && r.status == LeaveStatus.pending)
      .fold(0.0, (sum, r) => sum + r.days);

  double _remaining(LeaveType type) =>
      (type == LeaveType.annual ? _annualTotal : _unpaidTotal) - _usedDays(type);

  @override
  Widget build(BuildContext context) {
    final sorted = [..._requests]..sort((a, b) => b.appliedAt.compareTo(a.appliedAt));
    final pending = sorted.where((r) => r.status == LeaveStatus.pending).toList();
    final history = sorted.where((r) => r.status != LeaveStatus.pending).toList();

    return DefaultTabController(
      length: 3,
      child: Scaffold(
        backgroundColor: const Color(0xFFF8FAFC),
        appBar: AppBar(
          backgroundColor: Colors.white,
          elevation: 0.5,
          iconTheme: const IconThemeData(color: _textDark),
          title: const Text(
            'Leave',
            style: TextStyle(
              color: _textDark,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        body: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
              child: Row(
                children: [
                  Expanded(
                    child: _buildBalanceCard(
                      title: 'Annual Leave',
                      type: LeaveType.annual,
                      total: _annualTotal,
                      color: const Color(0xFF059669),
                      icon: Icons.beach_access_outlined,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildBalanceCard(
                      title: 'Unpaid Leave',
                      type: LeaveType.unpaid,
                      total: _unpaidTotal,
                      color: const Color(0xFFD97706),
                      icon: Icons.money_off_csred_outlined,
                    ),
                  ),
                ],
              ),
            ),
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
              decoration: BoxDecoration(
                color: const Color(0xFFF1F5F9),
                borderRadius: BorderRadius.circular(12),
              ),
              child: TabBar(
                dividerColor: Colors.transparent,
                indicatorSize: TabBarIndicatorSize.tab,
                indicator: BoxDecoration(
                  color: _blue,
                  borderRadius: BorderRadius.circular(12),
                ),
                labelColor: Colors.white,
                unselectedLabelColor: _textGrey,
                labelStyle: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
                tabs: [
                  Tab(text: 'All (${sorted.length})'),
                  Tab(text: 'Pending (${pending.length})'),
                  Tab(text: 'History (${history.length})'),
                ],
              ),
            ),
            Expanded(
              child: TabBarView(
                children: [
                  _buildList(sorted),
                  _buildList(pending),
                  _buildList(history),
                ],
              ),
            ),
          ],
        ),
        bottomNavigationBar: SafeArea(
          child: Container(
            padding: const EdgeInsets.fromLTRB(20, 10, 20, 12),
            decoration: const BoxDecoration(
              color: Colors.white,
              border: Border(top: BorderSide(color: _border)),
            ),
            child: SizedBox(
              height: 50,
              child: ElevatedButton.icon(
                onPressed: _openApplySheet,
                icon: const Icon(Icons.add_rounded),
                label: const Text(
                  'Apply Leave',
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: _blue,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBalanceCard({
    required String title,
    required LeaveType type,
    required double total,
    required Color color,
    required IconData icon,
  }) {
    final remaining = _remaining(type);
    final used = _usedDays(type);
    final pendingDays = _pendingDays(type);

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: _border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: color, size: 16),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: _textGrey,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                _fmtDays(remaining),
                style: TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                  color: color,
                  height: 1,
                ),
              ),
              const SizedBox(width: 4),
              Text(
                '/ ${_fmtDays(total)} days left',
                style: const TextStyle(fontSize: 11, color: _textGrey),
              ),
            ],
          ),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: total == 0 ? 0 : (used / total).clamp(0.0, 1.0),
              minHeight: 6,
              backgroundColor: color.withValues(alpha: 0.12),
              valueColor: AlwaysStoppedAnimation(color),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Used ${_fmtDays(used)}'
            '${pendingDays > 0 ? ' • Pending ${_fmtDays(pendingDays)}' : ''}',
            style: const TextStyle(fontSize: 11, color: _textGrey),
          ),
        ],
      ),
    );
  }

  Widget _buildList(List<LeaveRequest> items) {
    if (items.isEmpty) {
      return const Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.event_busy_outlined, size: 48, color: Color(0xFFCBD5E1)),
            SizedBox(height: 8),
            Text('No leave requests', style: TextStyle(color: _textGrey)),
          ],
        ),
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
      itemCount: items.length,
      separatorBuilder: (_, __) => const SizedBox(height: 10),
      itemBuilder: (context, i) => _buildLeaveCard(items[i]),
    );
  }

  String _rangeText(LeaveRequest r) {
    if (r.endDate.difference(r.startDate).inDays == 0) {
      return _fmtDate(r.startDate);
    }
    return '${_fmtDate(r.startDate)} - ${_fmtDate(r.endDate)}';
  }

  String _durationText(LeaveRequest r) {
    if (r.duration == LeaveDuration.time &&
        r.fromTime != null &&
        r.toTime != null) {
      return '${_fmtTimeOfDay(r.fromTime!)} - ${_fmtTimeOfDay(r.toTime!)}';
    }
    return _durationLabel(r.duration);
  }

  Widget _infoRow(IconData icon, String text, {bool bold = false}) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 14, color: _textGrey),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            text,
            style: TextStyle(
              fontSize: 13,
              fontWeight: bold ? FontWeight.w500 : FontWeight.normal,
              color: bold ? const Color(0xFF1E293B) : _textGrey,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildLeaveCard(LeaveRequest r) {
    final typeLabel = r.type == LeaveType.annual ? 'Annual Leave' : 'Unpaid Leave';
    final typeColor =
        r.type == LeaveType.annual ? const Color(0xFF059669) : const Color(0xFFD97706);

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: _border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(color: typeColor, shape: BoxShape.circle),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  typeLabel,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: _textDark,
                  ),
                ),
              ),
              _buildStatusChip(r.status),
            ],
          ),
          const SizedBox(height: 10),
          _infoRow(
            Icons.calendar_today_outlined,
            '${_rangeText(r)}  (${_fmtDays(r.days)} ${r.days == 1 ? 'day' : 'days'})',
            bold: true,
          ),
          const SizedBox(height: 6),
          _infoRow(Icons.schedule_rounded, _durationText(r)),
          const SizedBox(height: 6),
          _infoRow(Icons.person_outline_rounded, 'Approval by: ${r.approver}'),
          const SizedBox(height: 6),
          _infoRow(Icons.notes_rounded, r.reason),
          if (r.imagePath != null) ...[
            const SizedBox(height: 10),
            GestureDetector(
              onTap: () => _showImage(r.imagePath!),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Image.file(
                  File(r.imagePath!),
                  width: 64,
                  height: 64,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => Container(
                    width: 64,
                    height: 64,
                    color: const Color(0xFFF1F5F9),
                    child: const Icon(Icons.broken_image_outlined, color: _textGrey),
                  ),
                ),
              ),
            ),
          ],
          const SizedBox(height: 10),
          const Divider(height: 1, color: Color(0xFFF1F5F9)),
          const SizedBox(height: 8),
          Row(
            children: [
              const Icon(Icons.access_time_rounded, size: 13, color: Color(0xFF94A3B8)),
              const SizedBox(width: 6),
              Text(
                'Applied ${_fmtDate(r.appliedAt)}, ${_fmtDateTime(r.appliedAt)}',
                style: const TextStyle(fontSize: 11, color: Color(0xFF94A3B8)),
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _showImage(String path) {
    showDialog(
      context: context,
      builder: (ctx) => Dialog(
        backgroundColor: Colors.black,
        insetPadding: const EdgeInsets.all(16),
        child: Stack(
          children: [
            InteractiveViewer(child: Image.file(File(path), fit: BoxFit.contain)),
            Positioned(
              top: 4,
              right: 4,
              child: IconButton(
                icon: const Icon(Icons.close_rounded, color: Colors.white),
                onPressed: () => Navigator.pop(ctx),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusChip(LeaveStatus status) {
    late final String label;
    late final Color color;
    switch (status) {
      case LeaveStatus.pending:
        label = 'Pending';
        color = const Color(0xFFF59E0B);
        break;
      case LeaveStatus.approved:
        label = 'Approved';
        color = const Color(0xFF10B981);
        break;
      case LeaveStatus.rejected:
        label = 'Rejected';
        color = const Color(0xFFEF4444);
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: color),
      ),
    );
  }

  Future<void> _openApplySheet() async {
    final result = await showModalBottomSheet<LeaveRequest>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => ApplyLeaveSheet(
        approverName: _approverName,
        annualRemaining: _remaining(LeaveType.annual),
        unpaidRemaining: _remaining(LeaveType.unpaid),
      ),
    );

    if (result == null || !mounted) return;

    setState(() => _requests.add(result));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Leave request submitted'),
        backgroundColor: Color(0xFF10B981),
      ),
    );
  }
}

// ======================= APPLY LEAVE FORM =======================

class ApplyLeaveSheet extends StatefulWidget {
  final String approverName;
  final double annualRemaining;
  final double unpaidRemaining;

  const ApplyLeaveSheet({
    super.key,
    required this.approverName,
    required this.annualRemaining,
    required this.unpaidRemaining,
  });

  @override
  State<ApplyLeaveSheet> createState() => _ApplyLeaveSheetState();
}

class _ApplyLeaveSheetState extends State<ApplyLeaveSheet> {
  LeaveType _type = LeaveType.annual;
  LeaveDuration _duration = LeaveDuration.fullDay;
  DateTime? _fromDate;
  DateTime? _toDate;
  TimeOfDay? _fromTime;
  TimeOfDay? _toTime;
  String? _imagePath;
  String? _error;

  final _reasonController = TextEditingController();
  final _picker = ImagePicker();

  bool get _isTime => _duration == LeaveDuration.time;

  @override
  void dispose() {
    _reasonController.dispose();
    super.dispose();
  }

  DateTime get _today {
    final n = DateTime.now();
    return DateTime(n.year, n.month, n.day);
  }

  Future<void> _pickDate({required bool isFrom}) async {
    final initial = (isFrom ? _fromDate : _toDate) ?? _fromDate ?? _today;
    final picked = await showDatePicker(
      context: context,
      initialDate: initial.isBefore(_today) ? _today : initial,
      firstDate: _today,
      lastDate: DateTime(_today.year + 1, 12, 31),
    );
    if (picked == null) return;

    setState(() {
      if (isFrom) {
        _fromDate = picked;
        // keep "to date" valid
        if (_toDate == null || _toDate!.isBefore(picked)) _toDate = picked;
      } else {
        _toDate = picked;
      }
      _error = null;
    });
  }

  Future<void> _pickTime({required bool isFrom}) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: (isFrom ? _fromTime : _toTime) ??
          (isFrom ? const TimeOfDay(hour: 9, minute: 0) : const TimeOfDay(hour: 10, minute: 0)),
    );
    if (picked == null) return;
    setState(() {
      if (isFrom) {
        _fromTime = picked;
      } else {
        _toTime = picked;
      }
      _error = null;
    });
  }

  Future<void> _pickImage() async {
    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.photo_camera_outlined),
              title: const Text('Take a photo'),
              onTap: () => Navigator.pop(ctx, ImageSource.camera),
            ),
            ListTile(
              leading: const Icon(Icons.photo_library_outlined),
              title: const Text('Choose from gallery'),
              onTap: () => Navigator.pop(ctx, ImageSource.gallery),
            ),
          ],
        ),
      ),
    );
    if (source == null) return;

    try {
      final file = await _picker.pickImage(source: source, imageQuality: 80);
      if (file != null) setState(() => _imagePath = file.path);
    } catch (_) {
      setState(() => _error = 'Could not open the image. Check app permissions.');
    }
  }

  double? get _previewDays {
    if (_fromDate == null) return null;
    final end = _isTime ? _fromDate! : (_toDate ?? _fromDate!);
    if (_isTime && (_fromTime == null || _toTime == null)) return null;
    return calcLeaveDays(
      duration: _duration,
      start: _fromDate!,
      end: end,
      fromTime: _fromTime,
      toTime: _toTime,
    );
  }

  void _submit() {
    final reason = _reasonController.text.trim();

    String? error;
    if (_fromDate == null) {
      error = _isTime ? 'Please select a date' : 'Please select from date';
    } else if (!_isTime && _toDate == null) {
      error = 'Please select to date';
    } else if (_isTime && (_fromTime == null || _toTime == null)) {
      error = 'Please select from time and to time';
    } else if (_isTime &&
        (_toTime!.hour * 60 + _toTime!.minute) <=
            (_fromTime!.hour * 60 + _fromTime!.minute)) {
      error = 'To time must be after from time';
    } else if (reason.isEmpty) {
      error = 'Please enter a reason';
    } else {
      final days = _previewDays ?? 0;
      final remaining =
          _type == LeaveType.annual ? widget.annualRemaining : widget.unpaidRemaining;
      if (days > remaining) error = 'Not enough leave balance';
    }

    if (error != null) {
      setState(() => _error = error);
      return;
    }

    Navigator.pop(
      context,
      LeaveRequest(
        type: _type,
        duration: _duration,
        startDate: _fromDate!,
        endDate: _isTime ? _fromDate! : _toDate!,
        fromTime: _isTime ? _fromTime : null,
        toTime: _isTime ? _toTime : null,
        approver: widget.approverName,
        reason: reason,
        imagePath: _imagePath,
        appliedAt: DateTime.now(),
        status: LeaveStatus.pending,
      ),
    );
  }

  // ---------- small UI helpers ----------
  Widget _label(String text) => Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Text(text, style: const TextStyle(fontSize: 12, color: _textGrey)),
      );

  Widget _pickerField({
    required String hint,
    required String? value,
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
        decoration: BoxDecoration(
          border: Border.all(color: _border),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          children: [
            Icon(icon, size: 18, color: _textGrey),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                value ?? hint,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 13,
                  color: value == null ? const Color(0xFF94A3B8) : _textDark,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final preview = _previewDays;

    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                const Expanded(
                  child: Text(
                    'Apply Leave',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: _textDark,
                    ),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.close_rounded, color: _textGrey),
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),
            const SizedBox(height: 8),

            // Leave type
            _label('Leave type'),
            DropdownButtonFormField<LeaveType>(
              initialValue: _type,
              isExpanded: true,
              items: [
                DropdownMenuItem(
                  value: LeaveType.annual,
                  child: Text('Annual Leave (${_fmtDays(widget.annualRemaining)} days left)'),
                ),
                DropdownMenuItem(
                  value: LeaveType.unpaid,
                  child: Text('Unpaid Leave (${_fmtDays(widget.unpaidRemaining)} days left)'),
                ),
              ],
              onChanged: (v) {
                if (v != null) {
                  setState(() {
                    _type = v;
                    _error = null;
                  });
                }
              },
              decoration: InputDecoration(
                prefixIcon: const Icon(Icons.category_outlined, size: 18),
                contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: const BorderSide(color: _border),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: const BorderSide(color: _border),
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Duration
            _label('Duration'),
            Wrap(
              spacing: 8,
              runSpacing: 4,
              children: LeaveDuration.values.map((d) {
                return ChoiceChip(
                  label: Text(_durationLabel(d)),
                  selected: _duration == d,
                  onSelected: (_) => setState(() {
                    _duration = d;
                    _error = null;
                    // time leave is a single date
                    if (d == LeaveDuration.time) _toDate = _fromDate;
                  }),
                );
              }).toList(),
            ),
            const SizedBox(height: 16),

            // Dates / times depending on duration
            if (!_isTime) ...[
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _label('From date'),
                        _pickerField(
                          hint: 'Select',
                          value: _fromDate == null ? null : _fmtDate(_fromDate!),
                          icon: Icons.calendar_today_outlined,
                          onTap: () => _pickDate(isFrom: true),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _label('To date'),
                        _pickerField(
                          hint: 'Select',
                          value: _toDate == null ? null : _fmtDate(_toDate!),
                          icon: Icons.event_outlined,
                          onTap: () => _pickDate(isFrom: false),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ] else ...[
              _label('Date'),
              _pickerField(
                hint: 'Select date',
                value: _fromDate == null ? null : _fmtDate(_fromDate!),
                icon: Icons.calendar_today_outlined,
                onTap: () => _pickDate(isFrom: true),
              ),
              const SizedBox(height: 12),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _label('From time'),
                        _pickerField(
                          hint: 'Select',
                          value: _fromTime == null ? null : _fmtTimeOfDay(_fromTime!),
                          icon: Icons.access_time_rounded,
                          onTap: () => _pickTime(isFrom: true),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _label('To time'),
                        _pickerField(
                          hint: 'Select',
                          value: _toTime == null ? null : _fmtTimeOfDay(_toTime!),
                          icon: Icons.access_time_filled_rounded,
                          onTap: () => _pickTime(isFrom: false),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],

            if (preview != null && preview > 0) ...[
              const SizedBox(height: 8),
              Text(
                'Total: ${_fmtDays(preview)} ${preview == 1 ? 'day' : 'days'}',
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: _blue,
                ),
              ),
            ],
            const SizedBox(height: 16),

            // Approval by (fixed, comes from backend)
            _label('Approval by'),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
              decoration: BoxDecoration(
                color: const Color(0xFFF1F5F9),
                border: Border.all(color: _border),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                children: [
                  const Icon(Icons.person_outline_rounded, size: 18, color: _textGrey),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      widget.approverName,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: _textDark,
                      ),
                    ),
                  ),
                  const Icon(Icons.lock_outline_rounded, size: 14, color: Color(0xFF94A3B8)),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Reason
            _label('Reason'),
            TextField(
              controller: _reasonController,
              maxLines: 3,
              onChanged: (_) {
                if (_error != null) setState(() => _error = null);
              },
              decoration: InputDecoration(
                hintText: 'Enter reason',
                hintStyle: const TextStyle(fontSize: 13, color: Color(0xFF94A3B8)),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: const BorderSide(color: _border),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: const BorderSide(color: _border),
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Attach image
            _label('Attach image (optional)'),
            if (_imagePath == null)
              InkWell(
                onTap: _pickImage,
                borderRadius: BorderRadius.circular(10),
                child: Container(
                  height: 80,
                  decoration: BoxDecoration(
                    color: const Color(0xFFF8FAFC),
                    border: Border.all(color: _border),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.add_photo_alternate_outlined, color: _textGrey),
                      SizedBox(width: 8),
                      Text('Attach image', style: TextStyle(color: _textGrey)),
                    ],
                  ),
                ),
              )
            else
              Align(
                alignment: Alignment.centerLeft,
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: Image.file(
                        File(_imagePath!),
                        width: 96,
                        height: 96,
                        fit: BoxFit.cover,
                      ),
                    ),
                    Positioned(
                      top: -8,
                      right: -8,
                      child: GestureDetector(
                        onTap: () => setState(() => _imagePath = null),
                        child: Container(
                          padding: const EdgeInsets.all(4),
                          decoration: const BoxDecoration(
                            color: Color(0xFFEF4444),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(Icons.close_rounded,
                              size: 14, color: Colors.white),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

            if (_error != null) ...[
              const SizedBox(height: 14),
              Row(
                children: [
                  const Icon(Icons.error_outline_rounded,
                      size: 16, color: Color(0xFFEF4444)),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      _error!,
                      style: const TextStyle(fontSize: 12, color: Color(0xFFEF4444)),
                    ),
                  ),
                ],
              ),
            ],
            const SizedBox(height: 20),

            SizedBox(
              height: 48,
              child: ElevatedButton(
                onPressed: _submit,
                style: ElevatedButton.styleFrom(
                  backgroundColor: _blue,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text(
                  'Submit',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}