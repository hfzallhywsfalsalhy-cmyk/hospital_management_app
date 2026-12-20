import 'package:flutter/material.dart';

import '../../app/app_theme.dart';
import '../../models/user_profile.dart';
import '../../services/account_service.dart';
import '../../services/auth_service.dart';
import '../../widgets/app_card.dart';
import '../../widgets/loading_view.dart';

/// شاشة إدارة طلبات التسجيل الخاصة بمالك النظام.
///
/// تعرض هذه الشاشة الحسابات التي ما زالت بحالة انتظار، وتنفذ الموافقة أو
/// الرفض عبر AccountService دون ربط الواجهة مباشرة بقاعدة Firestore.
class AdminApprovalsScreen extends StatelessWidget {
  const AdminApprovalsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final accountService = AccountService();

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: StreamBuilder<List<UserProfile>>(
          stream: accountService.watchPendingProfiles(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const LoadingView();
            }
            if (snapshot.hasError) {
              return _MessageState(
                icon: Icons.error_outline_rounded,
                title: 'تعذر تحميل الطلبات',
                message: 'تحقق من اتصال Firebase وصلاحيات Firestore.',
              );
            }

            final profiles = snapshot.data ?? const <UserProfile>[];
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _buildHeader(profiles.length),
                const SizedBox(height: 20),
                Expanded(
                  child: profiles.isEmpty
                      ? const _MessageState(
                          icon: Icons.mark_email_read_outlined,
                          title: 'لا توجد طلبات معلقة',
                          message:
                              'ستظهر هنا طلبات الأطباء والمرضى الجديدة بعد التسجيل.',
                        )
                      : LayoutBuilder(
                          builder: (context, constraints) {
                            final columns = constraints.maxWidth >= 1100
                                ? 3
                                : constraints.maxWidth >= 700
                                    ? 2
                                    : 1;
                            return GridView.builder(
                              gridDelegate:
                                  SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: columns,
                                crossAxisSpacing: 16,
                                mainAxisSpacing: 16,
                                childAspectRatio: columns == 1 ? 1.35 : 1.05,
                              ),
                              itemCount: profiles.length,
                              itemBuilder: (context, index) =>
                                  _ApprovalCard(profile: profiles[index]),
                            );
                          },
                        ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildHeader(int pendingCount) {
    return Row(
      children: [
        Container(
          width: 56,
          height: 56,
          decoration: BoxDecoration(
            gradient: AppTheme.primaryGradient,
            borderRadius: BorderRadius.circular(18),
          ),
          child: const Icon(Icons.verified_user_outlined,
              color: Colors.white, size: 28),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('طلبات التسجيل',
                  style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800)),
              Text(
                '$pendingCount طلب بانتظار مراجعتك',
                style: const TextStyle(color: AppTheme.textMutedColor),
              ),
            ],
          ),
        ),
        Chip(
          avatar: const Icon(Icons.pending_actions_rounded, size: 18),
          label: Text('$pendingCount'),
          backgroundColor: AppTheme.warmYellowColor.withValues(alpha: 0.22),
        ),
      ],
    );
  }
}

/// بطاقة طلب تسجيل قابلة للاستخدام على الهاتف وسطح المكتب.
class _ApprovalCard extends StatefulWidget {
  const _ApprovalCard({required this.profile});

  final UserProfile profile;

  @override
  State<_ApprovalCard> createState() => _ApprovalCardState();
}

class _ApprovalCardState extends State<_ApprovalCard> {
  final _service = AccountService();
  bool _isLoading = false;

  Future<void> _approve() async {
    await _runAction(() async {
      final ownerUid = AuthService().currentUser?.uid;
      if (ownerUid == null) throw StateError('لا يوجد مالك مسجل للدخول.');
      await _service.approveProfile(uid: widget.profile.uid, ownerUid: ownerUid);
      _showMessage('تم اعتماد الحساب بنجاح', success: true);
    });
  }

