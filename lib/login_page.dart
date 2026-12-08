import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:webview_flutter/webview_flutter.dart';

import 'strings.dart';
import 'theme.dart';

const _adeConsultUrl = 'https://ade-consult.univ-cotedazur.fr/';
const _adeHost = 'ade-consult.univ-cotedazur.fr';
const _viewerHost = 'edtweb.univ-cotedazur.fr';
const _loginHost = 'login.univ-cotedazur.fr';

/// Runs on the ade-consult page once you are logged in: opens the
/// "Voir mon planning" link (it already contains your code and the school's
/// shared read-only account, so nothing is hard-coded in the app).
const _openViewerJs = r'''
(function () {
  var a = document.querySelector('a.ade-btn[href*="code="]');
  if (a) { window.location.href = a.href; return 'ok'; }
  return '';
})()
''';

/// Runs on the ADE viewer. After you press Export > Generate URL, the viewer
/// puts the .ics link in the page (as a QR code address). We look for it and
/// send it back to the app.
const _captureJs = r'''
(function () {
  if (window.__adeCapture) return;
  window.__adeCapture = true;
  var plain = /https:\/\/[A-Za-z0-9.\-]+\/jsp\/custom\/modules\/plannings\/anonymous_cal\.jsp\?data=[0-9a-fA-F]+(?:,\d+)?/;
  var encoded = /https%3A%2F%2F[A-Za-z0-9.\-]+%2Fjsp%2Fcustom%2Fmodules%2Fplannings%2Fanonymous_cal\.jsp%3Fdata%3D[0-9a-fA-F]+(?:%2C\d+)?/;
  function find(text) {
    var m = plain.exec(text);
    if (m) return m[0];
    m = encoded.exec(text);
    if (m) return decodeURIComponent(m[0]);
    return null;
  }
  var timer = setInterval(function () {
    var found = find(document.documentElement.innerHTML);
    if (!found) {
      var fields = document.querySelectorAll('input,textarea');
      for (var i = 0; i < fields.length && !found; i++) {
        found = find(fields[i].value || '');
      }
    }
    if (found) {
      clearInterval(timer);
      LinkChannel.postMessage(found);
    }
  }, 700);
})();
''';

