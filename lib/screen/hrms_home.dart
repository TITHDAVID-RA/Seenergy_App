import 'package:flutter/material.dart';
import '../localization/app_localizations.dart';
import '../localization/language_controller.dart';
import 'leave_screen.dart';
import 'login.dart';
<<<<<<< HEAD
import 'notices_screen.dart';
=======
import 'profile_screen.dart';
>>>>>>> origin/master

/// HRMS home screen: slide to check in/out + quick apply buttons.
class HrmsHomeScreen extends StatefulWidget {
  final String userEmail;

  const HrmsHomeScreen({
    super.key,
    required this.userEmail,
  });

  @override
  State<HrmsHomeScreen> createState() => _HrmsHomeScreenState();
}

class _HrmsHomeScreenState extends State<HrmsHomeScreen> {
  bool _isClockedIn = false;
  String _clockTime = '';

  void _onSlideCompleted() {
    setState(() {
      _isClockedIn = !_isClockedIn;
      if (_isClockedIn) {
        _clockTime = TimeOfDay.fromDateTime(DateTime.now()).format(context);
      }
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          _isClockedIn
              ? 'Checked in at $_clockTime'
              : 'Checked out successfully',
        ),
        duration: const Duration(seconds: 2),
        backgroundColor:
            _isClockedIn ? const Color(0xFF10B981) : const Color(0xFF64748B),
      ),
    );
  }

  void _showLogoutDialog(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(
          l10n.logout,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
        ),
        content: Text(l10n.logoutConfirm),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(
              l10n.cancel,
              style: const TextStyle(color: Color(0xFF64748B)),
            ),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(ctx);
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (_) => const MobileLoginScreen()),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFEF4444),
              foregroundColor: Colors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ),
            child: Text(l10n.logout),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0.5,
        titleSpacing: 16,
        title: Row(
          children: [
            Image.asset(
              'assets/seenergy_logo.png',
              height: 26,
              fit: BoxFit.contain,
            ),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: const Color(0xFF2563EB).withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(4),
              ),
              child: const Text(
                'SEENERGY CAPITAL',
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF2563EB),
                ),
              ),
            ),
          ],
        ),
        actions: [
          _buildCompactLanguageSwitcher(),
          const SizedBox(width: 8),
          IconButton(
            icon: const Icon(Icons.logout_rounded, color: Color(0xFF64748B), size: 22),
            tooltip: l10n.logout,
            onPressed: () => _showLogoutDialog(context),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // --- PROFILE + SLIDE TO CHECK IN ---
            _buildProfileBanner(l10n),
            const SizedBox(height: 24),

            // --- APPLY BUTTONS ---
            _buildApplyGrid(l10n),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  /// Compact language switcher in app bar
  Widget _buildCompactLanguageSwitcher() {
    final controller = LanguageController.instance;
    final isKhmer = controller.isKhmer;

    return Container(
      padding: const EdgeInsets.all(2),
      decoration: BoxDecoration(
        color: const Color(0xFFF1F5F9),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          GestureDetector(
            onTap: () => controller.changeLanguage('en'),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: !isKhmer ? const Color(0xFF2563EB) : Colors.transparent,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                'EN',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  color: !isKhmer ? Colors.white : const Color(0xFF64748B),
                ),
              ),
            ),
          ),
          GestureDetector(
            onTap: () => controller.changeLanguage('km'),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: isKhmer ? const Color(0xFF2563EB) : Colors.transparent,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                'ខ្មែរ',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  color: isKhmer ? Colors.white : const Color(0xFF64748B),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Profile header with slide-to-check-in control
  Widget _buildProfileBanner(AppLocalizations l10n) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF1E3A8A), Color(0xFF2563EB)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF2563EB).withValues(alpha: 0.25),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          InkWell(
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => ProfileScreen()),
            ),
            borderRadius: BorderRadius.circular(12),
            child: Row(
            children: [
              CircleAvatar(
                radius: 26,
                backgroundColor: Colors.white.withValues(alpha: 0.2),
                child: const Text(
                  'AD',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.greetingAdmin,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      widget.userEmail,
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.8),
                        fontSize: 12,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      l10n.roleTitle,
                      style: const TextStyle(
                        color: Color(0xFF93C5FD),
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right_rounded, color: Colors.white70),
            ],
          ),
          ),
          const SizedBox(height: 16),
          const Divider(color: Colors.white24, height: 1),
          const SizedBox(height: 14),

          // Status text
          Row(
            children: [
              Icon(
                _isClockedIn ? Icons.check_circle_rounded : Icons.access_time_rounded,
                color: _isClockedIn ? const Color(0xFF34D399) : Colors.white70,
                size: 18,
              ),
              const SizedBox(width: 6),
              Text(
                _isClockedIn ? 'Checked in ($_clockTime)' : 'Not checked in',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Slide to check in / out. Key resets the thumb when state flips.
          SlideToAction(
            key: ValueKey(_isClockedIn),
            label: _isClockedIn ? 'Slide to Check Out' : 'Slide to Check In',
            thumbColor: _isClockedIn ? const Color(0xFFEF4444) : const Color(0xFF2563EB),
            onCompleted: _onSlideCompleted,
          ),
        ],
      ),
    );
  }

  /// Apply buttons: Attendance, Leave, Overtime, My Calendar, Notice
  Widget _buildApplyGrid(AppLocalizations l10n) {
    final items = <_ApplyItem>[
      _ApplyItem(l10n.moduleAttendance, Icons.fingerprint_rounded, const Color(0xFF059669)),
      _ApplyItem(
        l10n.moduleLeaves,
        Icons.beach_access_outlined,
        const Color(0xFFD97706),
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const LeaveScreen()),
        ),
      ),
      _ApplyItem('Overtime', Icons.more_time_rounded, const Color(0xFF7C3AED)),
      _ApplyItem('My Calendar', Icons.calendar_month_outlined, const Color(0xFF2563EB)),
      _ApplyItem(l10n.moduleAnnouncements, Icons.campaign_outlined, const Color(0xFF0284C7)),
    ];

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: items.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio: 1.05,
      ),
      itemBuilder: (context, index) {
        final item = items[index];

        return InkWell(
<<<<<<< HEAD
          onTap: () {
            if (index == 5) {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const NoticesScreen()),
              );
              return;
            }
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('${item['title']} module opened'),
                duration: const Duration(seconds: 1),
              ),
            );
          },
