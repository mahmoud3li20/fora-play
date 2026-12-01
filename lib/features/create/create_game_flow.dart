import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/buttons.dart';
import '../../core/widgets/form_widgets.dart';
import '../../core/widgets/game_widgets.dart';
import '../../core/widgets/layout.dart';
import '../../core/widgets/status_badge.dart';
import '../game_day/game_day_screen.dart';

/// Everything the organiser fills in. Kept in memory only — nothing is sent.
class GameDraft {
  String? sport;
  final name = TextEditingController();
  int day = 1; // index into [days]
  final location = TextEditingController();
  final description = TextEditingController();
  final kickoff = TextEditingController(text: '9:00 PM');
  int joinMode = 0;
  int players = 10;
  int teams = 2;
  bool guests = true;
  int guestsPerPlayer = 1;
  final price = TextEditingController(text: '95');
  final payTo = TextEditingController(text: 'InstaPay · d5pickup@instapay');
  int signups = 0; // Now / Window before / Exact time
  int guestTiming = 1;
  int guestHours = 24;

  static const days = [('MON', '30'), ('TUE', '1'), ('WED', '2'), ('THU', '3'), ('FRI', '4'), ('SAT', '5')];
  static const dayLong = ['Mon, Nov 30', 'Tue, Dec 1', 'Wed, Dec 2', 'Thu, Dec 3', 'Fri, Dec 4', 'Sat, Dec 5'];

  bool get dirty => sport != null || name.text.isNotEmpty || location.text.isNotEmpty || description.text.isNotEmpty;
  bool get evenTeams => teams > 0 && players % teams == 0;
  String get title => name.text.trim().isEmpty ? (sport ?? 'Game').toUpperCase() : name.text.trim();
  String get priceLabel => price.text.trim().isEmpty ? 'Free' : '${price.text.trim()} EGP';

  void dispose() {
    for (final c in [name, location, description, kickoff, price, payTo]) {
      c.dispose();
    }
  }
}

/// Figma 04 · Screens → "Create · 1–5", "Error — missing info", "Discard sheet".
class CreateGameFlow extends StatefulWidget {
  const CreateGameFlow({super.key});

  @override
  State<CreateGameFlow> createState() => _CreateGameFlowState();
}

class _CreateGameFlowState extends State<CreateGameFlow> {
  GameDraft _d = GameDraft();
  int _step = 1; // 1..4, 5 = live
  bool _showErrors = false;

  static const _titles = ['Sport & time', 'Players & teams', 'Payment & sign-ups', 'Review'];

  @override
  void dispose() {
    _d.dispose();
    super.dispose();
  }

  List<String> get _step1Missing => [
        if (_d.sport == null) 'sport',
        if (_d.location.text.trim().isEmpty) 'location',
      ];

  void _next() {
    if (_step == 1 && _step1Missing.isNotEmpty) {
      setState(() => _showErrors = true);
      return;
    }
    setState(() {
      _showErrors = false;
      _step++;
    });
  }

  void _back() => setState(() => _step--);

  Future<void> _close() async {
    if (_step == 5 || !_d.dirty) {
      Navigator.of(context).pop();
      return;
    }
    final discard = await showModalBottomSheet<bool>(
      context: context,
      builder: (c) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 28),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Text('Discard this game?', style: AppText.headingM.copyWith(fontSize: 20)),
          const SizedBox(height: 8),
          Text('You’ll lose what you’ve filled in so far. Nothing has been sent to players.',
              textAlign: TextAlign.center, style: AppText.bodyM.secondary),
          const SizedBox(height: 20),
          AppButton('Keep editing', expand: true, onPressed: () => Navigator.pop(c, false)),
          const SizedBox(height: 10),
          AppButton('Discard', expand: true, type: ButtonType.destructive, onPressed: () => Navigator.pop(c, true)),
        ]),
      ),
    );
    if (discard == true && mounted) Navigator.of(context).pop();
  }

  void _restart() => setState(() {
        _d.dispose();
        _d = GameDraft();
        _step = 1;
        _showErrors = false;
      });

  @override
  Widget build(BuildContext context) {
    if (_step == 5) return _LiveScreen(draft: _d, onAnother: _restart);

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        _step > 1 ? _back() : _close();
      },
      child: Scaffold(
        appBar: TopBar(
          title: 'New game',
          leading: _step == 1 ? LucideIcons.x : null,
          onLeading: _step == 1 ? _close : _back,
        ),
        body: GestureDetector(
          onTap: () => FocusScope.of(context).unfocus(),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
            children: [
              WizardProgress(step: _step, title: _titles[_step - 1]),
              const SizedBox(height: 20),
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 220),
                transitionBuilder: (child, a) => FadeTransition(
                  opacity: a,
                  child: SlideTransition(
                    position: Tween(begin: const Offset(0.04, 0), end: Offset.zero).animate(a),
                    child: child,
                  ),
                ),
                child: KeyedSubtree(
                  key: ValueKey(_step),
                  child: switch (_step) {
                    1 => _Step1(d: _d, showErrors: _showErrors, missing: _step1Missing, onChanged: () => setState(() {})),
                    2 => _Step2(d: _d, onChanged: () => setState(() {})),
                    3 => _Step3(d: _d, onChanged: () => setState(() {})),
                    _ => _Step4(d: _d, onEdit: (s) => setState(() => _step = s)),
                  },
                ),
              ),
            ],
          ),
        ),
        bottomNavigationBar: StickyActionBar(
          child: Row(children: [
            if (_step > 1) ...[
              AppButton('Back', type: ButtonType.secondary, onPressed: _back),
              const SizedBox(width: 8),
            ],
            Expanded(
              child: AppButton(
                switch (_step) { 3 => 'Review game', 4 => 'Publish game', _ => 'Continue' },
                expand: true,
                onPressed: _next,
              ),
            ),
          ]),
        ),
      ),
    );
  }
}

