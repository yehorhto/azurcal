import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:package_info_plus/package_info_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// The GitHub repository that publishes the APK (public, so no login needed).
const _repo = 'yehorhto/azurcal';

const _lastCheckKey = 'update_last_check'; // milliseconds since 1970
const _skippedKey = 'update_skipped'; // version the user chose to ignore

/// At most one check per day, so "Later" means "ask me again tomorrow".
const kUpdateCheckEvery = Duration(days: 1);

/// A newer release found on GitHub.
class UpdateInfo {
  final String version; // "1.2.0" (without the leading "v")
  final String notes; // release description, may be empty
  final String url; // the release page
  final String current; // the version installed now
  const UpdateInfo(this.version, this.notes, this.url, this.current);
}

/// "v1.10.0+3" -> [1, 10, 0]. Anything that is not a number counts as 0.
List<int> _parts(String v) {
  var s = v.trim();
  if (s.startsWith('v') || s.startsWith('V')) s = s.substring(1);
  s = s.split('+').first.split('-').first;
  final nums = s.split('.').map((p) => int.tryParse(p) ?? 0).toList();
  while (nums.length < 3) {
    nums.add(0);
  }
  return nums;
}

/// true when [latest] is a higher version than [current]
/// ("1.10.0" is newer than "1.9.0").
bool isNewer(String latest, String current) {
  final a = _parts(latest);
  final b = _parts(current);
  final n = a.length > b.length ? a.length : b.length;
  for (var i = 0; i < n; i++) {
    final x = i < a.length ? a[i] : 0;
    final y = i < b.length ? b[i] : 0;
    if (x != y) return x > y;
  }
  return false;
}

/// Only check again if the last check was more than a day ago.
bool shouldCheck(DateTime? last, DateTime now) =>
    last == null || now.difference(last) >= kUpdateCheckEvery;

/// Reads the GitHub "latest release" answer. Returns null when it is not
/// newer than [current], was skipped by the user, or is not what we expect.
UpdateInfo? parseRelease(
  Map<String, dynamic> json,
  String current, {
  String? skipped,
}) {
  final tag = json['tag_name'];
  final url = json['html_url'];
  if (tag is! String || url is! String) return null;
  final uri = Uri.tryParse(url);
  // Only ever open a github.com page, whatever the answer says.
  if (uri == null || uri.scheme != 'https' || uri.host != 'github.com') {
    return null;
  }
  final version = tag.trim().replaceFirst(RegExp(r'^[vV]'), '');
  if (!isNewer(version, current) || version == skipped) return null;
  final body = json['body'];
  return UpdateInfo(version, body is String ? body.trim() : '', url, current);
}

/// Asks GitHub whether a newer release exists. Fails silently (returns null)
/// when offline, when GitHub answers badly, or when checked less than a day ago.
Future<UpdateInfo?> checkForUpdate() async {
  try {
    final prefs = await SharedPreferences.getInstance();
    final lastMs = prefs.getInt(_lastCheckKey);
    final last =
        lastMs == null ? null : DateTime.fromMillisecondsSinceEpoch(lastMs);
    final now = DateTime.now();
    if (!shouldCheck(last, now)) return null;

    final res = await http
        .get(
          Uri.parse('https://api.github.com/repos/$_repo/releases/latest'),
          headers: {'Accept': 'application/vnd.github+json'},
        )
        .timeout(const Duration(seconds: 10));
    // Remember the check only when GitHub answered, so offline starts retry.
    await prefs.setInt(_lastCheckKey, now.millisecondsSinceEpoch);
    if (res.statusCode != 200) return null;

    final json = jsonDecode(utf8.decode(res.bodyBytes));
    if (json is! Map<String, dynamic>) return null;
    final current = (await PackageInfo.fromPlatform()).version;
    return parseRelease(json, current, skipped: prefs.getString(_skippedKey));
  } catch (_) {
    return null;
  }
}

/// "Skip this version": no more prompts until an even newer release appears.
Future<void> skipVersion(String version) async {
  final prefs = await SharedPreferences.getInstance();
  await prefs.setString(_skippedKey, version);
}
