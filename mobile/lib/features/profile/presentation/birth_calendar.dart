import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soz_pratik/core/l10n/l10n.dart';
import 'package:soz_pratik/core/theme/soz_theme.dart';

/// A month of days, then a year grid in the same popup. No typed month or year.
Future<DateTime?> showBirthCalendar(
  BuildContext context, {
  required DateTime initial,
  required DateTime first,
  required DateTime last,
}) {
  return showDialog<DateTime>(
    context: context,
    builder: (context) =>
        _BirthCalendar(initial: initial, first: first, last: last),
  );
}

class _BirthCalendar extends StatefulWidget {
  const _BirthCalendar({
    required this.initial,
    required this.first,
    required this.last,
  });

  final DateTime initial;
  final DateTime first;
  final DateTime last;

  @override
  State<_BirthCalendar> createState() => _BirthCalendarState();
}

class _BirthCalendarState extends State<_BirthCalendar> {
  late DateTime _visible = DateTime(widget.initial.year, widget.initial.month);
  var _pickingYear = false;

  void _shiftMonth(int delta) {
    final next = DateTime(_visible.year, _visible.month + delta);
    if (next.isBefore(DateTime(widget.first.year, widget.first.month))) return;
    if (next.isAfter(DateTime(widget.last.year, widget.last.month))) return;
    setState(() => _visible = next);
  }