// ── Step 1 · Sport & time ────────────────────────────────────────────────
class _Step1 extends StatelessWidget {
  const _Step1({required this.d, required this.showErrors, required this.missing, required this.onChanged});
  final GameDraft d;
  final bool showErrors;
  final List<String> missing;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) {
    final sportError = showErrors && d.sport == null;
    final locationError = showErrors && d.location.text.trim().isEmpty;
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      if (showErrors && missing.isNotEmpty) ...[
        InfoNote(
          '${missing.length == 1 ? '1 thing' : '${missing.length} things'} missing. '
          'They’re highlighted below — the rest is saved.',
          icon: LucideIcons.circleAlert,
          bg: AppColors.dangerSoft,
          fg: AppColors.danger,
        ),
        const SizedBox(height: 20),
      ],
      Text('WHAT ARE YOU PLAYING?', style: AppText.displayM),
      const SizedBox(height: 14),
      GridView.count(
        crossAxisCount: 3,
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        mainAxisSpacing: 10,
        crossAxisSpacing: 10,
        childAspectRatio: 1.1,
        children: [
          for (final s in SportIcon.sports)
            SportTile(sport: s, selected: d.sport == s, onTap: () {
              d.sport = s;
              onChanged();
            }),
        ],
      ),
      if (sportError) ...[const SizedBox(height: 10), const InlineError('Choose a sport to continue')],
      const SizedBox(height: 20),
      const ProposedTag('Proposed · new field, needs backend'),
      const SizedBox(height: 10),
      AppFormField(
        label: 'Game name',
        controller: d.name,
        hint: 'e.g. Tuesday 5-a-side',
        helper: 'Fixes cards that all say “FOOTBALL”',
        onChanged: (_) => onChanged(),
      ),
      const SizedBox(height: 20),
      const FieldGroupTitle('When'),
      DateChipRow(items: GameDraft.days, selected: d.day, onSelect: (i) {
        d.day = i;
        onChanged();
      }),
      const SizedBox(height: 16),
      AppFormField(
        label: 'Kick-off',
        controller: d.kickoff,
        icon: LucideIcons.clock,
        readOnly: true,
        helper: '${GameDraft.dayLong[d.day]} · players get a reminder 2 h before',
        onTap: () async {
          final t = await showTimePicker(context: context, initialTime: const TimeOfDay(hour: 21, minute: 0));
          if (t != null && context.mounted) {
            d.kickoff.text = t.format(context);
            onChanged();
          }
        },
      ),
      const SizedBox(height: 20),
      AppFormField(
        label: 'Location',
        controller: d.location,
        icon: LucideIcons.mapPin,
        hint: 'Search a pitch or venue',
        helper: 'Players get a Directions button',
        error: locationError ? 'Add a location so players know where to go' : null,
        onChanged: (_) => onChanged(),
      ),
      const SizedBox(height: 20),
      AppFormField(
        label: 'Description (optional)',
        controller: d.description,
        hint: 'Bring a dark and a light shirt…',
        maxLines: 3,
      ),
    ]);
  }
}