/// Presses Export > Generate URL for you, as a person would. The toolbar
/// buttons are icons without a label, so it finds them by position: the
/// icons to the right of the date field (print, export, RSS, wizard). It
/// tries them one by one until the "Generate URL" button appears, then presses
/// it. If it finds nothing, the page stays open and you can press the buttons
/// yourself.
const _autoJs = r'''
(function () {
  if (window.__adeAuto) return;
  window.__adeAuto = true;
  var generate = /^(generate url|g[ée]n[ée]rer l.?url)$/i;
  var closers = /^(cancel|close|annuler|fermer)$/i;
  function visible(el) {
    return !!(el.offsetWidth || el.offsetHeight || el.getClientRects().length);
  }
  function press(el) {
    ['mousedown', 'mouseup', 'click'].forEach(function (type) {
      el.dispatchEvent(new MouseEvent(type, {bubbles: true, cancelable: true, view: window}));
    });
  }
  function byText(re) {
    var els = document.querySelectorAll('button,div,span,a,td,input[type=button]');
    var best = null;
    for (var i = 0; i < els.length; i++) {
      var e = els[i];
      var t = (e.textContent || e.value || '').trim();
      if (t.length < 40 && re.test(t) && visible(e)) {
        best = e;
        if (!e.children.length) break;
      }
    }
    return best;
  }
  function byAttr(re) {
    var els = document.querySelectorAll('[title],[alt],[aria-label]');
    for (var i = 0; i < els.length; i++) {
      var e = els[i];
      var a = (e.getAttribute('title') || '') + ' ' + (e.getAttribute('alt') || '') +
              ' ' + (e.getAttribute('aria-label') || '');
      if (re.test(a) && visible(e)) return e;
    }
    return null;
  }
  // Small clickable elements on the same row as the date field, to its right.
  function toolbarButtons() {
    var inputs = document.querySelectorAll('input');
    var dateInput = null;
    for (var i = 0; i < inputs.length; i++) {
      var v = (inputs[i].value || '').trim();
      if (visible(inputs[i]) && /^\d{1,2}\/\d{1,2}\/\d{2,4}$/.test(v)) { dateInput = inputs[i]; break; }
    }
    if (!dateInput) return [];
    var r = dateInput.getBoundingClientRect();
    var midY = r.top + r.height / 2;
    var out = [];
    var all = document.querySelectorAll('img,button,div,a,span');
    for (var j = 0; j < all.length; j++) {
      var e = all[j];
      if (!visible(e)) continue;
      var b = e.getBoundingClientRect();
      if (b.left < r.right - 2) continue;
      if (Math.abs(b.top + b.height / 2 - midY) > 30) continue;
      if (b.width < 14 || b.width > 70 || b.height < 14 || b.height > 70) continue;
      var clickable = e.tagName === 'IMG' || e.tagName === 'BUTTON' || e.tagName === 'A' ||
                      getComputedStyle(e).cursor === 'pointer';
      if (clickable) out.push(e);
    }
    out = out.filter(function (e) {
      return !out.some(function (o) { return o !== e && e.contains(o); });
    });
    out.sort(function (a, b) {
      return a.getBoundingClientRect().left - b.getBoundingClientRect().left;
    });
    return out;
  }
  var order = [1, 2, 0, 3]; // export is normally the 2nd icon
  var tried = 0, presses = 0, tries = 0, lastPress = -10;
  var timer = setInterval(function () {
    tries++;
    if (tries > 90 || presses > 8) { clearInterval(timer); return; }
    var g = byText(generate);
    if (g) { press(g); clearInterval(timer); return; }
    if (tries - lastPress < 3) return; // give a dialog time to open
    var closer = byText(closers);
    if (closer) { press(closer); lastPress = tries - 1; return; } // wrong dialog
    var target = byAttr(/export/i);
    if (!target) {
      var buttons = toolbarButtons();
      while (!target && tried < order.length) {
        var idx = order[tried++];
        if (idx < buttons.length) target = buttons[idx];
      }
    }
    if (target) { press(target); presses++; lastPress = tries; }
  }, 1000);
})();
''';

