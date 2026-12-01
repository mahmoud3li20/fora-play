import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text.dart';
import '../../core/widgets/avatar.dart';
import '../../core/widgets/buttons.dart';
import '../../core/widgets/form_widgets.dart';
import '../../core/widgets/layout.dart';
import '../../data/sample_data.dart';

enum GuestPosition {
  defender('Defender', LucideIcons.shield),
  midfield('Midfield', LucideIcons.repeat),
  forward('Forward', LucideIcons.target);

  const GuestPosition(this.label, this.icon);
  final String label;
  final IconData icon;
}

/// Redesign of "Add guest": either a new guest (name + position, used to
/// balance teams) or a group member who isn't signed up yet.
class AddGuestScreen extends StatefulWidget {
  const AddGuestScreen({super.key, this.joined = 9, this.capacity = 15});
  final int joined;
  final int capacity;

  @override
  State<AddGuestScreen> createState() => _AddGuestScreenState();
}

class _AddGuestScreenState extends State<AddGuestScreen> {
  final _name = TextEditingController();
  GuestPosition? _position;
  Person? _member;
  String _query = '';

  static const _members = [
    People.seif, People.nour, People.mk, People.oe, People.hm, People.mostafa, People.omarF,
  ];

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  bool get _newGuestReady => _name.text.trim().length >= 2 && _position != null;
  bool get _ready => _member != null || _newGuestReady;

  void _add() {
    final who = _member?.name ?? '${_name.text.trim()} (${_position!.label})';
    Navigator.pop(context);
    showDemoSnack(context, '$who added · ${widget.joined + 1}/${widget.capacity} (demo)');
  }

  @override
  Widget build(BuildContext context) {
    final members =
        _members.where((p) => p.name.toLowerCase().contains(_query.toLowerCase())).toList();
    final spotsLeft = widget.capacity - widget.joined;
    return Scaffold(
      appBar: const TopBar(title: 'Add guest'),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
        children: [
          // Capacity
          Row(children: [
            Expanded(child: Text('$spotsLeft spots left', style: AppText.bodyMStrong)),
            Text('${widget.joined}/${widget.capacity} joined', style: AppText.caption.c(AppColors.brand)),
          ]),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(3),
            child: LinearProgressIndicator(
              value: widget.joined / widget.capacity,
              minHeight: 6,
              backgroundColor: AppColors.overlay,
              color: AppColors.brand,
            ),
          ),
          const SizedBox(height: 20),

          // New guest
          SurfaceCard(
            borderColor: _member == null && (_name.text.isNotEmpty || _position != null)
                ? AppColors.brand
                : AppColors.borderSubtle,
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('NEW GUEST', style: AppText.displayS),
              const SizedBox(height: 4),
              Text('Someone who isn’t on Fora yet.', style: AppText.caption.secondary),
              const SizedBox(height: 14),
              AppFormField(
                label: 'Guest name',
                hint: 'e.g. Tarek Fouad',
                icon: LucideIcons.user,
                controller: _name,
                onChanged: (_) => setState(() => _member = null),
              ),
              const SizedBox(height: 16),
              Text('Plays as', style: AppText.labelS),
              const SizedBox(height: 4),
              Text('Used to keep teams balanced.', style: AppText.caption.tertiary),
              const SizedBox(height: 10),
              Row(children: [
                for (final (i, pos) in GuestPosition.values.indexed) ...[
                  if (i > 0) const SizedBox(width: 8),
                  Expanded(
                    child: _PositionTile(
                      position: pos,
                      selected: _position == pos,
                      onTap: () => setState(() {
                        _position = pos;
                        _member = null;
                      }),
                    ),
                  ),
                ],
              ]),
            ]),
          ),
          const SizedBox(height: 20),

          // OR divider
          Row(children: [
            Expanded(child: Divider(color: AppColors.borderSubtle)),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Text('OR', style: AppText.overline.tertiary),
            ),
            Expanded(child: Divider(color: AppColors.borderSubtle)),
          ]),
          const SizedBox(height: 16),

          // Group member
          Text('GROUP MEMBER', style: AppText.displayS),
          const SizedBox(height: 4),
          Text('Members of D5 Pickup & Play who haven’t joined this game.', style: AppText.caption.secondary),
          const SizedBox(height: 12),
          AppFormField(
            label: 'Search',
            hint: 'Search players',
            icon: LucideIcons.search,
            onChanged: (v) => setState(() => _query = v),
          ),
          const SizedBox(height: 12),
          SurfaceCard(
            padding: const EdgeInsets.all(4),
            child: members.isEmpty
                ? Padding(
                    padding: const EdgeInsets.all(16),
                    child: Text('No members match “$_query”.', style: AppText.bodyM.secondary),
                  )
                : Column(children: [
                    for (final p in members)
                      _MemberRow(
                        person: p,
                        selected: _member == p,
                        onTap: () => setState(() {
                          _member = _member == p ? null : p;
                          if (_member != null) {
                            _name.clear();
                            _position = null;
                            FocusScope.of(context).unfocus();
                          }
                        }),
                      ),
                  ]),
          ),
        ],
      ),
      bottomNavigationBar: StickyActionBar(
        child: AppButton(
          _member != null ? 'Add ${_member!.name.split(' ').first}' : 'Add guest',
          expand: true,
          icon: LucideIcons.userPlus,
          onPressed: _ready ? _add : null,
        ),
      ),
    );
  }
}

class _PositionTile extends StatelessWidget {
  const _PositionTile({required this.position, required this.selected, required this.onTap});
  final GuestPosition position;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
        selected: selected,
        button: true,
        child: Material(
          color: selected ? AppColors.brandSoft : AppColors.raised,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
            side: BorderSide(color: selected ? AppColors.brand : Colors.transparent, width: 1.5),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: SizedBox(
              height: 76,
              child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                Icon(position.icon, size: 22, color: selected ? AppColors.brand : AppColors.textSecondary),
                const SizedBox(height: 6),
                Text(position.label,
                    style: AppText.labelS.c(selected ? AppColors.brand : AppColors.textPrimary)),
              ]),
            ),
          ),
        ),
      );
}

class _MemberRow extends StatelessWidget {
  const _MemberRow({required this.person, required this.selected, required this.onTap});
  final Person person;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
        selected: selected,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            child: Row(children: [
              Avatar(person),
              const SizedBox(width: 12),
              Expanded(child: Text(person.name, style: AppText.bodyL)),
              AnimatedContainer(
                duration: const Duration(milliseconds: 150),
                width: 24,
                height: 24,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: selected ? AppColors.brand : Colors.transparent,
                  border: Border.all(color: selected ? AppColors.brand : AppColors.borderStrong, width: 2),
                ),
                child: selected ? Icon(LucideIcons.check, size: 14, color: AppColors.onBrand) : null,
              ),
            ]),
          ),
        ),
      );
}