// ── Step 2 · Players & teams ─────────────────────────────────────────────
class _Step2 extends StatelessWidget {
  const _Step2({required this.d, required this.onChanged});
  final GameDraft d;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) {
    final even = d.evenTeams;
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text('WHO’S PLAYING?', style: AppText.displayM),
      const SizedBox(height: 16),
      const FieldGroupTitle('How players join'),
      OptionCard(
        title: 'Join game',
        body: 'Players sign up first. Teams are made after sign-ups close.',
        selected: d.joinMode == 0,
        onTap: () {
          d.joinMode = 0;
          onChanged();
        },
      ),
      const SizedBox(height: 10),
      const OptionCard(
        title: 'Other join mode',
        body: 'Placeholder — list the app’s other existing join options here',
        selected: false,
        disabled: true,
      ),
      const SizedBox(height: 20),
      const FieldGroupTitle('Players & teams'),
      StepperRow(label: 'Players', hint: 'Max players who can join', value: d.players, min: 2, max: 60, onChanged: (v) {
        d.players = v;
        onChanged();
      }),
      const SizedBox(height: 10),
      StepperRow(label: 'Teams', hint: 'Made after sign-ups close', value: d.teams, min: 2, max: 8, onChanged: (v) {
        d.teams = v;
        onChanged();
      }),
      const SizedBox(height: 10),
      InfoNote(
        even
            ? '${d.players} players → ${d.teams} teams of ${d.players ~/ d.teams}'
            : '${d.players} players don’t split evenly into ${d.teams} teams',
        icon: even ? LucideIcons.check : LucideIcons.triangleAlert,
        bg: even ? AppColors.successSoft : AppColors.warningSoft,
        fg: even ? AppColors.success : AppColors.warning,
      ),
      const SizedBox(height: 20),
      const FieldGroupTitle('Guests'),
      ToggleRow(
        title: 'Allow guests',
        description: 'Players can add friends who aren’t in the group',
        value: d.guests,
        onChanged: (v) {
          d.guests = v;
          onChanged();
        },
      ),
      if (d.guests) ...[
        const SizedBox(height: 10),
        StepperRow(
          label: 'Guests per player',
          hint: 'Each player can add up to this many',
          value: d.guestsPerPlayer,
          min: 1,
          max: 5,
          onChanged: (v) {
            d.guestsPerPlayer = v;
            onChanged();
          },
        ),
      ],
    ]);
  }
}

// ── Step 3 · Payment & sign-ups ──────────────────────────────────────────
class _Step3 extends StatelessWidget {
  const _Step3({required this.d, required this.onChanged});
  final GameDraft d;
  final VoidCallback onChanged;

  static const _timing = ['Now', 'Window before', 'Exact time'];

  @override
  Widget build(BuildContext context) {
    final signupNote = switch (d.signups) {
      0 => 'Sign-ups open as soon as you publish.',
      1 => 'Sign-ups open a set number of hours before kick-off.',
      _ => 'Sign-ups open at a date and time you pick.',
    };
    final guestFrom = d.guestHours == 24
        ? 'Guests can join from ${GameDraft.dayLong[(d.day - 1).clamp(0, 5)].split(',').first} 9:00 PM'
        : 'Guests can join ${d.guestHours} h before kick-off';
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text('PAYMENT & SIGN-UPS', style: AppText.displayM),
      const SizedBox(height: 16),
      AppFormField(
        label: 'Price per player',
        controller: d.price,
        icon: LucideIcons.wallet,
        keyboardType: TextInputType.number,
        hint: 'Free',
        helper: 'In EGP. Leave empty for a free game',
        onChanged: (_) => onChanged(),
      ),
      const SizedBox(height: 16),
      AppFormField(
        label: 'Where players pay',
        controller: d.payTo,
        icon: LucideIcons.wallet,
        helper: 'Shown at checkout (today’s “Enter address” field)',
      ),
      const SizedBox(height: 20),
      const FieldGroupTitle('When can players sign up?'),
      SegmentedTabs(labels: _timing, index: d.signups, onChanged: (i) {
        d.signups = i;
        onChanged();
      }),
      const SizedBox(height: 8),
      Row(children: [
        Icon(LucideIcons.info, size: 14, color: AppColors.textSecondary),
        const SizedBox(width: 6),
        Expanded(child: Text(signupNote, style: AppText.caption.secondary)),
      ]),
      const SizedBox(height: 20),
      const FieldGroupTitle('When can guests join?'),
      Text('Give group members first pick before guests can take spots.', style: AppText.caption.tertiary),
      const SizedBox(height: 10),
      SegmentedTabs(labels: _timing, index: d.guestTiming, onChanged: (i) {
        d.guestTiming = i;
        onChanged();
      }),
      if (d.guestTiming == 1) ...[
        const SizedBox(height: 10),
        StepperRow(label: 'Hours before kick-off', hint: guestFrom, value: d.guestHours, min: 1, max: 72, step: 1,
            onChanged: (v) {
          d.guestHours = v;
          onChanged();
        }),
      ],
    ]);
  }
}