  Future<void> _reject() async {
    final reason = await showDialog<String>(
      context: context,
      builder: (context) => const _RejectReasonDialog(),
    );
    if (reason == null || reason.trim().isEmpty) return;

    await _runAction(() async {
      final ownerUid = AuthService().currentUser?.uid;
      if (ownerUid == null) throw StateError('لا يوجد مالك مسجل للدخول.');
      await _service.rejectProfile(
        uid: widget.profile.uid,
        ownerUid: ownerUid,
        reason: reason,
      );
      _showMessage('تم رفض الطلب', success: true);
    });
  }

  Future<void> _runAction(Future<void> Function() action) async {
    setState(() => _isLoading = true);
    try {
      await action();
    } catch (_) {
      if (mounted) _showMessage('تعذر تنفيذ العملية، تحقق من الصلاحيات.');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _showMessage(String message, {bool success = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor:
            success ? AppTheme.successColor : AppTheme.errorColor,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDoctor = widget.profile.role == UserRole.doctor;
    return AppCard(
      padding: const EdgeInsets.all(18),
      margin: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 25,
                backgroundColor: isDoctor
                    ? AppTheme.medicalBlueColor.withValues(alpha: 0.12)
                    : AppTheme.turquoiseColor.withValues(alpha: 0.14),
                child: Icon(
                  isDoctor
                      ? Icons.medical_services_outlined
                      : Icons.person_outline_rounded,
                  color: isDoctor
                      ? AppTheme.medicalBlueColor
                      : AppTheme.turquoiseColor,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(widget.profile.fullName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                            fontWeight: FontWeight.w800, fontSize: 16)),
                    Text(isDoctor ? 'طبيب' : 'مريض',
                        style: const TextStyle(
                            color: AppTheme.medicalBlueColor)),
                  ],
                ),
              ),
              const Icon(Icons.more_horiz_rounded,
                  color: AppTheme.textMutedColor),
            ],
          ),
          const SizedBox(height: 16),
          _infoRow(Icons.email_outlined, widget.profile.email),
          if (widget.profile.phone.isNotEmpty)
            _infoRow(Icons.phone_outlined, widget.profile.phone),
          if (isDoctor && widget.profile.specialty.isNotEmpty)
            _infoRow(Icons.local_hospital_outlined, widget.profile.specialty),
          const Spacer(),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _isLoading ? null : _reject,
                  icon: const Icon(Icons.close_rounded),
                  label: const Text('رفض'),
                  style: OutlinedButton.styleFrom(
                      foregroundColor: AppTheme.errorColor),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: FilledButton.icon(
                  onPressed: _isLoading ? null : _approve,
                  icon: _isLoading
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.check_rounded),
                  label: const Text('قبول'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _infoRow(IconData icon, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Icon(icon, size: 17, color: AppTheme.textMutedColor),
          const SizedBox(width: 8),
          Expanded(
            child: Text(value,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(color: AppTheme.textMutedColor)),
          ),
        ],
      ),
    );
  }
}

/// نافذة صغيرة لكتابة سبب رفض طلب التسجيل.
class _RejectReasonDialog extends StatefulWidget {
  const _RejectReasonDialog();

  @override
  State<_RejectReasonDialog> createState() => _RejectReasonDialogState();
}

class _RejectReasonDialogState extends State<_RejectReasonDialog> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('سبب رفض الطلب'),
      content: TextField(
        controller: _controller,
        autofocus: true,
        maxLines: 3,
        decoration: const InputDecoration(
          hintText: 'اكتب سببًا مختصرًا يظهر للمستخدم',
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('إلغاء'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(context, _controller.text),
          child: const Text('تأكيد الرفض'),
        ),
      ],
    );
  }
}

/// حالة موحدة عند عدم وجود الطلبات أو تعذر تحميلها.
class _MessageState extends StatelessWidget {
  const _MessageState({
    required this.icon,
    required this.title,
    required this.message,
  });

  final IconData icon;
  final String title;
  final String message;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 64, color: AppTheme.medicalBlueColor),
          const SizedBox(height: 16),
          Text(title,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
          const SizedBox(height: 8),
          Text(message,
              textAlign: TextAlign.center,
              style: const TextStyle(color: AppTheme.textMutedColor)),
        ],
      ),
    );
  }
}
