/// Honorific markers left in the Indonesian course pack, written out
/// for the reader. The published text still has some of these.
String prepareIndonesianText(String lang, String text) {
  if (lang != 'id' || text.isEmpty) return text;
  return text
      .replaceAll('[SAW]', 'ﷺ')
      .replaceAll('[saw]', 'ﷺ')
      .replaceAll('[AS]', 'ʿalaihissalām')
      .replaceAll('[as]', 'ʿalaihissalām');
}