// ── Step 4 · Review ──────────────────────────────────────────────────────
class _Step4 extends StatelessWidget {
  const _Step4({required this.d, required this.onEdit});
  final GameDraft d;
  final ValueChanged<int> onEdit;

  @override
  Widget build(BuildContext context) {
    final date = GameDraft.dayLong[d.day];
    final rows = [
      ('Sport & time', '${d.sport} · $date · ${d.kickoff.text}\n${d.location.text}', 1),
      (
        'Players & teams',
        '${d.players} players · ${d.teams} teams of ${d.players ~/ d.teams}\n'
            '${d.guests ? 'Guests allowed · ${d.guestsPerPlayer} per player' : 'No guests'}',
        2
      ),
      ('Payment', '${d.priceLabel} per player · ${d.payTo.text.split('·').first.trim()}', 3),
      (
        'Sign-ups',
        '${['Open now', 'Window before kick-off', 'Exact time'][d.signups]} · '
            '${d.guestTiming == 1 ? 'guests from ${d.guestHours} h before' : 'guests: ${['now', '', 'exact time'][d.guestTiming]}'}',
        3
      ),
    ];
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text('CHECK AND PUBLISH', style: AppText.displayM),
      const SizedBox(height: 16),
      Text('PLAYERS WILL SEE', style: AppText.overline.tertiary),
      const SizedBox(height: 8),
      GameCard(
        eyebrow: '${d.sport} · Group game',
        title: d.title,
        when: '$date · ${d.kickoff.text}',
        where: d.location.text,
        joined: 0,
        capacity: d.players,
        unitLabel: 'players · ${d.teams} teams of ${d.players ~/ d.teams}',
        price: d.priceLabel,
        badge: const StatusBadge(BadgeKind.open, 'Open'),
        ctaLabel: 'Join game',
        stack: const [],
        onCta: () {},
      ),
      const SizedBox(height: 16),
      SurfaceCard(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        child: Column(children: [
          for (final (i, r) in rows.indexed) ...[
            if (i > 0) Divider(height: 1, color: AppColors.borderSubtle),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Row(children: [
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(r.$1.toUpperCase(), style: AppText.overline.tertiary),
                    const SizedBox(height: 4),
                    Text(r.$2, style: AppText.bodyM),
                  ]),
                ),
                TextButton(
                  onPressed: () => onEdit(r.$3),
                  child: Text('Edit', style: AppText.labelS.brand),
                ),
              ]),
            ),
          ],
        ]),
      ),
      const SizedBox(height: 12),
      Row(children: [
        Icon(LucideIcons.info, size: 14, color: AppColors.textSecondary),
        const SizedBox(width: 6),
        Expanded(child: Text('Group members get a notification when you publish.', style: AppText.caption.secondary)),
      ]),
    ]);
  }
}

// ── Step 5 · Game is live ────────────────────────────────────────────────
class _LiveScreen extends StatelessWidget {
  const _LiveScreen({required this.draft, required this.onAnother});
  final GameDraft draft;
  final VoidCallback onAnother;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(children: [
            const Spacer(),
            TweenAnimationBuilder<double>(
              tween: Tween(begin: 0.6, end: 1),
              duration: const Duration(milliseconds: 500),
              curve: Curves.elasticOut,
              builder: (_, s, child) => Transform.scale(scale: s, child: child),
              child: Container(
                width: 96,
                height: 96,
                decoration: BoxDecoration(color: AppColors.brandSoft, shape: BoxShape.circle),
                child: Icon(LucideIcons.partyPopper, size: 40, color: AppColors.brand),
              ),
            ),
            const SizedBox(height: Space.s24),
            Text('GAME IS LIVE!', style: AppText.displayL),
            const SizedBox(height: 12),
            Text(
              '${draft.title} · ${GameDraft.dayLong[draft.day]} · ${draft.kickoff.text}\n'
              'Share it so the ${draft.players} spots fill up.',
              textAlign: TextAlign.center,
              style: AppText.bodyL.secondary,
            ),
            const SizedBox(height: 32),
            AppButton('Share invite link', icon: LucideIcons.share, expand: true,
                onPressed: () => showDemoSnack(context, 'Invite link copied (demo)')),
            const SizedBox(height: 12),
            AppButton('View game', type: ButtonType.secondary, expand: true,
                onPressed: () => Navigator.of(context).pushReplacement(
                      MaterialPageRoute(builder: (_) => const GameDayScreen()),
                    )),
            const SizedBox(height: 8),
            AppButton('Create another game', type: ButtonType.tertiary, size: ButtonSize.s, onPressed: onAnother),
            const Spacer(flex: 2),
          ]),
        ),
      ),
    );
  }
}