/// Shows the university login page, then your timetable viewer, and waits for
/// you to generate the iCalendar link. The password is typed on the
/// university's own page: the app never sees it. Returns the .ics link.
class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  late final WebViewController _controller;
  bool _loading = true;
  bool _working = false; // logged in: the app exports and hides the page
  bool _timedOut = false; // the automatic export did not finish: show the page
  bool _openedViewer = false;
  bool _sawLogin = false; // the login page has been shown at least once
  bool _done = false;
  Timer? _timeout;

  @override
  void initState() {
    super.initState();
    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..addJavaScriptChannel('LinkChannel', onMessageReceived: _onLink)
      ..setNavigationDelegate(
        NavigationDelegate(
          onPageStarted: (url) {
            final host = Uri.tryParse(url)?.host;
            if (host == _loginHost) {
              _sawLogin = true;
            } else if (_sawLogin && (host == _adeHost || host == _viewerHost)) {
              // The login just succeeded and the university site is loading:
              // cover it right away so it is never shown.
              _startWorking();
            }
            if (mounted) setState(() => _loading = true);
          },
          onPageFinished: _onPageFinished,
        ),
      )
      ..loadRequest(Uri.parse(_adeConsultUrl));
  }

  @override
  void dispose() {
    _timeout?.cancel();
    super.dispose();
  }

  void _onLink(JavaScriptMessage message) {
    final link = message.message.trim();
    // Only the ADE viewer may give us the link (any page can call the channel).
    if (_done || Uri.tryParse(link)?.host != _viewerHost) return;
    _done = true;
    if (mounted) Navigator.pop(context, link);
  }

  // Called once the login is done: hide the university pages and give the
  // automatic export 45 seconds before showing the page again.
  void _startWorking() {
    if (_working || !mounted) return;
    setState(() => _working = true);
    _timeout = Timer(const Duration(seconds: 45), () {
      if (mounted && !_done) setState(() => _timedOut = true);
    });
  }

  Future<void> _onPageFinished(String url) async {
    if (mounted) setState(() => _loading = false);
    final host = Uri.tryParse(url)?.host;
    if (host == _loginHost) _sawLogin = true;
    try {
      if (host == _adeHost && !_openedViewer) {
        _startWorking();
        final raw = await _controller.runJavaScriptReturningResult(_openViewerJs);
        if (raw.toString().contains('ok')) _openedViewer = true;
      } else if (host == _viewerHost) {
        _startWorking();
        await _controller.runJavaScript(_captureJs);
        await _controller.runJavaScript(_autoJs);
      }
    } catch (_) {
      // Page not ready: the page appears after the timeout and can be reloaded.
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.cs;
    final hidePage = _working && !_timedOut;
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
          child: Stack(
            children: [
              Column(
                children: [
                  _topBar(context, hidePage),
                  if (_timedOut)
                    Container(
                      width: double.infinity,
                      margin: const EdgeInsets.fromLTRB(
                          Sp.page, Sp.md, Sp.page, Sp.sm),
                      padding: const EdgeInsets.all(Sp.lg),
                      decoration: BoxDecoration(
                        color: c.tertiaryContainer,
                        borderRadius: BorderRadius.circular(Rd.base),
                      ),
                      child: Text(
                        t('exportFailed'),
                        style: T.bodyMd.copyWith(color: c.onTertiaryContainer),
                      ),
                    ),
                  Expanded(child: WebViewWidget(controller: _controller)),
                ],
              ),
              // The page keeps running underneath; this screen just covers it.
              if (hidePage)
                Positioned.fill(
                  child: Column(
                    children: [
                      _topBar(context, hidePage),
                      Expanded(child: _exportingView(context)),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  /// The only part of this screen that uses the app's style: the page below
  /// is the university's own login.
  Widget _topBar(BuildContext context, bool exporting) {
    final c = context.cs;
    return Container(
      decoration: BoxDecoration(
        color: c.surface,
        border: Border(bottom: BorderSide(color: c.outlineVariant)),
      ),
      padding: const EdgeInsets.fromLTRB(Sp.page, Sp.lg, Sp.page, Sp.md),
      child: Column(
        children: [
          Row(
            children: [
              CircleButton(
                icon: Icons.arrow_back,
                tooltip: t('back'),
                onPressed: () => Navigator.maybePop(context),
              ),
              const SizedBox(width: Sp.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(exporting ? t('exporting') : t('univLogin'),
                        style: T.titleMd.copyWith(color: c.onSurface)),
                    Text(_loginHost,
                        style: T.bodySm.copyWith(color: c.onSurfaceVariant)),
                  ],
                ),
              ),
              if (!exporting)
                CircleButton(
                  icon: Icons.refresh,
                  tooltip: t('reloadLogin'),
                  iconSize: 18,
                  onPressed: () => _controller.reload(),
                ),
            ],
          ),
          AnimatedContainer(
            duration: Mo.state,
            height: _loading && !exporting ? 3 : 0,
            margin: EdgeInsets.only(top: _loading && !exporting ? Sp.sm : 0),
            child: _loading && !exporting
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

  Widget _exportingView(BuildContext context) {
    final c = context.cs;
    final a = context.az;
    return Container(
      color: c.surface,
      alignment: Alignment.center,
      padding: const EdgeInsets.all(Sp.page),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(Sp.xl),
        decoration: BoxDecoration(
          color: c.surfaceContainerLow,
          borderRadius: BorderRadius.circular(Rd.xl),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Stack(
              alignment: Alignment.center,
              children: [
                SizedBox(
                  width: 64,
                  height: 64,
                  child: CircularProgressIndicator(
                    strokeWidth: 3,
                    color: c.primary,
                    backgroundColor: a.cmBg,
                  ),
                ),
                Icon(Icons.calendar_month, size: 28, color: c.primary),
              ],
            ),
            const SizedBox(height: Sp.xl),
            Text(t('exportingYour'),
                textAlign: TextAlign.center,
                style: T.headlineMd.copyWith(color: c.onSurface)),
            const SizedBox(height: Sp.sm),
            Text(
              t('exportingSub'),
              textAlign: TextAlign.center,
              style: T.bodyMd.copyWith(color: c.onSurfaceVariant),
            ),
          ],
        ),
      ),
    );
  }
}