  bool _canShift(int delta) {
    final next = DateTime(_visible.year, _visible.month + delta);
    if (delta < 0) {
      return !next.isBefore(DateTime(widget.first.year, widget.first.month));
    }
    return !next.isAfter(DateTime(widget.last.year, widget.last.month));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final tokens = context.tokens;
    final locale = Localizations.localeOf(context).toLanguageTag();
    final title = _pickingYear
        ? l10n.profileBirthChangeYear
        : DateFormat.yMMMM(locale).format(_visible);
    return Dialog(
      key: const ValueKey('birth-calendar'),
      backgroundColor: SozPalette.card,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(tokens.radiusLg),
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 360),
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            tokens.space4,
            tokens.space4,
            tokens.space4,
            tokens.space3,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  _Nav(
                    key: const ValueKey('birth-calendar-prev'),
                    icon: Icons.chevron_left_rounded,
                    tooltip: l10n.commonBack,
                    onPressed: _pickingYear || !_canShift(-1)
                        ? null
                        : () => _shiftMonth(-1),
                  ),
                  Expanded(
                    child: TextButton(
                      key: const ValueKey('birth-calendar-title'),
                      onPressed: () =>
                          setState(() => _pickingYear = !_pickingYear),
                      child: Text(
                        title,
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                    ),
                  ),
                  _Nav(
                    key: const ValueKey('birth-calendar-next'),
                    icon: Icons.chevron_right_rounded,
                    tooltip: l10n.commonContinue,
                    onPressed: _pickingYear || !_canShift(1)
                        ? null
                        : () => _shiftMonth(1),
                  ),
                ],
              ),
              SizedBox(height: tokens.space2),
              if (_pickingYear)
                _YearGrid(
                  first: widget.first.year,
                  last: widget.last.year,
                  selected: _visible.year,
                  onYear: (year) => setState(() {
                    _visible = DateTime(year, _visible.month);
                    _pickingYear = false;
                  }),
                )
              else
                _DayGrid(
                  visible: _visible,
                  first: widget.first,
                  last: widget.last,
                  selected: widget.initial,
                  locale: locale,
                  onDay: (day) => Navigator.pop(
                    context,
                    DateTime(_visible.year, _visible.month, day),
                  ),
                ),
              Align(
                alignment: AlignmentDirectional.centerEnd,
                child: TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: Text(l10n.commonCancel),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Nav extends StatelessWidget {
  const _Nav({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onPressed,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: tooltip,
      onPressed: onPressed,
      icon: Icon(icon),
      style: IconButton.styleFrom(minimumSize: const Size(48, 48)),
    );
  }
}

class _DayGrid extends StatelessWidget {
  const _DayGrid({
    required this.visible,
    required this.first,
    required this.last,
    required this.selected,
    required this.locale,
    required this.onDay,
  });

  final DateTime visible;
  final DateTime first;
  final DateTime last;
  final DateTime selected;
  final String locale;
  final ValueChanged<int> onDay;

  @override
  Widget build(BuildContext context) {
    final firstDay = MaterialLocalizations.of(context).firstDayOfWeekIndex;
    final labels = [
      for (var i = 0; i < 7; i++)
        DateFormat.E(locale)
            .format(DateTime(2024, 1, 7 + ((firstDay + i) % 7))),
    ];
    // DateTime.weekday is Monday=1 … Sunday=7. Material's index is Sunday=0.
    final weekday = DateTime(visible.year, visible.month).weekday % 7;
    final leading = (weekday - firstDay + 7) % 7;
    final count = DateTime(visible.year, visible.month + 1, 0).day;
    final today = DateTime.now();
    return Column(
      children: [
        Row(
          children: [
            for (final label in labels)
              Expanded(
                child: Text(
                  label,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.labelSmall
                      ?.copyWith(color: SozPalette.muted),
                ),
              ),
          ],
        ),
        SizedBox(height: context.tokens.space2),
        GridView.count(
          crossAxisCount: 7,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          children: [
            for (var i = 0; i < leading + count; i++)
              if (i < leading)
                const SizedBox.shrink()
              else
                _Day(
                  day: i - leading + 1,
                  enabled: _allowed(i - leading + 1),
                  selected: _same(selected, i - leading + 1),
                  today: _same(today, i - leading + 1),
                  onPressed: () => onDay(i - leading + 1),
                ),
          ],
        ),
      ],
    );
  }

  bool _allowed(int day) {
    final date = DateTime(visible.year, visible.month, day);
    return !date.isBefore(first) && !date.isAfter(last);
  }

  bool _same(DateTime date, int day) =>
      date.year == visible.year &&
      date.month == visible.month &&
      date.day == day;
}

class _Day extends StatelessWidget {
  const _Day({
    required this.day,
    required this.enabled,
    required this.selected,
    required this.today,
    required this.onPressed,
  });

  final int day;
  final bool enabled;
  final bool selected;
  final bool today;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final color = selected
        ? Colors.white
        : enabled
        ? SozPalette.ink
        : SozPalette.muted;
    return Padding(
      padding: const EdgeInsets.all(2),
      child: Material(
        color: selected ? SozPalette.violet : Colors.transparent,
        shape: const CircleBorder(),
        child: InkWell(
          key: ValueKey('birth-calendar-day-$day'),
          customBorder: const CircleBorder(),
          onTap: enabled ? onPressed : null,
          child: DecoratedBox(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: today && !selected
                  ? Border.all(color: SozPalette.violet, width: 1.5)
                  : null,
            ),
            child: Center(
              child: Text(
                '$day',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: color,
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _YearGrid extends StatelessWidget {
  const _YearGrid({
    required this.first,
    required this.last,
    required this.selected,
    required this.onYear,
  });

  final int first;
  final int last;
  final int selected;
  final ValueChanged<int> onYear;

  @override
  Widget build(BuildContext context) {
    final years = [for (var year = last; year >= first; year--) year];
    return SizedBox(
      height: 280,
      child: GridView.builder(
        itemCount: years.length,
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 3,
          mainAxisExtent: 48,
        ),
        itemBuilder: (context, index) {
          final year = years[index];
          final chosen = year == selected;
          return Padding(
            padding: const EdgeInsets.all(4),
            child: Material(
              color: chosen ? SozPalette.violet : SozPalette.violetSoft,
              borderRadius: BorderRadius.circular(14),
              child: InkWell(
                key: ValueKey('birth-calendar-year-$year'),
                borderRadius: BorderRadius.circular(14),
                onTap: () => onYear(year),
                child: Center(
                  child: Text(
                    '$year',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: chosen ? Colors.white : SozPalette.ink,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
