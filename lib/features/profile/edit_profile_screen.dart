import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/avatar.dart';
import '../../core/widgets/buttons.dart';
import '../../core/widgets/form_widgets.dart';
import '../../core/widgets/layout.dart';
import '../../data/sample_data.dart';

/// Edit profile (redesign). Sample values only. Save is enabled once
/// something changes; delete asks for confirmation.
class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _name = TextEditingController(text: 'Omar Khaled');
  final _nick = TextEditingController(text: 'OK');
  final _email = TextEditingController(text: 'omar.khaled@example.com');
  final _phone = TextEditingController(text: '10 1234 5678');
  DateTime _dob = DateTime(1996, 3, 14);
  late final _dobText = TextEditingController(text: _fmt(_dob));

  static String _fmt(DateTime d) =>
      '${d.day} ${const ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'][d.month - 1]} ${d.year}';
  var _code = ('🇪🇬', '+20');
  bool _dirty = false;

  @override
  void dispose() {
    for (final c in [_name, _nick, _email, _phone, _dobText]) {
      c.dispose();
    }
    super.dispose();
  }

  void _changed([Object? _]) => setState(() => _dirty = true);

  Future<void> _pickDob() async {
    final d = await showDatePicker(
      context: context,
      initialDate: _dob,
      firstDate: DateTime(1940),
      lastDate: DateTime(2014),
    );
    if (d == null) return;
    setState(() {
      _dob = d;
      _dobText.text = _fmt(d);
      _dirty = true;
    });
  }

  void _pickCode() => showModalBottomSheet<void>(
        context: context,
        builder: (c) => SafeArea(
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            for (final (flag, code, name) in const [
              ('🇪🇬', '+20', 'Egypt'),
              ('🇸🇦', '+966', 'Saudi Arabia'),
              ('🇦🇪', '+971', 'United Arab Emirates'),
              ('🇬🇧', '+44', 'United Kingdom'),
            ])
              ListTile(
                leading: Text(flag, style: const TextStyle(fontSize: 22)),
                title: Text(name, style: AppText.bodyL),
                trailing: Text(code, style: AppText.bodyMStrong.secondary),
                onTap: () {
                  Navigator.pop(c);
                  setState(() {
                    _code = (flag, code);
                    _dirty = true;
                  });
                },
              ),
          ]),
        ),
      );

  void _delete() => showModalBottomSheet<void>(
        context: context,
        builder: (c) => Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
            IconTile(const Icon(LucideIcons.trash2), size: 48, radius: 24, bg: AppColors.dangerSoft, fg: AppColors.danger, iconSize: 22),
            const SizedBox(height: 16),
            Text('DELETE YOUR ACCOUNT?', style: AppText.displayM),
            const SizedBox(height: 8),
            Text('Your profile, stats and group memberships will be removed. Payments you’ve already made stay with the organiser. This can’t be undone.',
                style: AppText.bodyM.secondary),
            const SizedBox(height: 20),
            AppButton('Delete account', type: ButtonType.destructive, expand: true, onPressed: () {
              Navigator.pop(c);
              showDemoSnack(context, 'Account deletion (demo)');
            }),
            const SizedBox(height: 8),
            AppButton('Keep my account', type: ButtonType.secondary, expand: true, onPressed: () => Navigator.pop(c)),
          ]),
        ),
      );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const TopBar(title: 'Edit profile'),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          Center(
            child: Stack(clipBehavior: Clip.none, children: [
              const Avatar(People.me, size: AvatarSize.xl),
              PositionedDirectional(
                end: -4,
                bottom: -4,
                child: Material(
                  color: AppColors.brand,
                  shape: CircleBorder(side: BorderSide(color: AppColors.base, width: 3)),
                  child: InkWell(
                    customBorder: const CircleBorder(),
                    onTap: () => showDemoSnack(context, 'Change photo (demo)'),
                    child: SizedBox(
                      width: 44,
                      height: 44,
                      child: Icon(LucideIcons.camera, size: 20, color: AppColors.onBrand),
                    ),
                  ),
                ),
              ),
            ]),
          ),
          const SizedBox(height: 8),
          Center(child: Text('Tap the camera to change your photo', style: AppText.caption.tertiary)),
          const SizedBox(height: 24),
          const FieldGroupTitle('About you'),
          const SizedBox(height: 12),
          AppFormField(label: 'Full name', controller: _name, icon: LucideIcons.user, onChanged: _changed),
          const SizedBox(height: 16),
          AppFormField(label: 'Nickname', controller: _nick, icon: LucideIcons.atSign, onChanged: _changed,
              helper: 'Shown on team sheets and the leaderboard'),
          const SizedBox(height: 16),
          AppFormField(label: 'Date of birth', controller: _dobText, icon: LucideIcons.cake,
              readOnly: true, onTap: _pickDob),
          const SizedBox(height: 24),
          const FieldGroupTitle('Contact'),
          const SizedBox(height: 12),
          AppFormField(label: 'Email', controller: _email, icon: LucideIcons.mail,
              keyboardType: TextInputType.emailAddress, onChanged: _changed),
          const SizedBox(height: 16),
          Text('Phone number', style: AppText.headingS),
          const SizedBox(height: 8),
          Row(children: [
            Material(
              color: AppColors.raised,
              borderRadius: BorderRadius.circular(Radii.md),
              child: InkWell(
                borderRadius: BorderRadius.circular(Radii.md),
                onTap: _pickCode,
                child: SizedBox(
                  height: 52,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: Row(children: [
                      Text(_code.$1, style: const TextStyle(fontSize: 20)),
                      const SizedBox(width: 6),
                      Text(_code.$2, style: AppText.bodyL),
                      const SizedBox(width: 2),
                      Icon(LucideIcons.chevronDown, size: 16, color: AppColors.textSecondary),
                    ]),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Container(
                height: 52,
                padding: const EdgeInsets.symmetric(horizontal: 14),
                decoration: BoxDecoration(color: AppColors.raised, borderRadius: BorderRadius.circular(Radii.md)),
                alignment: Alignment.centerLeft,
                child: TextField(
                  controller: _phone,
                  keyboardType: TextInputType.phone,
                  onChanged: _changed,
                  style: AppText.bodyL,
                  decoration: const InputDecoration(isCollapsed: true, border: InputBorder.none),
                ),
              ),
            ),
          ]),
          const SizedBox(height: 6),
          Text('Used by organisers to reach you on game day', style: AppText.caption.tertiary),
          const SizedBox(height: 32),
          const FieldGroupTitle('Danger zone'),
          const SizedBox(height: 12),
          SettingsGroup([
            SettingsRow(icon: LucideIcons.trash2, title: 'Delete account', danger: true, onTap: _delete),
          ]),
        ],
      ),
      bottomNavigationBar: StickyActionBar(
        child: AppButton('Save changes', expand: true, onPressed: _dirty
            ? () {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Profile saved (demo)')));
              }
            : null,
            type: _dirty ? ButtonType.primary : ButtonType.secondary),
      ),
    );
  }
}