=======
          onTap: item.onTap ??
              () {
                // TODO: navigate to the matching screen
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('${item.title} opened'),
                    duration: const Duration(seconds: 1),
                  ),
                );
              },
>>>>>>> origin/master
          borderRadius: BorderRadius.circular(12),
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0xFFE2E8F0)),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: item.color.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(item.icon, color: item.color, size: 22),
                ),
                const SizedBox(height: 8),
                Text(
                  item.title,
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF1E293B),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _ApplyItem {
  final String title;
  final IconData icon;
  final Color color;
  final VoidCallback? onTap;
  const _ApplyItem(this.title, this.icon, this.color, {this.onTap});
}

/// Slide-to-confirm control. Drag the thumb to the end to trigger [onCompleted].
class SlideToAction extends StatefulWidget {
  final String label;
  final Color thumbColor;
  final VoidCallback onCompleted;

  const SlideToAction({
    super.key,
    required this.label,
    required this.thumbColor,
    required this.onCompleted,
  });

  @override
  State<SlideToAction> createState() => _SlideToActionState();
}

class _SlideToActionState extends State<SlideToAction> {
  static const double _height = 56;
  static const double _thumbSize = 48;
  static const double _padding = 4;

  double _drag = 0;
  bool _dragging = false;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final maxDrag = constraints.maxWidth - _thumbSize - _padding * 2;
        final progress = maxDrag <= 0 ? 0.0 : (_drag / maxDrag).clamp(0.0, 1.0);

        return Container(
          height: _height,
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.2),
            borderRadius: BorderRadius.circular(_height / 2),
            border: Border.all(color: Colors.white24),
          ),
          child: Stack(
            alignment: Alignment.centerLeft,
            children: [
              // Fill that follows the thumb
              AnimatedContainer(
                duration: _dragging ? Duration.zero : const Duration(milliseconds: 200),
                width: _padding + _thumbSize + _drag,
                height: _height,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(_height / 2),
                ),
              ),
              // Label fades out as you slide
              Center(
                child: Opacity(
                  opacity: 1 - progress,
                  child: Padding(
                    padding: const EdgeInsets.only(left: _thumbSize),
                    child: Text(
                      widget.label,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ),
              // Thumb
              AnimatedPositioned(
                duration: _dragging ? Duration.zero : const Duration(milliseconds: 200),
                curve: Curves.easeOut,
                left: _padding + _drag,
                child: GestureDetector(
                  onHorizontalDragStart: (_) => setState(() => _dragging = true),
                  onHorizontalDragUpdate: (details) {
                    setState(() {
                      _drag = (_drag + details.delta.dx).clamp(0.0, maxDrag);
                    });
                  },
                  onHorizontalDragEnd: (_) {
                    final completed = _drag >= maxDrag * 0.85;
                    setState(() {
                      _dragging = false;
                      _drag = completed ? maxDrag : 0;
                    });
                    if (completed) widget.onCompleted();
                  },
                  child: Container(
                    width: _thumbSize,
                    height: _thumbSize,
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.chevron_right_rounded,
                      color: widget.thumbColor,
                      size: 30,
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}