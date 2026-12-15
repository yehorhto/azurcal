import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:webview_flutter/webview_flutter.dart';

import 'date_helpers.dart';
import 'lesson.dart';
import 'login_page.dart';
import 'strings.dart';
import 'subject_colors.dart';
import 'theme.dart';
import 'timetable_service.dart';
import 'update_service.dart';
import 'widgets/lesson_card.dart';
import 'widgets/messages.dart';
import 'widgets/mode_tabs.dart';
import 'widgets/overflow_menu.dart';
import 'widgets/source_dialog.dart';
import 'widgets/update_dialog.dart';
import 'widgets/week_strip.dart';

/// When the app comes back to the foreground, refresh if the data is older
/// than this.
const kRefreshOnResumeAfter = Duration(minutes: 5);

const _sourceKey = 'source';

/// The 28 px logo of the header.
class AppLogo extends StatelessWidget {
  const AppLogo({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.cs;
    return Container(
      width: 28,
      height: 28,
      decoration: BoxDecoration(
        color: c.primary,
        borderRadius: BorderRadius.circular(Rd.sm),
      ),
      child: Icon(Icons.calendar_month, size: 18, color: c.onPrimary),
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> with WidgetsBindingObserver {
  String? _source; // timetable code, or a full link to an .ics file
  TimetableResult? _result;
  Map<DateTime, List<Lesson>> _byDay = {};
  String? _error;
  bool _loading = false;
  DateTime? _lastRefresh;

  DateTime _selected = dateOnly(DateTime.now());
  bool _weekMode = false; // false = Day, true = Agenda
  late PageController _pages;
  Timer? _ticker; // keeps the "now" marker up to date

  PageController _newController() => PageController(
    initialPage: _weekMode ? weekIndex(_selected) : dayIndex(_selected),
  );

  @override
  void initState() {
    super.initState();
    _pages = _newController();
    WidgetsBinding.instance.addObserver(this);
    _ticker = Timer.periodic(const Duration(minutes: 1), (_) {
      if (mounted) setState(() {});
    });
    appLang.addListener(_onLanguage);
    colorTick.addListener(_onLanguage);
    _init();
    _checkUpdate();
  }

  void _onLanguage() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    appLang.removeListener(_onLanguage);
    colorTick.removeListener(_onLanguage);
    _ticker?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    _pages.dispose();
    super.dispose();
  }

  // Called when the app goes to the background and comes back.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed) return;
    final last = _lastRefresh;
    if (last == null || DateTime.now().difference(last) > kRefreshOnResumeAfter) {
      _refresh();
    }
  }

  // Asks GitHub for a newer release; silent when offline or up to date.
  Future<void> _checkUpdate() async {
    final info = await checkForUpdate();
    if (info == null || !mounted) return;
    await showUpdateDialog(context, info);
  }

  Future<void> _init() async {
    final prefs = await SharedPreferences.getInstance();
    final source = prefs.getString(_sourceKey);
    if (!mounted) return;
    setState(() => _source = source);
    if (source != null) await _refresh();
  }

  Future<void> _refresh() async {
    final source = _source;
    if (source == null) return;
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final result = await loadTimetable(source);
      if (!mounted || _source != source) return; // link changed meanwhile
      setState(() {
        _result = result;
        _byDay = groupByDay(result.lessons);
        if (!result.fromCache) _lastRefresh = DateTime.now();
      });
    } catch (e) {
      if (!mounted || _source != source) return;
      setState(() => _error = e.toString().replaceFirst('Exception: ', ''));
    } finally {
      if (mounted && _source == source) setState(() => _loading = false);
    }
  }

  // ---- account / source -------------------------------------------------

  Future<void> _setSource(String source) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_sourceKey, source);
    if (!mounted) return;
    setState(() {
      _source = source;
      _result = null;
      _byDay = {};
      _error = null;
    });
    await _refresh();
  }

  Future<void> _login() async {
    final link = await Navigator.push<String>(
      context,
      MaterialPageRoute(builder: (_) => const LoginPage()),
    );
    if (link == null || !mounted) return;
    await _setSource(link);
  }

  Future<void> _manualEntry() async {
    final input = await showDialog<String>(
      context: context,
      builder: (_) => SourceDialog(initial: _source ?? ''),
    );
    if (input == null || !isValidSource(input)) return;
    await _setSource(input);
  }

  Future<void> _logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_sourceKey);
    await clearSavedTimetable();
    await WebViewCookieManager().clearCookies();
    if (!mounted) return;
    setState(() {
      _source = null;
      _result = null;
      _byDay = {};
      _error = null;
    });
  }

  // ---- navigation ---------------------------------------------------------

  void _setMode(bool week) {
    if (week == _weekMode) return;
    final old = _pages;
    setState(() {
      _weekMode = week;
      _pages = _newController();
    });
    WidgetsBinding.instance.addPostFrameCallback((_) => old.dispose());
  }

  void _onPageChanged(int i) {
    setState(() {
      if (_weekMode) {
        final monday = weekFromIndex(i);
        final today = dateOnly(DateTime.now());
        _selected = mondayOf(today) == monday ? today : monday;
      } else {
        _selected = dayFromIndex(i);
      }
    });
  }

  void _goTo(DateTime day) {
    if (!_pages.hasClients) return;
    final target = _weekMode ? weekIndex(day) : dayIndex(day);
    final current = _pages.page?.round() ?? target;
    if ((target - current).abs() > 3) {
      _pages.jumpToPage(target);
    } else {
      _pages.animateToPage(
        target,
        duration: Mo.enter,
        curve: Mo.enterCurve,
      );
    }
  }

  // The arrows of the week strip move by one week.
  void _shiftWeek(int direction) {
    if (_weekMode) {
      direction < 0
          ? _pages.previousPage(duration: Mo.enter, curve: Mo.enterCurve)
          : _pages.nextPage(duration: Mo.enter, curve: Mo.enterCurve);
    } else {
      _goTo(DateTime(_selected.year, _selected.month, _selected.day + 7 * direction));
    }
  }

  // Tapping a day in the strip: open that day (leaving Agenda if needed).
  void _onStripTap(DateTime day) {
    if (_weekMode) {
      setState(() => _selected = dateOnly(day));
      _setMode(false);
    } else {
      _goTo(day);
    }
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selected,
      firstDate: DateTime(2020, 1, 6),
      lastDate: DateTime(2039, 12, 31),
      helpText: t('selectDate'),
      confirmText: t('goToDate'),
      cancelText: t('cancel'),
    );
    if (picked != null) _goTo(picked);
  }

  // ---- build ------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    final c = context.cs;
    final overlay = c.brightness == Brightness.dark
        ? SystemUiOverlayStyle.light
        : SystemUiOverlayStyle.dark;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: overlay.copyWith(
        statusBarColor: Colors.transparent,
        systemNavigationBarColor: c.surface,
      ),
      child: Scaffold(
        backgroundColor: c.surface,
        body: SafeArea(
          child: Column(
            children: [
              _header(),
              Expanded(child: _buildBody()),
            ],
          ),
        ),
      ),
    );
  }

  Widget _header() {
    final c = context.cs;
    final hasData = _result != null;
    final monthTitle = cap(DateFormat('MMMM yyyy', kLocale).format(_selected));
    final menu = OverflowMenu(
      loggedIn: _source != null,
      onLogin: _login,
      onManual: _manualEntry,
      onLogout: _logout,
    );

    return Container(
      color: c.surface,
      padding: const EdgeInsets.fromLTRB(Sp.page, Sp.lg, Sp.page, Sp.sm),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const AppLogo(),
              const SizedBox(width: Sp.sm),
              Expanded(
                child: InkWell(
                  borderRadius: BorderRadius.circular(Rd.sm),
                  onTap: hasData ? _pickDate : null,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Flexible(
                        child: Text(
                          hasData ? monthTitle : t('timetable'),
                          overflow: TextOverflow.ellipsis,
                          style: T.headlineMd.copyWith(color: c.onSurface),
                        ),
                      ),
                      if (hasData)
                        Icon(Icons.expand_more, size: 22, color: c.onSurfaceVariant),
                    ],
                  ),
                ),
              ),
              if (!hasData) menu,
            ],
          ),
          if (hasData) ...[
            const SizedBox(height: Sp.md),
            Row(
              children: [
                ModeTabs(
                  agenda: _weekMode,
                  onChanged: _setMode,
                ),
                const Spacer(),
                CircleButton(
                  icon: Icons.refresh,
                  tooltip: t('refresh'),
                  iconSize: 18,
                  onPressed: _loading ? null : _refresh,
                ),
                const SizedBox(width: Sp.xs + 2),
                menu,
              ],
            ),
          ],
          AnimatedContainer(
            duration: Mo.state,
            height: _loading ? 3 : 0,
            margin: EdgeInsets.only(top: _loading ? Sp.sm : 0),
            child: _loading
                ? ClipRRect(
              borderRadius: BorderRadius.circular(Rd.full),
              child: LinearProgressIndicator(
                color: c.primary,
                backgroundColor: c.surfaceContainer,
              ),
            )
                : null,
          ),
        ],
      ),
    );
  }

  Widget _buildBody() {
    if (_source == null) {
      return MessageView(
        icon: Icons.calendar_month,
        title: t('connectTitle'),
        text: t('connectText'),
        actions: [
          PrimaryButton(
            label: t('logInUniv'),
            icon: Icons.login,
            onPressed: _login,
          ),
          SecondaryButton(
            label: t('pasteLink'),
            onPressed: _manualEntry,
          ),
        ],
      );
    }

    final result = _result;
    if (result == null) {
      if (_error != null) {
        return MessageView(
          icon: Icons.cloud_off_outlined,
          title: t('unavailable'),
          text: _error!,
          actions: [
            PrimaryButton(label: t('tryAgain'), onPressed: _refresh),
            SecondaryButton(
              label: t('logInAgain'),
              onPressed: _login,
            ),
            SecondaryButton(
              label: t('changeCode'),
              onPressed: _manualEntry,
            ),
          ],
        );
      }
      return Center(child: CircularProgressIndicator(color: context.cs.primary));
    }

    if (result.lessons.isEmpty) {
      return MessageView(
        icon: Icons.event_busy_outlined,
        title: t('noLessonsFound'),
        text: t('noLessonsFoundText'),
        actions: [
          PrimaryButton(label: t('tryAgain'), onPressed: _refresh),
          SecondaryButton(
            label: t('changeCode'),
            onPressed: _manualEntry,
          ),
        ],
      );
    }

    final monday = mondayOf(_selected);
    return Column(
      children: [
        if (result.fromCache) OfflineBanner(savedAt: result.fetchedAt),
        Padding(
          padding: const EdgeInsets.fromLTRB(Sp.page, Sp.xs, Sp.page, Sp.sm),
          child: WeekStrip(
            monday: monday,
            selected: _selected,
            highlightSelected: !_weekMode,
            hasLessons: (d) => (_byDay[d] ?? const <Lesson>[]).isNotEmpty,
            onTap: _onStripTap,
            onPrevious: () => _shiftWeek(-1),
            onNext: () => _shiftWeek(1),
          ),
        ),
        Expanded(
          child: PageView.builder(
            key: ValueKey(_weekMode),
            controller: _pages,
            itemCount: _weekMode ? kWeekCount : kDayCount,
            onPageChanged: _onPageChanged,
            itemBuilder: (context, i) => _weekMode
                ? _agendaPage(weekFromIndex(i))
                : _dayPage(dayFromIndex(i)),
          ),
        ),
      ],
    );
  }

  // ---- Day view -----------------------------------------------------------

  Widget _dayHero(DateTime day, List<Lesson> lessons) {
    final c = context.cs;
    final a = context.az;
    final isToday = sameDay(day, DateTime.now());
    final time = DateFormat('HH:mm');
    final count = lessons.length;
    final meta = count == 0
        ? t('nothingPlanned')
        : '${countLessons(count)} · '
        '${time.format(lessons.first.start)} – ${time.format(lessons.last.end)}';
    return Padding(
      padding: const EdgeInsets.fromLTRB(Sp.page, Sp.sm, Sp.page, Sp.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // One line, whatever the language: long dates shrink a little.
          SizedBox(
            width: double.infinity,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(
                cap(DateFormat('EEEE d MMMM', kLocale).format(day)),
                maxLines: 1,
                style: T.displayLg.copyWith(color: c.onSurface),
              ),
            ),
          ),
          const SizedBox(height: Sp.xs),
          Text(
            meta,
            style: T.bodyMd.copyWith(
              color: c.onSurfaceVariant,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
          const SizedBox(height: Sp.md),
          // Always on its own line, so nothing above it moves.
          InkWell(
            borderRadius: BorderRadius.circular(Rd.full),
            onTap: isToday ? null : () => _goTo(DateTime.now()),
            child: Container(
              padding: const EdgeInsets.symmetric(
                  horizontal: Sp.md, vertical: Sp.xs + 1),
              decoration: BoxDecoration(
                color: a.cmBg,
                borderRadius: BorderRadius.circular(Rd.full),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (!isToday) ...[
                    Icon(Icons.undo, size: 14, color: a.cmText),
                    const SizedBox(width: Sp.xs + 1),
                  ],
                  Text(
                    isToday ? t('today') : t('backToToday'),
                    style: T.bodySm.copyWith(
                      color: a.cmText,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _dayPage(DateTime day) {
    final lessons = _byDay[day] ?? const <Lesson>[];
    final now = DateTime.now();
    return RefreshIndicator(
      color: context.cs.primary,
      onRefresh: _refresh,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.only(bottom: Sp.section),
        children: [
          _dayHero(day, lessons),
          if (lessons.isEmpty)
            const EmptyDay()
          else
            ...lessonRows(lessons, now),
        ],
      ),
    );
  }

  // ---- Agenda view --------------------------------------------------------

  Widget _agendaPage(DateTime monday) {
    final c = context.cs;
    final a = context.az;
    final now = DateTime.now();
    final children = <Widget>[];
    for (var i = 0; i < 7; i++) {
      final day = DateTime(monday.year, monday.month, monday.day + i);
      final lessons = _byDay[day] ?? const <Lesson>[];
      if (i >= 5 && lessons.isEmpty) continue; // hide empty Saturday / Sunday
      final isToday = sameDay(day, now);
      children.add(
        Padding(
          padding: EdgeInsets.fromLTRB(
              Sp.page, children.isEmpty ? Sp.sm : Sp.xl, Sp.page, Sp.md),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: Text(
                        cap(DateFormat('EEEE d MMMM', kLocale).format(day)),
                        maxLines: 1,
                        style: T.headlineLg.copyWith(
                          color: isToday ? c.primary : c.onSurface,
                        ),
                      ),
                    ),
                    Text(
                      lessons.isEmpty
                          ? t('free')
                          : countLessons(lessons.length),
                      style: T.bodySm.copyWith(color: c.onSurfaceVariant),
                    ),
                  ],
                ),
              ),
              if (isToday) ...[
                const SizedBox(width: Sp.sm),
                Chip2(t('today'),
                    background: a.cmBg, foreground: a.cmText, strong: true),
              ],
            ],
          ),
        ),
      );
      if (lessons.isEmpty) {
        children.add(
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: Sp.page),
            child: Container(
              padding: const EdgeInsets.all(Sp.lg),
              decoration: BoxDecoration(
                color: c.surfaceContainerLow,
                borderRadius: BorderRadius.circular(Rd.md),
              ),
              child: Row(
                children: [
                  Icon(Icons.wb_sunny_outlined, size: 18, color: c.primary),
                  const SizedBox(width: Sp.md),
                  Text(
                    t('noLessonsScheduled'),
                    style: T.bodyMd.copyWith(color: c.onSurfaceVariant),
                  ),
                ],
              ),
            ),
          ),
        );
      } else {
        children.addAll(lessonRows(lessons, now));
      }
    }
    return RefreshIndicator(
      color: c.primary,
      onRefresh: _refresh,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.only(bottom: Sp.section),
        children: children,
      ),
    );
  }
}
