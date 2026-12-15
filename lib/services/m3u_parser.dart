import '../models/channel.dart';

/// Convierte el texto crudo de una lista M3U en una lista de [Channel].
/// No descarga ni asume nada sobre el origen del contenido: solo interpreta
/// las líneas #EXTINF seguidas de su URL.
class M3UParser {
  static List<Channel> parse(String text) {
    final lines = text.split(RegExp(r'\r?\n'));
    final List<Channel> out = [];

    String? pendingName;
    String? pendingLogo;
    String? pendingGroup;

    final logoRegex = RegExp(r'tvg-logo="([^"]*)"');
    final groupRegex = RegExp(r'group-title="([^"]*)"');
    final nameRegex = RegExp(r',(.*)$');

    for (final rawLine in lines) {
      final line = rawLine.trim();
      if (line.isEmpty) continue;

      if (line.startsWith('#EXTINF')) {
        final nameMatch = nameRegex.firstMatch(line);
        final logoMatch = logoRegex.firstMatch(line);
        final groupMatch = groupRegex.firstMatch(line);

        pendingName = nameMatch != null ? nameMatch.group(1)?.trim() : 'Canal';
        pendingLogo = logoMatch?.group(1) ?? '';
        pendingGroup = groupMatch?.group(1) ?? 'General';
      } else if (!line.startsWith('#') && pendingName != null) {
        out.add(Channel(
          name: pendingName,
          logo: pendingLogo ?? '',
          group: pendingGroup ?? 'General',
          url: line,
        ));
        pendingName = null;
        pendingLogo = null;
        pendingGroup = null;
      }
    }
    return out;
  }
}
