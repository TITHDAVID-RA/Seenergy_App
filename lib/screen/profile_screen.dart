import 'package:flutter/material.dart';

// ======================= MODEL =======================

class EmployeeProfile {
  final String employeeId;
  final String fullName;
  final String nameKhmer;
  final String gender;
  final String phone;
  final DateTime birthday;
  final String email;
  final String address;
  final DateTime joinedDate;
  final String branch;
  final String position;
  final String lineManager;

  const EmployeeProfile({
    required this.employeeId,
    required this.fullName,
    required this.nameKhmer,
    required this.gender,
    required this.phone,
    required this.birthday,
    required this.email,
    required this.address,
    required this.joinedDate,
    required this.branch,
    required this.position,
    required this.lineManager,
  });

  /// Sample data. Replace with the profile loaded from your backend.
  factory EmployeeProfile.sample() => EmployeeProfile(
        employeeId: 'EMP-0001',
        fullName: 'Sok Dara',
        nameKhmer: 'សុខ ដារ៉ា',
        gender: 'Male',
        phone: '+855 12 345 678',
        birthday: DateTime(1995, 5, 20),
        email: 'dara.sok@seenergy.com',
        address: 'Sangkat Boeng Keng Kang, Khan Chamkar Mon, Phnom Penh',
        joinedDate: DateTime(2023, 3, 1),
        branch: 'Head Office - Phnom Penh',
        position: 'Software Developer',
        lineManager: 'Sok Dara (Manager)',
      );
}

// ======================= HELPERS =======================

const _months = [
  'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
  'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
];

String _fmtDate(DateTime d) => '${d.day} ${_months[d.month - 1]} ${d.year}';

/// e.g. "2 years 3 months 5 days" (from joined date until today)
String workingPeriod(DateTime joined, [DateTime? today]) {
  final now = today ?? DateTime.now();
  if (joined.isAfter(now)) return 'Not started yet';

  int years = now.year - joined.year;
  int months = now.month - joined.month;
  int days = now.day - joined.day;

  if (days < 0) {
    months -= 1;
    days += DateTime(now.year, now.month, 0).day; // days in previous month
  }
  if (months < 0) {
    years -= 1;
    months += 12;
  }

  final parts = <String>[
    if (years > 0) '$years ${years == 1 ? 'year' : 'years'}',
    if (months > 0) '$months ${months == 1 ? 'month' : 'months'}',
    if (days > 0) '$days ${days == 1 ? 'day' : 'days'}',
  ];
  return parts.isEmpty ? 'Joined today' : parts.join(' ');
}

String _initials(String name) {
  final parts = name.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
  if (parts.isEmpty) return '?';
  if (parts.length == 1) return parts.first.substring(0, 1).toUpperCase();
  return (parts.first.substring(0, 1) + parts.last.substring(0, 1)).toUpperCase();
}

// ======================= COLORS =======================

const _blue = Color(0xFF2563EB);
const _textDark = Color(0xFF0F172A);
const _textGrey = Color(0xFF64748B);
const _border = Color(0xFFE2E8F0);

// ======================= SCREEN =======================

class ProfileScreen extends StatelessWidget {
  final EmployeeProfile profile;

  ProfileScreen({super.key, EmployeeProfile? profile})
      : profile = profile ?? EmployeeProfile.sample();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0.5,
        iconTheme: const IconThemeData(color: _textDark),
        title: const Text(
          'Profile',
          style: TextStyle(
            color: _textDark,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildHeader(),
            const SizedBox(height: 20),

            _sectionTitle('Personal Information'),
            const SizedBox(height: 10),
            _buildCard([
              _InfoRow(Icons.badge_outlined, 'Employee ID', profile.employeeId),
              _InfoRow(Icons.person_outline_rounded, 'Full Name', profile.fullName),
              _InfoRow(Icons.translate_rounded, 'Name in Khmer', profile.nameKhmer),
              _InfoRow(Icons.wc_rounded, 'Gender', profile.gender),
              _InfoRow(Icons.phone_outlined, 'Phone Number', profile.phone),
              _InfoRow(Icons.cake_outlined, 'Birthday', _fmtDate(profile.birthday)),
              _InfoRow(Icons.email_outlined, 'Email', profile.email),
              _InfoRow(Icons.location_on_outlined, 'Address', profile.address),
            ]),
            const SizedBox(height: 20),

            _sectionTitle('Employment'),
            const SizedBox(height: 10),
            _buildCard([
              _InfoRow(Icons.apartment_rounded, 'Branch', profile.branch),
              _InfoRow(Icons.work_outline_rounded, 'Position', profile.position),
              _InfoRow(Icons.supervisor_account_outlined, 'Line Manager',
                  profile.lineManager),
              _InfoRow(Icons.event_available_outlined, 'Joined Date',
                  _fmtDate(profile.joinedDate)),
              _InfoRow(Icons.hourglass_bottom_rounded, 'Working Period',
                  workingPeriod(profile.joinedDate)),
            ]),
          ],
        ),
      ),
    );
  }

  Widget _sectionTitle(String text) => Text(
        text,
        style: const TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.bold,
          color: _textDark,
        ),
      );

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 22, horizontal: 18),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF1E3A8A), Color(0xFF2563EB)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: _blue.withValues(alpha: 0.25),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          CircleAvatar(
            radius: 38,
            backgroundColor: Colors.white.withValues(alpha: 0.2),
            child: Text(
              _initials(profile.fullName),
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 26,
              ),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            profile.fullName,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 19,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            profile.nameKhmer,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.85),
              fontSize: 14,
            ),
          ),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.18),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              profile.employeeId,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCard(List<_InfoRow> rows) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: _border),
      ),
      child: Column(
        children: [
          for (int i = 0; i < rows.length; i++) ...[
            rows[i],
            if (i != rows.length - 1)
              const Divider(height: 1, indent: 56, color: Color(0xFFF1F5F9)),
          ],
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _InfoRow(this.icon, this.label, this.value);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: _blue.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, size: 18, color: _blue),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(fontSize: 11, color: _textGrey),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: _textDark,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}